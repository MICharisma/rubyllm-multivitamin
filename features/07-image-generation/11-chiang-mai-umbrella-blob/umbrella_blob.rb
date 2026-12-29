# frozen_string_literal: true

# Image generation · 11 · Chiang Mai umbrella blob
#
# Teaches:
# - Image#to_blob returns the same bytes save writes.
# - Both decode inline Base64. Neither GETs a URL on this model.

require "tmpdir"
require_relative "../../../support/runtime"

module ChiangMaiUmbrellaBlob
  # The workshop clerk at Bo Sang writes the lotus-umbrella plate to a
  # file and also hands the raw bytes to the woodblock printer, and those
  # two must match.
  class UmbrellaBlob
    PROMPT = <<~TEXT.strip
      Bo Sang paper-umbrella workshop, Chiang Mai, in a southwest monsoon.
      Drying-line tag reads SW 25. Lotus umbrella UM-14 is on the rack.
      Lacquer spray on the bamboo rib. Documentary, no tourists on the bench.
    TEXT

    Result = Struct.new(:blob, :file_bytes, :magic, keyword_init: true)

    def self.conduct
      configure
      # region: to-blob
      # focus: to_blob
      image = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint)
      blob = image.to_blob
      # endregion: to-blob
      # region: dir-mktmpdir
      # focus: Dir.mktmpdir
      Dir.mktmpdir("chiang-mai-umbrella-") do |dir|
        path = File.join(dir, "lotus.png")
        image.save(path)
      # endregion: dir-mktmpdir

        # region: file-binread
        # focus: File.binread
        Result.new(
          blob: blob,
          file_bytes: File.binread(path),
          magic: blob.byteslice(0, 8)
        )
        # endregion: file-binread
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "umbrella_blob") do
    result = ChiangMaiUmbrellaBlob::UmbrellaBlob.conduct
  end

  puts result.blob.bytesize
  puts result.blob == result.file_bytes
end
