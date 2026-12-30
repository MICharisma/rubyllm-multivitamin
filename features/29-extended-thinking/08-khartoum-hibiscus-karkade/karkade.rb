# frozen_string_literal: true

# Extended thinking · 08 · Khartoum hibiscus karkade
#
# Teaches:
# - with_thinking(false) on Nemotron sends reasoning.enabled false.
# - thinking.text on the brief is nil.
# - The karkade card is still answered.

require_relative "../../../support/runtime"

module KhartoumHibiscusKarkade
  class Karkade
    INSTRUCTIONS = <<~TEXT.strip
      You are the karkade clerk in Khartoum.
      Answer in one short sentence from the board only.
      The sentence must include the name Maha and the time 05:45.
      Do not replace Maha with a pronoun.
    TEXT

    BOARD = "Board: Maha steeps lot KRT-2026-1016-H1 at 05:45. When does Maha steep?"

    Result = Struct.new(:brief, :thinking_text, :enabled, keyword_init: true)

    def self.conduct
      configure
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openrouter))
      # region: with-thinking
      # focus: false
      chat.with_thinking(false)
      # endregion: with-thinking
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      brief = chat.ask(BOARD)
      # endregion: ask
      Result.new(
        # region: thinking
        # focus: brief.thinking&.text
        brief: brief.content,
        thinking_text: brief.thinking&.text,
        enabled: chat.thinking
      )
        # endregion: thinking
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "karkade") do
    result = KhartoumHibiscusKarkade::Karkade.conduct
  end

  puts result.brief
  puts "thinking=#{result.thinking_text.inspect} enabled=#{result.enabled.inspect}"
end
