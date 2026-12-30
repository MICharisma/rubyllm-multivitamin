# frozen_string_literal: true

# Files · 11 · Ghent bobbin lace
#
# Teaches:
# - purpose: "batch" jsonl is downloadable on OpenAI. user_data is not.
# - DownloadedFile is a String. to_blob is the same bytes.
# - The mill copy survives the round-trip.

require_relative "../../../support/runtime"

module GhentBobbinLace
  class BobbinLace
    LOT = File.expand_path("lace-lot.jsonl", __dir__)

    Result = Struct.new(:file_id, :blob, :byte_size, :purpose, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-upload
      # focus: RubyLLM.upload
      file = RubyLLM.upload(LOT, provider: :openai, purpose: "batch")
      # endregion: rubyllm-upload
      # region: download
      # focus: RubyLLM.download
      downloaded = RubyLLM.download(file.id, provider: :openai)
      # endregion: download

      # region: to-blob
      # focus: to_blob
      Result.new(
        file_id: file.id,
        blob: downloaded.to_blob,
        byte_size: downloaded.bytesize,
        purpose: file.purpose
      )
      # endregion: to-blob
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "bobbin_lace") do
    result = GhentBobbinLace::BobbinLace.conduct
  end

  puts "#{result.file_id} #{result.purpose} bytes=#{result.byte_size}"
  puts result.blob.include?("GNT-2026-1016-L6")
end
