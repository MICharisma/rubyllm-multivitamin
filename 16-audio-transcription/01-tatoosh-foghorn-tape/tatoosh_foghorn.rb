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
    RECORDING = File.expand_path("tatoosh-foghorn.mp3", __dir__)

    Result = Struct.new(:text, :model, :klass, keyword_init: true)

    def self.conduct
      configure
      tape = RubyLLM.transcribe(RECORDING, **Multivitamin::Models.transcribe)

      Result.new(
        text: tape.text,
        model: tape.model,
        klass: tape.class.name
      )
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
