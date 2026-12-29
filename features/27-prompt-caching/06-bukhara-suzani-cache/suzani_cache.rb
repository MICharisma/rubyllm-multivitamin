# frozen_string_literal: true

# Prompt caching · 06 · Bukhara suzani cache
#
# Teaches:
# - RubyLLM.cache creates a Gemini/Vertex CachedContent resource.
# - OpenAI answers RubyLLM::Error before any HTTP call.
# - There is no cassette file. cache.renew is the same family.

require_relative "../../../support/runtime"

module BukharaSuzaniCache
  class SuzaniCache
    POLICY = (1..12).map { |n|
      "Bukhara suzani standing order #{n}: hanging #{n} is lot BKH-2026-1016-S#{n}, " \
        "Dilshod stitches the border at the Registan stall."
    }.join(" ")

    Result = Struct.new(:error, :message, keyword_init: true)

    def self.conduct
      configure

      error = nil
      begin
        # region: rubyllm-cache
        # focus: RubyLLM.cache
        RubyLLM.cache(
          POLICY,
          model: Multivitamin::Models::OPENAI_CHAT,
          provider: :openai,
        # endregion: rubyllm-cache
          # region: ttl
          # focus: ttl
          ttl: 3600
        )
          # endregion: ttl
      # region: rubyllm-error
      # focus: RubyLLM::Error
      rescue RubyLLM::Error => raised
        error = raised
      end

      Result.new(error: error, message: error&.message)
      # endregion: rubyllm-error
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "suzani_cache") do
    result = BukharaSuzaniCache::SuzaniCache.conduct
  end

  puts result.error.class
  puts result.message
end
