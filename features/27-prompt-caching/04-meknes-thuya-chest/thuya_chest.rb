# frozen_string_literal: true

# Prompt caching · 04 · Meknes thuya chest
#
# Teaches:
# - with_caching(false) stops RubyLLM from sending prompt_cache_options.
# - A provider may still cache implicitly. The request body has no ttl.
# - Passing nil raises ArgumentError; false is the off switch.

require_relative "../../../support/runtime"

module MeknesThuyaChest
  class ThuyaChest
    POLICY = (1..24).map { |n|
      "Meknes thuya standing order #{n}: chest #{n} is lot MKN-2026-1016-C#{n}."
    }.join(" ")

    INSTRUCTIONS = <<~TEXT.strip
      You are the chest clerk in Meknes.
      #{POLICY}
      Answer in one short sentence. Name Fatima and 09:20.
    TEXT

    BOARD = "Board: Fatima oils chest MKN-2026-1016-C1 at 09:20. When does Fatima oil?"

    Result = Struct.new(:brief, :nil_error, keyword_init: true)

    def self.conduct
      configure

      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      # region: argumenterror
      # focus: ArgumentError
      nil_error = nil
      begin
        chat.with_caching(nil)
      rescue ArgumentError => raised
        nil_error = raised
      end
      # endregion: argumenterror

      # region: with-caching
      # focus: false
      chat.with_caching(false)
      # endregion: with-caching
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      brief = chat.ask(BOARD)
      # endregion: ask

      # region: result-new
      # focus: Result.new
      Result.new(brief: brief.content, nil_error: nil_error)
      # endregion: result-new
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "thuya_chest") do
    result = MeknesThuyaChest::ThuyaChest.conduct
  end

  puts result.brief
  puts result.nil_error.class
end
