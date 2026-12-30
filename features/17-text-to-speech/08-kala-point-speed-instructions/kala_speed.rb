# frozen_string_literal: true

# Text to speech · 08 · Kala Point speed instructions
#
# Teaches:
# - provider_options: merges OpenAI instructions and speed onto the payload.
# - Those keys sit beside model, input, and voice.
# - tts-1 accepts the fields. The clip stays short.

require_relative "../../../support/runtime"

module KalaPointSpeedInstructions
  # The bluff watch at Kala Point wants the hail spoken slowly, with a
  # calm delivery, so the packets in Port Townsend Bay can copy it.
  class KalaSpeed
    # region: instructions
    # focus: INSTRUCTIONS
    HAIL = "Kala Point. Slow the hail."
    INSTRUCTIONS = "Speak slowly, as a calm bluff watch copying a card."
    # endregion: instructions

    Result = Struct.new(:model, :voice, :format, keyword_init: true)

    def self.conduct
      configure
      # region: provider-options
      # focus: provider_options
      speech = RubyLLM.speak(
        HAIL,
        **Multivitamin::Models.speech(
          provider_options: {
            instructions: INSTRUCTIONS,
      # endregion: provider-options
            # region: speed
            # focus: speed
            speed: 0.85
          }
        )
      )
            # endregion: speed

      Result.new(
        # region: format
        # focus: speech.format
        model: speech.model,
        voice: speech.voice,
        format: speech.format
        # endregion: format
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "kala_speed") do
    result = KalaPointSpeedInstructions::KalaSpeed.conduct
  end

  puts result.model
  puts result.format
end
