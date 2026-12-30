# frozen_string_literal: true

# Reranking · 10 · Nadi ginger shed
#
# Teaches:
# - model: is a required keyword. Omitting it raises ArgumentError
#   before any HTTP call.
# - There is no cassette file.

require_relative "../../../support/runtime"

module NadiGingerShed
  class GingerMissing
    QUERY = "Which crate is the Nadi ginger for the morning weigh?"
    CRATES = ["Crate 2, young ginger, 12 kilos.", "Crate 5, turmeric, not ginger."].freeze

    Result = Struct.new(:error, :keyword, keyword_init: true)

    def self.conduct
      configure

      error = nil
      begin
        RubyLLM.rerank(QUERY, CRATES)
      rescue ArgumentError => raised
        error = raised
      end

      Result.new(error: error, keyword: "model")
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "ginger_missing") do
    result = NadiGingerShed::GingerMissing.conduct
  end

  puts result.error.class
  puts result.error.message
end
