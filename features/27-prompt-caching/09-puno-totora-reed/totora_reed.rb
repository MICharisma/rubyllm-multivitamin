# frozen_string_literal: true

# Prompt caching · 09 · Puno totora reed
#
# Teaches:
# - with_caching(mode: "implicit") still sends prompt_cache_options.mode.
# - gpt-4.1-mini answers HTTP 400: prompt_cache_options is not supported.
# - Slot 03 used cache_until_here; this slot is the mode option.

require_relative "../../../support/runtime"

module PunoTotoraReed
  class TotoraReed
    POLICY = (1..24).map { |n|
      "Puno totora standing order #{n}: bundle #{n} holds lot PNO-2026-1016-T#{n}."
    }.join(" ")

    INSTRUCTIONS = <<~TEXT.strip
      You are the reed clerk in Puno.
      #{POLICY}
      Answer in one short sentence from the card only.
      Name Yma and 04:10.
    TEXT

    CARD = "Reed card: Yma binds lot PNO-2026-1016-T7 at 04:10. When does Yma bind?"

    Result = Struct.new(:error, keyword_init: true)

    def self.conduct
      configure

      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      # region: with-caching
      # focus: with_caching
      chat.with_caching(mode: "implicit")
      # endregion: with-caching
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      error = nil
      begin
        chat.ask(CARD)
      # endregion: ask
      # region: badrequesterror
      # focus: BadRequestError
      rescue RubyLLM::BadRequestError => raised
        error = raised
      end

      Result.new(error: error)
      # endregion: badrequesterror
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "totora_reed") do
    result = PunoTotoraReed::TotoraReed.conduct
  end

  puts result.error.class
  puts result.error.message
end
