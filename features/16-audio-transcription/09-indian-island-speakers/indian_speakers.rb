# frozen_string_literal: true

# Audio transcription · 09 · Indian Island known-speaker clips
#
# Teaches:
# - speaker_names: and speaker_references: identify known voices.
# - References are short clips of Alden and Calder, two to ten seconds.
# - The request sends known_speaker_names and known_speaker_references.

require_relative "../../../support/runtime"

module IndianIslandSpeakers
  # The ammunition-pier watch at Indian Island files a two-voice tape and
  # hands the desk reference clips of Alden and Calder so the labels match
  # the standing watch bill.
  class KnownVoices
    # region: hash
    # focus: VOICES
    RECORDING = File.expand_path("indian-island-watch.mp3", __dir__)
    ALDEN = File.expand_path("alden-reference.mp3", __dir__)
    CALDER = File.expand_path("calder-reference.mp3", __dir__)
    VOICES = { "Alden" => ALDEN, "Calder" => CALDER }.freeze
    # endregion: hash

    Result = Struct.new(:text, :model, :segments, :speakers, keyword_init: true)

    def self.conduct
      configure
      # region: speaker-references
      # focus: speaker_references
      tape = RubyLLM.transcribe(
        RECORDING,
        **Multivitamin::Models.transcribe(model: Multivitamin::Models::OPENAI_TRANSCRIBE_DIARIZE),
        speaker_names: VOICES.keys,
        speaker_references: VOICES.values
      )
      # endregion: speaker-references
      # region: filter-map
      # focus: filter_map
      speakers = Array(tape.segments).filter_map { |segment| segment["speaker"] || segment[:speaker] }
      # endregion: filter-map

      # region: segments
      # focus: tape.segments
      Result.new(text: tape.text, model: tape.model, segments: tape.segments, speakers: speakers)
      # endregion: segments
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "indian_speakers") do
    result = IndianIslandSpeakers::KnownVoices.conduct
  end

  puts result.speakers.inspect
  puts result.text
end
