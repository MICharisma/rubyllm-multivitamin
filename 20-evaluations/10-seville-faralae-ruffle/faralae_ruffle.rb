# frozen_string_literal: true

# Evaluations · 10 · Seville faralae-ruffle expected versus output
#
# Teaches:
# - evaluator false skips the chat grader and runs only Ruby assertions.
# - assertions can compare output to expected_output on the same instance.
# - trial.output is the spoken answer; trial.test_case.expected_output is the card.

require_relative "../../../support/runtime"

module SevilleFaralaeRuffle
  class RuffleCount < RubyLLM::Evaluation
    dataset File.expand_path("faralae_ruffle.yml", __dir__)
    evaluator false

    INSTRUCTIONS = <<~TEXT.strip
      You are the ruffle clerk at the faralae loft in Seville.
      Answer in one short sentence from the card only.
      Name 36 ruffles and Rafaela.
    TEXT

    def perform(input)
      card = <<~TEXT.strip
        Seville faralae loft card, Friday 16 October 2026.
        36 ruffles on the carnival table. Rafaela pins the next bata.
        #{input}
      TEXT
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(card)
    end

    def assertions
      assert_match(/Rafaela/, output.to_s)
      assert_match(/\b36\b/, output.to_s)
      assert_match(/Rafaela/, expected_output.to_s)
    end

    def self.conduct
      configure
      run
    end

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
  Multivitamin::Cassettes.play(__dir__, "faralae_ruffle") do
    report = SevilleFaralaeRuffle::RuffleCount.conduct
  end
  puts report
end
