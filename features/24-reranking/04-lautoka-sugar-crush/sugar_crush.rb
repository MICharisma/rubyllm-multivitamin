# frozen_string_literal: true

# Reranking · 04 · Lautoka sugar crush
#
# Teaches:
# - provider: :openrouter is explicit on the Voyage slug.
# - assume_model_exists: true keeps a registry miss from raising.
# - The mill query still puts the crush card first.

require_relative "../../../support/runtime"

module LautokaSugarCrush
  class SugarCrush
    QUERY = "Which mill card is the overnight crush at Lautoka mill 2?"

    CARDS = [
      "Labasa mill is offline for the weekend shut.",
      "Lautoka mill 2 overnight crush, 22:00 to 05:30, mill 2 only.",
      "Rarawai juice heaters, not a crush.",
      "Lautoka bagasse pile, not a mill card."
    ].freeze

    Result = Struct.new(:index, :document, :model, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: RubyLLM.rerank
      ranked = RubyLLM.rerank(
        QUERY,
        CARDS,
        **Multivitamin::Models.rerank,
      # endregion: rubyllm-rerank
        # region: assume-model-exists
        # focus: assume_model_exists
        provider: :openrouter,
        assume_model_exists: true
      )
        # endregion: assume-model-exists
      # region: first
      # focus: ranked.results.first
      first = ranked.results.first

      Result.new(
        index: first.index,
        document: first.document,
        model: ranked.model
      )
      # endregion: first
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sugar_crush") do
    result = LautokaSugarCrush::SugarCrush.conduct
  end

  puts "index=#{result.index} model=#{result.model}"
  puts result.document
end
