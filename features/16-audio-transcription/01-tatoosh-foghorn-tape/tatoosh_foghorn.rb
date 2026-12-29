# frozen_string_literal: true

# Audio transcription · 01 · Tatoosh foghorn tape
#
# Teaches:
# - RubyLLM.transcribe turns a recording into a RubyLLM::Transcription.
# - model: and provider: select gpt-transcribe on OpenAI.
# - text and model are read off that object.

require_relative "../../../support/runtime"

module TatooshFoghornTape
  # The foghorn tender at Tatoosh Island files the morning visibility tape
  # before the watch at Cape Flattery copies it into the horn log.
  class FoghornTape
    # region: file-expand-path
    # focus: File.expand_path
    RECORDING = File.expand_path("tatoosh-foghorn.mp3", __dir__)
    # endregion: file-expand-path

    Result = Struct.new(:text, :model, :klass, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-transcribe
      # focus: RubyLLM.transcribe
      tape = RubyLLM.transcribe(RECORDING, **Multivitamin::Models.transcribe)
      # endregion: rubyllm-transcribe

      # region: class
      # focus: class
      Result.new(
        text: tape.text,
        model: tape.model,
        klass: tape.class.name
      )
      # endregion: class
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "tatoosh_foghorn") do
    result = TatooshFoghornTape::FoghornTape.conduct
  end

  puts result.model
  puts result.text
end
