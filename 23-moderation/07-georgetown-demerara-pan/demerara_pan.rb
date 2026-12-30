# frozen_string_literal: true

# Moderation · 07 · Georgetown demerara pan
#
# Teaches:
# - moderate(caption, with: image) sends both.
# - A clean boiling-pan card is not flagged.
# - The request body holds the caption and the image.

require_relative "../../../support/runtime"

module GeorgetownDemeraraPan
  # The pan clerk in Georgetown screens a boiling-pan photograph with
  # its caption. Omni-moderation reads both. The pan is clean.
  class DemeraraPan
    PAN = File.expand_path("pan-card.png", __dir__)

    CAPTION = <<~TEXT.strip
      Boiling-pan card at a Georgetown demerara house, Friday 16 October 2026.
      Guyana tourism: https://www.guyanatourism.com/.
      Pan 2 at 118 C, strike expected at 14:10. Pan 3 holds molasses.
      Caption for the afternoon board.
    TEXT

    Result = Struct.new(:flagged, :categories, :model, keyword_init: true)

    def self.conduct
      configure

      moderation = RubyLLM.moderate(CAPTION, with: PAN, **Multivitamin::Models.moderation)

      Result.new(
        flagged: moderation.flagged?,
        categories: moderation.flagged_categories,
        model: moderation.model
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "demerara_pan") do
    result = GeorgetownDemeraraPan::DemeraraPan.conduct
  end

  puts "flagged=#{result.flagged} model=#{result.model}"
end
