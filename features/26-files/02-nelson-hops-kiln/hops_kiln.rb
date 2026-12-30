# frozen_string_literal: true

# Files · 02 · Nelson hops kiln
#
# Teaches:
# - purpose: "batch" is required for a jsonl mill sheet on OpenAI.
# - The upload does not start a batch. It only stores the file.
# - filename and mime_type come back on the UploadedFile.

require_relative "../../../support/runtime"

module NelsonHopsKiln
  class HopsKiln
    # region: file-expand-path
    # focus: File.expand_path
    SHEET = File.expand_path("hops-batch.jsonl", __dir__)
    # endregion: file-expand-path

    Result = Struct.new(:file_id, :filename, :purpose, :byte_size, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-upload
      # focus: "batch"
      file = RubyLLM.upload(SHEET, provider: :openai, purpose: "batch")
      # endregion: rubyllm-upload

      Result.new(
        # region: byte-size
        # focus: file.byte_size
        file_id: file.id,
        filename: file.filename,
        purpose: file.purpose,
        byte_size: file.byte_size
      )
        # endregion: byte-size
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "hops_kiln") do
    result = NelsonHopsKiln::HopsKiln.conduct
  end

  puts "#{result.file_id} #{result.purpose} #{result.filename} #{result.byte_size}"
end
