# frozen_string_literal: true

# Moderation · 12 · Gqeberha cycad nursery
#
# Teaches:
# - result.raw is the original provider body.
# - OpenAI assessments live under results[0].category_applied_input_types.
# - flagged_categories is still the application API.

require_relative "../../../support/runtime"

module GqeberhaCycadNursery
  # The nursery clerk in Gqeberha screens a clean accession notice and
  # logs the raw assessments. The application still reads flagged? off
  # the wrapper.
  class CycadRaw
    NOTICE = <<~TEXT.strip
      Accession notice at a Gqeberha cycad nursery, Friday 16 October 2026.
      SANBI notes: https://www.sanbi.org/.
      Bed 4 holds Encephalartos altensteinii, 12 offsets, water at 06:50.
      When does bed 4 water?
    TEXT

    Result = Struct.new(
      :flagged,
      :raw_id,
      :applied_types,
      :score_keys,
      keyword_init: true
    )

    def self.conduct
      configure

      # region: raw
      # focus: raw
      moderation = RubyLLM.moderate(NOTICE, **Multivitamin::Models.moderation)
      first = Array(moderation.raw&.[]("results")).fetch(0, {})
      # endregion: raw

      Result.new(
        # region: flagged
        # focus: flagged?
        flagged: moderation.flagged?,
        raw_id: moderation.raw&.[]("id"),
        # endregion: flagged
        # region: category-applied-input-types
        # focus: category_applied_input_types
        applied_types: first["category_applied_input_types"],
        score_keys: moderation.category_scores.keys.sort
      )
        # endregion: category-applied-input-types
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "cycad_raw") do
    result = GqeberhaCycadNursery::CycadRaw.conduct
  end

  puts "flagged=#{result.flagged} id=#{result.raw_id}"
  puts result.applied_types.inspect
end
