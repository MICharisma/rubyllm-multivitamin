# frozen_string_literal: true

# Tool approval and loop control · 11 · Dewatto progress reports
#
# Teaches:
# - progress inside execute reports what a slow count is doing.
# - after_tool_progress receives the tool call and a Progress, including
#   value, total, and fraction.
# - before_tool_call and after_tool_result still fire around execute.

require_relative "../../../support/runtime"

module DewattoProgressReports
  class LogBoomCount < RubyLLM::Tool
    description "Counts the log booms on the Dewatto reach"

    def self.tool_name
      "log_boom_count"
    end

    BOOMS = [
      "Boom 12-A alder",
      "Boom 12-B cedar",
      "Boom 12-C fir",
      "Boom 12-D hemlock"
    ].freeze

    CARD = <<~TEXT.strip
      Dewatto reach boom count, Thursday 15 October 2026.
      Four booms: 12-A alder, 12-B cedar, 12-C fir, 12-D hemlock. Stick count 186.
    TEXT

    # region: progress
    # focus: progress
    def execute
      BOOMS.each_with_index do |boom, index|
        progress "Counting #{boom} on the Dewatto reach", value: index + 1, total: BOOMS.size
      end
      CARD
    end
    # endregion: progress
  end

  class BoomClerk
    INSTRUCTIONS = <<~TEXT.strip
      You are the boom clerk at Dewatto.
      Call log_boom_count once.
      Answer in one short sentence that names the stick count and the
      last boom the card lists.
    TEXT

    COUNT_QUESTION = <<~TEXT.strip
      Thursday 15 October 2026, boom round on the Dewatto reach.
      Canal notes: https://www.charts.noaa.gov/
      Count the log booms and post the stick total.
    TEXT

    Result = Struct.new(
      :answer,
      :tool_arguments,
      :callback_result,
      :progress_notes,
      :fractions,
      :values,
      :totals,
      :tool_content,
      :roles,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat.with_tools(LogBoomCount)
      chat.with_tool_options(choice: LogBoomCount)

      tool_arguments = nil
      callback_result = nil
      # region: before-tool-call
      # focus: before_tool_call
      updates = []
      chat.before_tool_call { |tool_call| tool_arguments = tool_call.arguments }
      chat.after_tool_result { |result| callback_result = result }
      # endregion: before-tool-call
      # region: after-tool-progress
      # focus: after_tool_progress
      chat.after_tool_progress { |_tool_call, progress| updates << progress }
      # endregion: after-tool-progress

      # region: ask
      # focus: ask
      answer = chat.ask(COUNT_QUESTION)
      tool_message = chat.messages.find { |message| message.role == :tool }
      # endregion: ask

      Result.new(
        answer: answer.content,
        tool_arguments: tool_arguments,
        callback_result: callback_result,
        # region: map
        # focus: map
        progress_notes: updates.map(&:message),
        fractions: updates.map(&:fraction),
        values: updates.map(&:value),
        totals: updates.map(&:total),
        tool_content: tool_message&.content,
        # endregion: map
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
  Multivitamin::Cassettes.play(__dir__, "log_boom") do
    result = DewattoProgressReports::BoomClerk.conduct
  end

  puts result.answer
end
