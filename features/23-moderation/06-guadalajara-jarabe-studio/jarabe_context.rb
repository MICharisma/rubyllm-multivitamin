# frozen_string_literal: true

# Moderation · 06 · Guadalajara jarabe studio
#
# Teaches:
# - default_moderation_model on a RubyLLM.context selects the pinned id
#   without passing model: on the call.
# - The global default stays omni-moderation-latest.
# - Bedrock guardrails need AWS this catalog does not have.

require_relative "../../../support/runtime"

module GuadalajaraJarabeStudio
  # The studio clerk in Guadalajara puts last winter's moderation pin on
  # a context so the jarabe card uses that id. The global default stays
  # latest. The card is clean.
  class JarabeContext
    CARD = <<~TEXT.strip
      Studio card at a Guadalajara jarabe rehearsal, Friday 16 October 2026.
      City notes: https://visitmexico.com/.
      First zapateado at 18:10. Second zapateado holds for Lupe.
      The skirt hems stay closed until the encore.
      When is the first zapateado?
    TEXT

    Result = Struct.new(:flagged, :model, :global_default, keyword_init: true)

    def self.conduct
      configure
      global_default = RubyLLM.config.default_moderation_model

      # region: rubyllm-context
      # focus: RubyLLM.context
      studio = RubyLLM.context do |config|
        config.default_moderation_model = Multivitamin::Models::OPENAI_MODERATION_PINNED
      end
      # endregion: rubyllm-context
      # region: moderate
      # focus: moderate
      moderation = studio.moderate(CARD)
      # endregion: moderate

      Result.new(
        # region: model
        # focus: moderation.model
        flagged: moderation.flagged?,
        model: moderation.model,
        global_default: global_default
      )
        # endregion: model
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "jarabe_context") do
    result = GuadalajaraJarabeStudio::JarabeContext.conduct
  end

  puts "flagged=#{result.flagged} model=#{result.model} global=#{result.global_default}"
end
