# frozen_string_literal: true

# Reranking · 05 · Jos plateau strawberry
#
# Teaches:
# - A second Voyage slug, rerank-2.5, is not the lite default.
# - The request body names the full slug.
# - The ripe-bed card still lands first.

require_relative "../../../support/runtime"

module JosPlateauStrawberry
  class StrawberryFull
    QUERY = "Which bed is the ripe Jos plateau strawberry for the morning crate?"

    BEDS = [
      "Bed 1, green fruit, hold until Thursday.",
      "Bed 4, ripe Jos plateau strawberry for the morning crate, 18 kilos.",
      "Bed 7, runner nursery, not fruit.",
      "Bed 9, mulch only."
    ].freeze

    Result = Struct.new(:index, :document, :model, :requested, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: model:
      ranked = RubyLLM.rerank(
        QUERY,
        BEDS,
        **Multivitamin::Models.rerank(model: Multivitamin::Models::OPENROUTER_RERANK_FULL)
      )
      # endregion: rubyllm-rerank
      # region: first
      # focus: ranked.results.first
      first = ranked.results.first
      # endregion: first

      Result.new(
        # region: model
        # focus: ranked.model
        index: first.index,
        document: first.document,
        model: ranked.model,
        requested: Multivitamin::Models::OPENROUTER_RERANK_FULL
      )
        # endregion: model
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "strawberry_full") do
    result = JosPlateauStrawberry::StrawberryFull.conduct
  end

  puts "index=#{result.index} model=#{result.model}"
  puts result.document
end
