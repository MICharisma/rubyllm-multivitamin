# frozen_string_literal: true

# Prompt caching · 07 · Palembang songket
#
# Teaches:
# - A second ask on the same chat can report tokens.cache_read.
# - Zero is a legal miss. The field is an Integer, not omitted.
# - Keep the standing order at the front on both turns.

require_relative "../../../support/runtime"

module PalembangSongket
  class Songket
    POLICY = (1..36).map { |n|
      "Palembang songket standing order #{n}: loom #{n} holds cloth PLB-2026-1016-S#{n}, " \
        "gold thread faces the Musi, do not mix the supplemental weft with the ground."
    }.join(" ")

    INSTRUCTIONS = <<~TEXT.strip
      You are the loom clerk in Palembang.
      #{POLICY}
      Answer in one short sentence from the board only.
      Name Wati and 11:30.
    TEXT

    BOARD = "Board: Wati starts cloth PLB-2026-1016-S5 at 11:30. When does Wati start?"
    FOLLOW = "Does the standing order allow mixing the supplemental weft with the ground? Answer No or Yes."

    Result = Struct.new(
      :opening,
      :follow_up,
      :cache_read,
      :cache_write,
      :input_tokens,
      :roles,
      keyword_init: true
    )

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
      opening = chat.ask(BOARD)
      follow_up = chat.ask(FOLLOW)
      # endregion: ask

      Result.new(
        opening: opening.content,
        follow_up: follow_up.content,
        # region: cache-write
        # focus: follow_up.tokens.cache_write
        cache_read: follow_up.tokens.cache_read,
        cache_write: follow_up.tokens.cache_write,
        input_tokens: follow_up.tokens.input,
        roles: chat.messages.map(&:role)
        # endregion: cache-write
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "songket") do
    result = PalembangSongket::Songket.conduct
  end

  puts result.opening
  puts result.follow_up
  puts "cache_read=#{result.cache_read.inspect} cache_write=#{result.cache_write.inspect}"
end
