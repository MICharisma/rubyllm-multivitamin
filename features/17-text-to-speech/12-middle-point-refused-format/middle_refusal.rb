# frozen_string_literal: true

# Text to speech · 12 · Middle Point refused format
#
# Teaches:
# - format: "aiff" raises RubyLLM::BadRequestError on tts-1.
# - The message is Invalid response_format.
# - The cassette is the 400. There is no audio payload to shrink.

require_relative "../../../support/runtime"

module MiddlePointRefusedFormat
  # The inlet watch at Middle Point asked for an AIFF hail. The model
  # refuses that container.
  class MiddleRefusal
    # region: hail
    # focus: HAIL
    HAIL = "Middle Point. Aiff refused."
    # endregion: hail

    Result = Struct.new(:error_class, :message, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-speak
      # focus: format:
      RubyLLM.speak(HAIL, **Multivitamin::Models.speech(format: "aiff"))
      Result.new(error_class: nil, message: nil)
      # endregion: rubyllm-speak
    # region: badrequesterror
    # focus: BadRequestError
    rescue RubyLLM::BadRequestError => error
      Result.new(error_class: error.class, message: error.message)
    end
    # endregion: badrequesterror

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "middle_refusal") do
    result = MiddlePointRefusedFormat::MiddleRefusal.conduct
  end

  puts result.error_class
  puts result.message
end
