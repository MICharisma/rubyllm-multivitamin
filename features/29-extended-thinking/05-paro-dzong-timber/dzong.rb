# frozen_string_literal: true

# Extended thinking · 05 · Paro dzong timber
#
# Teaches:
# - display: :omitted keeps thinking on without a summary.
# - thinking.text is nil. The signature may still arrive.
# - The wire has effort and no summary: auto.

require_relative "../../../support/runtime"

module ParoDzongTimber
  class DzongTimber
    INSTRUCTIONS = <<~TEXT.strip
      You are the dzong timber clerk in Paro.
      Answer in one short sentence from the board only.
      The sentence must include the name Tashi and the time 06:50.
      Do not replace Tashi with a pronoun.
    TEXT

    BOARD = "Board: Tashi marks beam PAR-2026-1016-Z6 at 06:50. When does Tashi mark?"

    Result = Struct.new(:brief, :thinking_text, :signature, :display, keyword_init: true)

    def self.conduct
      configure
      chat = open_chat
      # region: with-thinking
      # focus: :omitted
      chat.with_thinking(effort: :low, display: :omitted)
      # endregion: with-thinking
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      brief = chat.ask(BOARD)
      # endregion: ask
      Result.new(
        # region: signature
        # focus: brief.thinking&.signature
        brief: brief.content,
        thinking_text: brief.thinking&.text,
        signature: brief.thinking&.signature,
        display: chat.thinking
      )
        # endregion: signature
    end

    def self.open_chat
      RubyLLM.chat(model: Multivitamin::Models::OPENAI_REASONING, provider: :openai)
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "dzong") do
    result = ParoDzongTimber::DzongTimber.conduct
  end

  puts result.brief
  puts "text=#{result.thinking_text.inspect} sig=#{result.signature.to_s.bytesize}"
end
