# frozen_string_literal: true

# Prompt caching · 10 · Basel Fasnacht lantern
#
# Teaches:
# - A prefix under the provider minimum still turns automatic caching on.
# - tokens.cache_read can be 0. A miss is not an error.
# - Do not pad the standing order just to force a hit. ttl: is slot 02.

require_relative "../../../support/runtime"

module BaselFasnachtLantern
  class FasnachtLantern
    INSTRUCTIONS = <<~TEXT.strip
      You are the lantern clerk in Basel.
      Answer in one short sentence from the board only.
      Name Elsa and 14:10.
    TEXT

    BOARD = "Board: Elsa hangs lantern BSL-2026-1016-F2 at 14:10. When does Elsa hang?"

    Result = Struct.new(:brief, :cache_read, :input_tokens, keyword_init: true)

    def self.conduct
      configure

      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      # region: with-caching
      # focus: with_caching
      chat.with_caching
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      # endregion: with-caching
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: ask
      # focus: ask
      brief = chat.ask(BOARD)
      # endregion: ask

      Result.new(
        brief: brief.content,
        # region: cache-read
        # focus: brief.tokens.cache_read
        cache_read: brief.tokens.cache_read,
        input_tokens: brief.tokens.input
      )
        # endregion: cache-read
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "fasnacht_lantern") do
    result = BaselFasnachtLantern::FasnachtLantern.conduct
  end

  puts result.brief
  puts "cache_read=#{result.cache_read.inspect} input=#{result.input_tokens}"
end
