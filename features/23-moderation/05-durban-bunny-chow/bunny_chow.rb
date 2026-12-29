# frozen_string_literal: true

# Moderation · 05 · Durban bunny chow
#
# Teaches:
# - model: selects a pinned OpenAI moderation id.
# - omni-moderation-2024-09-26 is not the default latest alias.
# - A clean counter hail is still not flagged.

require_relative "../../../support/runtime"

module DurbanBunnyChow
  # The counter clerk in Durban pins a dated moderation model so a
  # replay of last winter's hail uses the same id. The bunny-chow card
  # is clean on that pin.
  class BunnyChow
    HAIL = <<~TEXT.strip
      Counter hail at a Durban bunny-chow shop, Friday 16 October 2026.
      City notes: https://www.durban.gov.za/.
      Mutton quarter ready at 11:30. Bean quarter holds for Sibusiso.
      The chilli oil stays closed until the afternoon rush.
      When is the mutton quarter ready?
    TEXT

    Result = Struct.new(:flagged, :model, :requested, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-moderate
      # focus: model:
      moderation = RubyLLM.moderate(
        HAIL,
        **Multivitamin::Models.moderation(model: Multivitamin::Models::OPENAI_MODERATION_PINNED)
      )
      # endregion: rubyllm-moderate

      Result.new(
        # region: flagged
        # focus: flagged?
        flagged: moderation.flagged?,
        model: moderation.model,
        # endregion: flagged
        # region: openai-moderation-pinned
        # focus: OPENAI_MODERATION_PINNED
        requested: Multivitamin::Models::OPENAI_MODERATION_PINNED
      )
        # endregion: openai-moderation-pinned
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "bunny_chow") do
    result = DurbanBunnyChow::BunnyChow.conduct
  end

  puts "flagged=#{result.flagged} model=#{result.model}"
end
