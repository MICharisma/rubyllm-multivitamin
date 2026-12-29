# frozen_string_literal: true

# Evaluations · 01 · Marrakech argan return window
#
# Teaches:
# - A RubyLLM::Evaluation subclass implements perform(input).
# - A YAML dataset beside the class lists name, inputs, and expected_output.
# - run returns a report. passed? is true when every case matches.

require_relative "../../../support/runtime"

module MarrakechArganWindow
  # The press clerk in the Mellah reads two return questions against the
  # posted argan card. The grader checks meaning, not wording.
  # region: dataset
  # focus: dataset
  class ReturnWindow < RubyLLM::Evaluation
    dataset File.expand_path("argan_window.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai
  # endregion: dataset

    INSTRUCTIONS = <<~TEXT.strip
      You are the press clerk at the argan cooperative in the Mellah, Marrakech.
      Answer in one short sentence from the card only.
      Unopened tins may be returned within 30 days.
      Market-day discount tins are final.
      Name Souad and 30 days when the tin is unopened.
    TEXT

    # region: perform
    # focus: perform
    def perform(input)
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(input)
    end
    # endregion: perform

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
  Multivitamin::Cassettes.play(__dir__, "argan_window") do
    report = MarrakechArganWindow::ReturnWindow.conduct
  end

  puts report
  puts "passed=#{report.passed?} cases=#{report.trials.map { |trial| trial.test_case.name }.join(",")}"
end
