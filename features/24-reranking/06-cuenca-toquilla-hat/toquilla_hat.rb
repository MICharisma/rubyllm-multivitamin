# frozen_string_literal: true

# Reranking · 06 · Cuenca toquilla hat
#
# Teaches:
# - A Spanish query still ranks mixed Spanish and English cards.
# - Vertex semantic-ranker needs GCP this catalog does not have.
# - The bloque fino card still lands first.

require_relative "../../../support/runtime"

module CuencaToquillaHat
  class ToquillaHat
    # region: array
    # focus: BLOCKS
    QUERY = "¿Cuál bloque es el fino de toquilla para el sombrero de gala?"

    BLOCKS = [
      "Block A, coarse toquilla, market hats only.",
      "Block C, bloque fino de toquilla para el sombrero de gala, 40 copas, Cuenca.",
      "Block D, dyed brim offcuts, not gala.",
      "English card: Panama-style brim mill, not Cuenca toquilla."
    ].freeze
    # endregion: array

    Result = Struct.new(:index, :document, :score, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: RubyLLM.rerank
      ranked = RubyLLM.rerank(QUERY, BLOCKS, **Multivitamin::Models.rerank)
      first = ranked.results.first
      # endregion: rubyllm-rerank

      Result.new(
        # region: score
        # focus: first.score
        index: first.index,
        document: first.document,
        score: first.score
      )
        # endregion: score
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "toquilla_hat") do
    result = CuencaToquillaHat::ToquillaHat.conduct
  end

  puts "index=#{result.index}"
  puts result.document
end
