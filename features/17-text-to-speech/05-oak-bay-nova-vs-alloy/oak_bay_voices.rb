# frozen_string_literal: true

# Text to speech · 05 · Oak Bay nova vs alloy
#
# Teaches:
# - Two speak calls with the same hail and different voice: values.
# - Each request names the voice that was asked for.
# - Both recordings stay on tts-1.

require_relative "../../../support/runtime"

module OakBayNovaVsAlloy
  # The range keeper at Oak Bay files the same bearing hail in nova for
  # the front range and in alloy for the rear, so the packets can tell
  # which light is speaking.
  class OakBayVoices
    HAIL = "Oak Bay range. Alden on the bearing."

    Result = Struct.new(:nova_voice, :alloy_voice, :nova_model, :alloy_model, keyword_init: true)

    def self.conduct
      configure
      # region: map
      # focus: map
      nova, alloy = %w[nova alloy].map do |voice|
      # endregion: map
        # region: rubyllm-speak
        # focus: voice:
        RubyLLM.speak(HAIL, **Multivitamin::Models.speech(voice:))
      end
        # endregion: rubyllm-speak

      # region: voice
      # focus: nova.voice
      Result.new(
        nova_voice: nova.voice,
        alloy_voice: alloy.voice,
        nova_model: nova.model,
        alloy_model: alloy.model
      )
      # endregion: voice
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "oak_bay_voices") do
    result = OakBayNovaVsAlloy::OakBayVoices.conduct
  end

  puts result.nova_voice
  puts result.alloy_voice
end
