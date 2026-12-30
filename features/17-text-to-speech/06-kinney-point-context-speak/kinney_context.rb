# frozen_string_literal: true

# Text to speech · 06 · Kinney Point context speak
#
# Teaches:
# - ctx.speak uses the context's default_speech_model.
# - The global default_speech_model is left as it was.
# - ctx.speak returns the same Speech shape as RubyLLM.speak.

require_relative "../../../support/runtime"

module KinneyPointContextSpeak
  # The flood watch at Kinney Point on Marrowstone Island speaks through
  # a tenant context so the spit desk does not inherit the cheap tts-1
  # default.
  class KinneyContext
    HAIL = "Kinney Point. Marrowstone flood."

    Result = Struct.new(
      :context_model,
      :context_voice,
      :context_mime,
      :global_default,
      :context_default,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-context
      # focus: RubyLLM.context
      marrowstone = RubyLLM.context do |config|
        Multivitamin::Models.configure(config, provider: :openai)
        config.default_speech_model = Multivitamin::Models::OPENAI_SPEECH
      end
      # endregion: rubyllm-context

      # region: speak
      # focus: speak
      speech = marrowstone.speak(HAIL, provider: :openai)
      # endregion: speak

      # region: voice
      # focus: speech.voice
      Result.new(
        context_model: speech.model,
        context_voice: speech.voice,
        context_mime: speech.mime_type,
      # endregion: voice
        # region: default-speech-model
        # focus: default_speech_model
        global_default: RubyLLM.config.default_speech_model,
        context_default: marrowstone.config.default_speech_model
      )
        # endregion: default-speech-model
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "kinney_context") do
    result = KinneyPointContextSpeak::KinneyContext.conduct
  end

  puts "context #{result.context_model} default #{result.context_default}"
  puts "global #{result.global_default}"
end
