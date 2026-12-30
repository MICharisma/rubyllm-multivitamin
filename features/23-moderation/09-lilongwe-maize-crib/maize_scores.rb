# frozen_string_literal: true

# Moderation · 09 · Lilongwe maize crib
#
# Teaches:
# - A clean hail still has category_scores keys. The names are empty.
# - Bedrock is the provider that returns empty scores; OpenAI does not.
# - raw still holds the provider body.

require_relative "../../../support/runtime"

module LilongweMaizeCrib
  # The crib clerk in Lilongwe screens a clean fill-notice. Omni-moderation
  # returns scores for every family and flags none of them. The notice
  # goes on the board.
  class MaizeScores
    NOTICE = <<~TEXT.strip
      Fill notice at a Lilongwe maize crib, Friday 16 October 2026.
      City notes: https://www.lilongwe.gov.mw/.
      Crib 2 takes 40 bags at 06:40. Crib 3 holds seed maize.
      When does crib 2 fill?
    TEXT

    Result = Struct.new(
      :flagged,
      :categories,
      :score_keys,
      :raw_keys,
      keyword_init: true
    )

    def self.conduct
      configure

      # region: rubyllm-moderate
      # focus: RubyLLM.moderate
      moderation = RubyLLM.moderate(NOTICE, **Multivitamin::Models.moderation)
      # endregion: rubyllm-moderate

      Result.new(
        # region: category-scores
        # focus: category_scores
        flagged: moderation.flagged?,
        categories: moderation.flagged_categories,
        score_keys: moderation.category_scores.keys.sort,
        # endregion: category-scores
        # region: raw
        # focus: moderation.raw
        raw_keys: Array(moderation.raw&.[]("results")).fetch(0, {}).keys.sort
      )
        # endregion: raw
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "maize_scores") do
    result = LilongweMaizeCrib::MaizeScores.conduct
  end

  puts "flagged=#{result.flagged} scores=#{result.score_keys.inspect}"
end
