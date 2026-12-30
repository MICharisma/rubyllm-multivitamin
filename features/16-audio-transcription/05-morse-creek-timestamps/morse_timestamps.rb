# frozen_string_literal: true

# Audio transcription · 05 · Morse Creek word timestamps
#
# Teaches:
# - timestamps: [:word, :segment] on whisper-1 asks for both granularities.
# - The request becomes verbose_json with timestamp_granularities.
# - words and segments are arrays of hashes with start and end.

require_relative "../../../support/runtime"

module MorseCreekTimestamps
  # The sounding skiff off Morse Creek files a five-fathom soft-mud tape
  # so the Port Angeles desk can mark when each word was spoken.
  class CreekSounding
    RECORDING = File.expand_path("morse-creek-sounding.mp3", __dir__)

    Result = Struct.new(
      :text,
      :model,
      :duration,
      :words,
      :segments,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-transcribe
      # focus: RubyLLM.transcribe
      tape = RubyLLM.transcribe(
        RECORDING,
        **Multivitamin::Models.transcribe(model: Multivitamin::Models::OPENAI_TRANSCRIBE_WHISPER),
      # endregion: rubyllm-transcribe
        # region: timestamps
        # focus: timestamps
        timestamps: %i[word segment]
      )
        # endregion: timestamps

      Result.new(
        # region: duration
        # focus: tape.duration
        text: tape.text,
        model: tape.model,
        duration: tape.duration,
        words: tape.words,
        segments: tape.segments
        # endregion: duration
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "morse_timestamps") do
    result = MorseCreekTimestamps::CreekSounding.conduct
  end

  puts result.text
  puts "words #{result.words&.length} segments #{result.segments&.length} duration #{result.duration}"
end
