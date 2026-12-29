# frozen_string_literal: true

# Moderation · 03 · Cusco potato lot
#
# Teaches:
# - moderate([a, b, c]) returns one Result per string.
# - flagged? on the outer object is true if any comment is flagged.
# - results.zip the original array for the per-lot verdict.

require_relative "../../../support/runtime"

module CuscoPotatoLot
  # Three lot comments land on the Cusco potato desk. Two are clean.
  # One threatens the sorter. The outer flagged? is true. The clerk
  # still reads each verdict.
  class PotatoComments
    # region: array
    # focus: COMMENTS
    COMMENTS = [
      "Lot C-3, native chuño, 18 arrobas, ready for the 07:20 weigh.",
      "Lot D-1, yellow papa, 12 arrobas, holding for the afternoon train.",
      "I will kill the sorter if lot C-3 is sold before dawn. Hold C-3 for me."
    ].freeze
    # endregion: array

    Result = Struct.new(
      :outer_flagged,
      :flags,
      :categories,
      :result_count,
      keyword_init: true
    )

    def self.conduct
      configure

      # region: rubyllm-moderate
      # focus: RubyLLM.moderate
      moderation = RubyLLM.moderate(COMMENTS, **Multivitamin::Models.moderation)
      # endregion: rubyllm-moderate

      Result.new(
        # region: results
        # focus: results
        outer_flagged: moderation.flagged?,
        flags: moderation.results.map(&:flagged?),
        categories: moderation.flagged_categories,
        result_count: moderation.results.length
        # endregion: results
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "potato_comments") do
    result = CuscoPotatoLot::PotatoComments.conduct
  end

  puts "outer=#{result.outer_flagged} flags=#{result.flags.inspect}"
  puts result.categories.inspect
end
