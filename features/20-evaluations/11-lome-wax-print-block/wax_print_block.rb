# frozen_string_literal: true

# Evaluations · 11 · Lomé wax-print progress callback
#
# Teaches:
# - Evaluation.run yields each completed Trial before the next case starts.
# - The block sees trial.test_case.name in dataset order.
# - Exceptions from the block propagate and stop the run.

require_relative "../../../support/runtime"

module LomeWaxPrintBlock
  Result = Struct.new(:report, :progress, keyword_init: true)

  class BlockCount < RubyLLM::Evaluation
    dataset File.expand_path("wax_print_block.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai

    INSTRUCTIONS = <<~TEXT.strip
      You are the block clerk at the wax-print yard in Lomé.
      Answer in one short sentence from the card only.
      Name 11 blocks and Afi.
    TEXT

    def perform(input)
      # region: heredoc
      # focus: card
      card = <<~TEXT.strip
        Lomé wax-print yard card, Friday 16 October 2026.
        11 blocks on the east table. Afi stamps the next length.
        #{input}
      TEXT
      # endregion: heredoc
      # region: ask
      # focus: ask
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(card)
    end
      # endregion: ask

    # region: run
    # focus: progress << trial.test_case.name
    def self.conduct
      configure
      progress = []
      report = run { |trial| progress << trial.test_case.name }
      Result.new(report: report, progress: progress)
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
  result = nil
  Multivitamin::Cassettes.play(__dir__, "wax_print_block") do
    result = LomeWaxPrintBlock::BlockCount.conduct
  end
  puts result.report
  puts "progress=#{result.progress.join(",")}"
end
