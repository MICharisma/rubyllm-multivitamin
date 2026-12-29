# frozen_string_literal: true

# Evaluations · 02 · Chiang Rai miang-leaf structured inputs
#
# Teaches:
# - Dataset inputs may be a Hash. perform receives that Hash.
# - The clerk builds the question from lot, grade, and question keys.

require_relative "../../../support/runtime"

module ChiangRaiMiangLeaf
  # region: dataset
  # focus: dataset
  class LeafGrade < RubyLLM::Evaluation
    dataset File.expand_path("miang_leaf.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai
  # endregion: dataset

    INSTRUCTIONS = <<~TEXT.strip
      You are the leaf clerk at the miang yard outside Chiang Rai.
      Answer in one short sentence from the card only.
      Name lot CR-18 and 42 leaves.
    TEXT

    # region: fetch-values
    # focus: fetch_values
    def perform(input)
      lot, grade, question = input.fetch_values("lot", "grade", "question")
    # endregion: fetch-values
      # region: heredoc
      # focus: card
      card = <<~TEXT.strip
        Miang rack card, Chiang Rai, Friday 16 October 2026.
        Lot #{lot}, grade #{grade}, 42 leaves on the south rack.
        #{question}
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
  Multivitamin::Cassettes.play(__dir__, "miang_leaf") do
    report = ChiangRaiMiangLeaf::LeafGrade.conduct
  end
  puts report
end
