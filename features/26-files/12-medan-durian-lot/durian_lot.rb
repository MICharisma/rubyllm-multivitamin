# frozen_string_literal: true

# Files · 12 · Medan durian lot
#
# Teaches:
# - A CSV mill sheet uploads as user_data.
# - find reloads filename and byte_size. Download is slot 04.
# - Mistral-generated CSV needs a key this catalog does not have.

require_relative "../../../support/runtime"

module MedanDurianLot
  class DurianLot
    SHEET = File.expand_path("durian-lot.csv", __dir__)

    Result = Struct.new(:file_id, :filename, :purpose, :byte_size, :found_id, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-upload
      # focus: RubyLLM.upload
      file = RubyLLM.upload(SHEET, provider: :openai, purpose: "user_data")
      # endregion: rubyllm-upload
      # region: uploadedfile-find
      # focus: UploadedFile.find
      found = RubyLLM::UploadedFile.find(file.id, provider: :openai)
      # endregion: uploadedfile-find

      Result.new(
        # region: byte-size
        # focus: found.byte_size
        file_id: file.id,
        filename: found.filename,
        purpose: found.purpose,
        byte_size: found.byte_size,
        found_id: found.id
      )
        # endregion: byte-size
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "durian_lot") do
    result = MedanDurianLot::DurianLot.conduct
  end

  puts "#{result.file_id} #{result.filename} #{result.purpose} #{result.byte_size}"
end
