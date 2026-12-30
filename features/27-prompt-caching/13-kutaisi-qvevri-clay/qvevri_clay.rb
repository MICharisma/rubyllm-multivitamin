# frozen_string_literal: true

# Prompt caching · 13 · Kutaisi qvevri clay
#
# Teaches:
# - Capstone: named key, automatic caching, and a second ask.
# - cache_read on the follow-up is an Integer. Zero is legal.
# - ttl, mode, and breakpoint 400 on this slug; those are earlier slots.

require_relative "../../../support/runtime"

module KutaisiQvevriClay
  class QvevriClay
    POLICY = (1..36).map { |n|
      "Kutaisi qvevri standing order #{n}: pit #{n} holds jar KUT-2026-1016-Q#{n}, " \
        "seal with beeswax, do not mix Rkatsiteli with Saperavi."
    }.join(" ")

    INSTRUCTIONS = <<~TEXT.strip
      You are the qvevri clerk in Kutaisi.
      #{POLICY}
      Answer in one short sentence from the board only.
      Name Nino and 16:20.
    TEXT

    # region: cache-key
    # focus: CACHE_KEY
    BOARD = "Board: Nino seals jar KUT-2026-1016-Q6 at 16:20. When does Nino seal?"
    FOLLOW = "Does the standing order allow mixing Rkatsiteli with Saperavi? Answer No or Yes."
    CACHE_KEY = "kutaisi-qvevri-2026-1016"
    # endregion: cache-key

    Result = Struct.new(
      :opening,
      :follow_up,
      :cache_read,
      :cache_write,
      :roles,
      :input_tokens,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      # region: with-caching
      # focus: with_caching
      chat.with_caching(key: CACHE_KEY)
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      # endregion: with-caching
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: map
      # focus: map
      opening, follow_up = [BOARD, FOLLOW].map { |question| chat.ask(question) }
      # endregion: map

      Result.new(
        # region: cache-read
        # focus: follow_up.tokens.cache_read
        opening: opening.content,
        follow_up: follow_up.content,
        cache_read: follow_up.tokens.cache_read,
        cache_write: follow_up.tokens.cache_write,
        roles: chat.messages.map(&:role),
        input_tokens: follow_up.tokens.input
      )
        # endregion: cache-read
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "qvevri_clay") do
    result = KutaisiQvevriClay::QvevriClay.conduct
  end

  puts result.opening
  puts result.follow_up
  puts "cache_read=#{result.cache_read.inspect}"
end
