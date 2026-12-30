# frozen_string_literal: true

# Text to speech · 11 · McCurdy Point save vs to_blob
#
# Teaches:
# - Speech#to_blob returns the same bytes save writes.
# - save returns the path.
# - Both read the inline audio. Neither GETs a URL.

require "tmpdir"
require_relative "../../../support/runtime"

module McCurdyPointSaveBlob
  # The spit clerk at McCurdy Point writes the kelp-ledge hail to a file
  # and also hands the raw bytes to the VHF desk, and those two must match.
  class McCurdyBlob
    HAIL = "McCurdy Point. Save the clip."

    Result = Struct.new(:blob, :file_bytes, :returned_path, :magic, keyword_init: true)

    def self.conduct
      configure
      speech = RubyLLM.speak(HAIL, **Multivitamin::Models.speech)
      blob = speech.to_blob
      path = File.join(Dir.mktmpdir("mccurdy-point-"), "kelp_ledge.mp3")
      returned = speech.save(path)

      Result.new(
        blob: blob,
        file_bytes: File.binread(path),
        returned_path: returned,
        magic: blob.getbyte(0)
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "mccurdy_blob") do
    result = McCurdyPointSaveBlob::McCurdyBlob.conduct
  end

  puts result.blob.bytesize
  puts result.blob == result.file_bytes
end
