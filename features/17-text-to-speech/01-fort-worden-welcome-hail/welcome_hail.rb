# frozen_string_literal: true

# Text to speech · 01 · Fort Worden welcome hail
#
# Teaches:
# - RubyLLM.speak returns a RubyLLM::Speech.
# - model: and provider: select tts-1 on OpenAI.
# - The omitted voice: is sent as alloy. The omitted format: is mp3.
# - mime_type is audio/mpeg.

require_relative "../../../support/runtime"

module FortWordenWelcomeHail
  # The incoming watch at Fort Worden wants a short hail for the fog on
  # the spit before Alden clears the kelp ledge.
  class WelcomeHail
    # region: hail
    # focus: HAIL
    HAIL = "Fort Worden hail. Fog on the spit."
    # endregion: hail

    Result = Struct.new(:speech, :model, :voice, :format, :mime_type, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-speak
      # focus: RubyLLM.speak
      speech = RubyLLM.speak(HAIL, **Multivitamin::Models.speech)
      # endregion: rubyllm-speak

      # region: mime-type
      # focus: speech.mime_type
      Result.new(
        speech: speech,
        model: speech.model,
        voice: speech.voice,
        format: speech.format,
        mime_type: speech.mime_type
      )
      # endregion: mime-type
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "welcome_hail") do
    result = FortWordenWelcomeHail::WelcomeHail.conduct
  end

  puts result.model
  puts result.voice
  puts result.mime_type
end
