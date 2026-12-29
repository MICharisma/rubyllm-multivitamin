# frozen_string_literal: true

# Evaluations · 12 · Bujumbura drum-skin failing case
#
# Teaches:
# - A trial fails when the spoken answer disagrees with expected_output.
# - report.passed? is false when any trial fails.
# - The fail reason sits on the correctness evaluation.

require_relative "../../../support/runtime"

module BujumburaDrumSkin
  class SkinCount < RubyLLM::Evaluation
    dataset File.expand_path("drum_skin.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai

    INSTRUCTIONS = <<~TEXT.strip
      You are the skin clerk at the drum loft in Bujumbura.
      Answer in one short sentence from the mis-posted card only.
      The card in your hand says 18 skins. Name 18 and Immaculee.
      Do not correct the card.
    TEXT

    # region: heredoc
    # focus: card
    def perform(input)
      card = <<~TEXT.strip
        Bujumbura drum-loft card, Friday 16 October 2026.
        The slip on the peg says 18 skins. Immaculee tensions the next hoop.
        The yard book, which you must not use, still lists 14.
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
  Multivitamin::Cassettes.play(__dir__, "drum_skin") do
    report = BujumburaDrumSkin::SkinCount.conduct
  end
  puts report
end
