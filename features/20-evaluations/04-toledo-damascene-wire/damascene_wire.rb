# frozen_string_literal: true

# Evaluations · 04 · Toledo damascene-wire tool
#
# Teaches:
# - perform may force a tool so the conversation holds a tool turn.
# - The grader still sees the spoken answer. tool_calls sit on the evidence.

require_relative "../../../support/runtime"

module ToledoDamasceneWire
  class PostedDamasceneCard < RubyLLM::Tool
    description "Reads the damascene wire card posted at the Toledo yard"

    def self.tool_name
      "posted_damascene_card"
    end

    CARD = <<~TEXT.strip
      Toledo damascene card for Friday 16 October 2026.
      Bed TD-South, 14 wires, cart Inés alongside at 07:10.
    TEXT

    # region: execute
    # focus: execute
    def execute
      CARD
    end
    # endregion: execute
  end

  # region: dataset
  # focus: dataset
  class WireCount < RubyLLM::Evaluation
    dataset File.expand_path("damascene_wire.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai
  # endregion: dataset

    INSTRUCTIONS = <<~TEXT.strip
      You are the wire clerk at the damascene yard in Toledo.
      Call posted_damascene_card once. Then answer in two short sentences.
      Include the wire count and the cart name from the card.
    TEXT

    # region: perform
    # focus: perform
    def perform(input)
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
    # endregion: perform
      # region: with-tool-options
      # focus: with_tool_options
      chat.with_tools(PostedDamasceneCard)
      chat.with_tool_options(choice: PostedDamasceneCard)
      chat.ask(input)
    end
      # endregion: with-tool-options

    def self.conduct
      configure
      run
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end
  end
end

if $PROGRAM_NAME == __FILE__
  report = nil
  Multivitamin::Cassettes.play(__dir__, "damascene_wire") do
    report = ToledoDamasceneWire::WireCount.conduct
  end
  puts report
end
