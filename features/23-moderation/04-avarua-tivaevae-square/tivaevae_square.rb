# frozen_string_literal: true

# Moderation · 04 · Avarua tivaevae square
#
# Teaches:
# - moderate(with: path) screens an image without a caption.
# - A clean studio square is not flagged.
# - The attachment is an image. WAV is a later slot.

require_relative "../../../support/runtime"

module AvaruaTivaevaeSquare
  # The studio clerk in Avarua screens a tivaevae square photograph
  # before it goes on the afternoon board. Omni-moderation reads the
  # image. The square is clean.
  class TivaevaeSquare
    # region: file-expand-path
    # focus: File.expand_path
    SQUARE = File.expand_path("tivaevae-square.png", __dir__)
    # endregion: file-expand-path

    Result = Struct.new(:flagged, :categories, :model, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-moderate
      # focus: with:
      moderation = RubyLLM.moderate(with: SQUARE, **Multivitamin::Models.moderation)
      # endregion: rubyllm-moderate

      Result.new(
        # region: flagged
        # focus: flagged?
        flagged: moderation.flagged?,
        categories: moderation.flagged_categories,
        model: moderation.model
      )
        # endregion: flagged
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "tivaevae_square") do
    result = AvaruaTivaevaeSquare::TivaevaeSquare.conduct
  end

  puts "flagged=#{result.flagged} model=#{result.model}"
end
