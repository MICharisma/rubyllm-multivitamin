# frozen_string_literal: true

# Files · 04 · Valparaíso funicular
#
# Teaches:
# - UploadedFile.find reloads metadata by provider file id.
# - OpenAI will not download purpose: "user_data". That is HTTP 400.
# - Persist provider alongside the id.

require_relative "../../../support/runtime"

module ValparaisoFunicular
  class FunicularCard
    CARD = File.expand_path("funicular-card.pdf", __dir__)

    Result = Struct.new(:file_id, :found_filename, :same_id, :purpose, :download_error, keyword_init: true)

    def self.conduct
      configure

      # region: uploadedfile-find
      # focus: UploadedFile.find
      file = RubyLLM.upload(CARD, provider: :openai, purpose: "user_data")
      found = RubyLLM::UploadedFile.find(file.id, provider: :openai)
      # endregion: uploadedfile-find
      # region: download
      # focus: RubyLLM.download
      download_error = nil
      begin
        RubyLLM.download(file.id, provider: :openai)
      rescue RubyLLM::Error => raised
        download_error = raised
      end
      # endregion: download

      Result.new(
        # region: purpose
        # focus: found.purpose
        file_id: file.id,
        found_filename: found.filename,
        same_id: found.id == file.id,
        purpose: found.purpose,
        download_error: download_error
      )
        # endregion: purpose
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "funicular_card") do
    result = ValparaisoFunicular::FunicularCard.conduct
  end

  puts "#{result.file_id} same=#{result.same_id}"
  puts result.download_error.class
  puts result.download_error.message
end
