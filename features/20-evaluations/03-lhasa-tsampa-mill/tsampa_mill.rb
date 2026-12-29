# frozen_string_literal: true

# Evaluations · 03 · Lhasa tsampa-mill multi-turn
#
# Teaches:
# - perform may run two asks and return the Chat.
# - The grader sees every message, not only the last sentence.

require_relative "../../../support/runtime"

module LhasaTsampaMill
  # region: evaluator
  # focus: evaluator
  class MillTurns < RubyLLM::Evaluation
    dataset File.expand_path("tsampa_mill.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai
  # endregion: evaluator

    INSTRUCTIONS = <<~TEXT.strip
      You are the mill clerk at the tsampa mill below the Barkhor, Lhasa.
      Keep each reply to two short sentences.
      Name 1,080 sacks and 09:15.
      Do not invent a gate time.
    TEXT

    # region: ask
    # focus: ask
    def perform(input)
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(input.fetch("opening"))
    # endregion: ask
      # region: fetch
      # focus: follow_up
      chat.ask(input.fetch("follow_up"))
      chat
    end
      # endregion: fetch

    # region: run
    # focus: run
    def self.conduct
      configure
      run
    end
    # endregion: run

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

  end
end

if $PROGRAM_NAME == __FILE__
  report = nil
  Multivitamin::Cassettes.play(__dir__, "tsampa_mill") do
    report = LhasaTsampaMill::MillTurns.conduct
  end
  puts report
end
