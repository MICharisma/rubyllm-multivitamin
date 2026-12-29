# frozen_string_literal: true

# Audio transcription · 07 · Mystery Bay streamed deltas
#
# Teaches:
# - A block on transcribe yields TranscriptionChunk objects.
# - delta? chunks carry text to append. done? is the final event.
# - The call still returns the completed Transcription.

require_relative "../../../support/runtime"

module MysteryBayStream
  # The oyster-float watch at Mystery Bay, on Marrowstone Island, streams
  # the skiff tape so the Port Townsend desk can post each phrase as it
  # lands.
  class SkiffStream
    RECORDING = File.expand_path("mystery-bay-skiff.mp3", __dir__)

    Chunk = Struct.new(:type, :delta, :delta_flag, :done_flag, keyword_init: true)
    Result = Struct.new(:text, :model, :chunks, :joined_deltas, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-transcribe
      # focus: RubyLLM.transcribe
      chunks = []
      tape = RubyLLM.transcribe(RECORDING, **Multivitamin::Models.transcribe) do |chunk|
      # endregion: rubyllm-transcribe
        # region: delta
        # focus: delta?
        chunks << Chunk.new(
          type: chunk.type,
          delta: chunk.delta,
          delta_flag: chunk.delta?,
          done_flag: chunk.done?
        )
      end
        # endregion: delta

      # region: filter-map
      # focus: filter_map
      Result.new(
        text: tape.text,
        model: tape.model,
        chunks: chunks,
        joined_deltas: chunks.filter_map { |chunk| chunk.delta if chunk.delta_flag }.join
      )
      # endregion: filter-map
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "mystery_stream") do
    result = MysteryBayStream::SkiffStream.conduct
  end

  puts result.joined_deltas
  puts result.text
end
