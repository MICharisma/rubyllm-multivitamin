# frozen_string_literal: true

# Text to speech · 04 · Chimacum streamed chunks
#
# Teaches:
# - A block on RubyLLM.speak yields RubyLLM::SpeechChunk objects.
# - Each chunk has data, format, mime_type, and to_blob.
# - Joined chunk bytes equal the Speech the call returns.

require_relative "../../../support/runtime"

module ChimacumStreamedChunks
  # The creek watch at Chimacum wants the ebb hail on the loudspeaker as
  # the bytes arrive, then files the complete recording.
  class ChimacumChunks
    HAIL = "Chimacum creek. Ebb under the bridge."

    Result = Struct.new(:speech, :chunks, :joined, keyword_init: true)

    def self.conduct
      configure
      # region: method-to-proc
      # focus: &chunks.method
      chunks = []
      speech = RubyLLM.speak(HAIL, **Multivitamin::Models.speech, &chunks.method(:<<))
      # endregion: method-to-proc

      # region: speech
      # focus: speech: speech
      Result.new(
        speech: speech,
        chunks: chunks,
      # endregion: speech
        # region: join
        # focus: chunks.map(&:to_blob).join
        joined: chunks.map(&:to_blob).join
      )
        # endregion: join
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "chimacum_chunks") do
    result = ChimacumStreamedChunks::ChimacumChunks.conduct
  end

  puts result.chunks.length
  puts result.joined.bytesize
end
