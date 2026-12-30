# frozen_string_literal: true

# Audio transcription · 08 · Kilisut Harbor diarized watch
#
# Teaches:
# - gpt-4o-transcribe-diarize labels speakers on segments.
# - The default response format is diarized_json.
# - Each segment hash carries speaker, text, start, and end.

require_relative "../../../support/runtime"

module KilisutHarborDiarize
  # Two voices share the Kilisut Harbor tape: the weather clerk on the
  # barometer, then the horn tender on visibility.
  class HarborWatch
    RECORDING = File.expand_path("kilisut-harbor-watch.mp3", __dir__)

    Result = Struct.new(:text, :model, :segments, keyword_init: true)

    def self.conduct
      configure
      tape = RubyLLM.transcribe(
        RECORDING,
        **Multivitamin::Models.transcribe(model: Multivitamin::Models::OPENAI_TRANSCRIBE_DIARIZE)
      )

      Result.new(text: tape.text, model: tape.model, segments: tape.segments)
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "kilisut_diarize") do
    result = KilisutHarborDiarize::HarborWatch.conduct
  end

  puts result.text
  Array(result.segments).each do |segment|
    puts "#{segment['speaker']}: #{segment['text']}"
  end
end
