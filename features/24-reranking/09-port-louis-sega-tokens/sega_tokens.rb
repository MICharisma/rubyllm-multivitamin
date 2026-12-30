# frozen_string_literal: true

# Reranking · 09 · Port Louis sega tokens
#
# Teaches:
# - rerank.tokens.input and rerank.cost.total sit on the same ledger as chat.
# - Voyage on OpenRouter reports usage when the body carries it.
# - A nil token count is still a legal provider answer.

require_relative "../../../support/runtime"

module PortLouisSegaTokens
  class SegaTokens
    QUERY = "Which set is the Saturday sega at the Port Louis market?"

    SETS = [
      "Sunday séga at Flic-en-Flac, beach stage.",
      "Saturday sega at the Port Louis market, 18:00, ravanne and triangle.",
      "Monday rehearsal, no public set.",
      "Hotel lobby piano, not sega."
    ].freeze

    Result = Struct.new(:index, :input_tokens, :cost, :model, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: RubyLLM.rerank
      ranked = RubyLLM.rerank(QUERY, SETS, **Multivitamin::Models.rerank)
      # endregion: rubyllm-rerank

      Result.new(
        # region: first
        # focus: first
        index: ranked.results.first.index,
        # endregion: first
        # region: tokens
        # focus: ranked.tokens.input
        input_tokens: ranked.tokens.input,
        cost: ranked.cost.total,
        model: ranked.model
      )
        # endregion: tokens
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sega_tokens") do
    result = PortLouisSegaTokens::SegaTokens.conduct
  end

  puts "index=#{result.index} tokens=#{result.input_tokens.inspect} cost=#{result.cost.inspect}"
end
