# frozen_string_literal: true

# Tool approval and loop control · 10 · Tahuya ten-step budget
#
# Teaches:
# - Cap a runaway tool loop with a step budget, not by raising inside a
#   callback.
# - After ten steps the transcript is still valid. complete? is false.
#   Calling step again resumes where the budget stopped.

require_relative "../../../support/runtime"

module TahuyaTenStepBudget
  class SoundingPole < RubyLLM::Tool
    description "Takes the next sounding at Tahuya spit. Call again for the next mark."

    def self.tool_name
      "sounding_pole"
    end

    def self.reset!
      @mark = 0
    end

    def self.mark
      @mark
    end

    def execute
      self.class.instance_variable_set(:@mark, self.class.mark + 1)
      n = self.class.mark
      "Tahuya spit sounding #{n} of 20: #{20 - n} ft at the pole. Call sounding_pole again for the next mark."
    end
  end

  class SpitWatch
    BUDGET = 10

    INSTRUCTIONS = <<~TEXT.strip
      You are the sounding watch at Tahuya spit.
      Keep calling sounding_pole until the pole reports sounding 20 of 20.
      Do not stop early. Do not invent a depth.
    TEXT

    SPIT_QUESTION = <<~TEXT.strip
      Thursday 15 October 2026, sounding round at Tahuya spit.
      Canal notes: https://www.charts.noaa.gov/
      Walk the pole out to sounding 20 and post every mark.
    TEXT

    Result = Struct.new(
      :steps,
      :settled,
      :marks,
      :tool_count,
      :resumed_mark,
      :roles,
      keyword_init: true
    )

    def self.conduct
      configure
      SoundingPole.reset!

      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat.with_tools(SoundingPole)

      # region: lambda
      # focus: lambda
      advance = lambda do
        chat.with_tool_options(choice: SoundingPole) unless chat.messages.last&.tool_call?
        chat.step
      end
      # endregion: lambda
      # region: times
      # focus: times
      chat.ask_later(SPIT_QUESTION)
      steps = 0
      BUDGET.times do
        break if chat.complete? || chat.waiting?

        advance.call
        steps += 1
      end
      # endregion: times

      # region: count
      # focus: chat.messages.count
      marks = SoundingPole.mark
      settled = chat.complete?
      tool_count = chat.messages.count { |message| message.role == :tool }
      # endregion: count

      # region: proc-call
      # focus: advance.call
      4.times do
        break if SoundingPole.mark > marks || chat.complete? || chat.waiting?

        advance.call
      end
      # endregion: proc-call

      Result.new(
        steps: steps,
        settled: settled,
        marks: marks,
        tool_count: tool_count,
        resumed_mark: SoundingPole.mark,
        roles: chat.messages.map(&:role)
      )
    end

    def self.open_chat
      RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sounding_pole") do
    result = TahuyaTenStepBudget::SpitWatch.conduct
  end

  puts "#{result.steps} steps, #{result.marks} marks, resumed #{result.resumed_mark}"
end
