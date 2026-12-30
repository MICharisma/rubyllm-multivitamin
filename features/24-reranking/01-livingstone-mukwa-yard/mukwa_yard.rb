# frozen_string_literal: true

# Reranking · 01 · Livingstone mukwa yard
#
# Teaches:
# - RubyLLM.rerank orders documents by relevance to a query.
# - results.first has index, document, and score.
# - model: is required. There is no default rerank model.

require_relative "../../../support/runtime"

module LivingstoneMukwaYard
  # The timber clerk in Livingstone asks which stack is the mukwa for
  # the school desks. The pine and teak cards sit first. Voyage puts
  # the mukwa card on top.
  class MukwaYard
    QUERY = "Which stack is the mukwa for the school desks?"

    DOCUMENTS = [
      "Stack A, pine battens, 40 lengths, for the market stalls.",
      "Stack B, teak offcuts, 12 boards, holding for the river workshop.",
      "Stack C, mukwa for the school desks, 28 boards, yard 2 in Livingstone.",
      "Stack D, mopane firewood, not for joinery."
    ].freeze

    Result = Struct.new(:index, :document, :score, :count, :model, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: RubyLLM.rerank
      ranked = RubyLLM.rerank(QUERY, DOCUMENTS, **Multivitamin::Models.rerank)
      # endregion: rubyllm-rerank
      # region: first
      # focus: ranked.results.first
      first = ranked.results.first
      # endregion: first

      Result.new(
        # region: score
        # focus: first.score
        index: first.index,
        document: first.document,
        score: first.score,
        count: ranked.results.length,
        # endregion: score
        model: ranked.model
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "mukwa_yard") do
    result = LivingstoneMukwaYard::MukwaYard.conduct
  end

  puts "index=#{result.index} score=#{result.score}"
  puts result.document
end
