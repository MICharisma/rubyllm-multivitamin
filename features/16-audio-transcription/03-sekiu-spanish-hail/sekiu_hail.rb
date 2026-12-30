# frozen_string_literal: true

# Audio transcription · 03 · Sekiu Spanish hail
#
# Teaches:
# - language: sends an ISO 639-1 hint on the transcription request.
# - whisper-1 reports the language it heard on the Transcription.

require_relative "../../../support/runtime"

module SekiuSpanishHail
  # The Sekiu float hails Neah Bay in Spanish so the Makah pilot boat
  # hears the request for Alden in the language the skipper used.
  class SpanishHail
    # region: file-expand-path
    # focus: File.expand_path
    RECORDING = File.expand_path("sekiu-hail.mp3", __dir__)
    # endregion: file-expand-path

    Result = Struct.new(:text, :language, :model, keyword_init: true)

    def self.conduct
      configure
      # region: language
      # focus: "es"
      tape = RubyLLM.transcribe(
        RECORDING,
        **Multivitamin::Models.transcribe(model: Multivitamin::Models::OPENAI_TRANSCRIBE_WHISPER),
        language: "es"
      )
      # endregion: language

      # region: language-3
      # focus: tape.language
      Result.new(text: tape.text, language: tape.language, model: tape.model)
      # endregion: language-3
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sekiu_hail") do
    result = SekiuSpanishHail::SpanishHail.conduct
  end

  puts result.language
  puts result.text
end
