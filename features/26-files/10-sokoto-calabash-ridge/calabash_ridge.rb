# frozen_string_literal: true

# Files · 10 · Sokoto calabash ridge
#
# Teaches:
# - OpenAI requires purpose:. Omitting it is an HTTP 400, not a local
#   ArgumentError.
# - Vertex gs:// needs a project this catalog does not have.

require_relative "../../../support/runtime"

module SokotoCalabashRidge
  class CalabashRidge
    # region: file-expand-path
    # focus: File.expand_path
    NOTE = File.expand_path("ridge-note.txt", __dir__)
    # endregion: file-expand-path

    Result = Struct.new(:error, keyword_init: true)

    def self.conduct
      configure

      error = nil
      # region: rubyllm-upload
      # focus: RubyLLM.upload
      begin
        RubyLLM.upload(NOTE, provider: :openai)
      # endregion: rubyllm-upload
      # region: badrequesterror
      # focus: BadRequestError
      rescue RubyLLM::BadRequestError => raised
        error = raised
      end
      # endregion: badrequesterror

      # region: result-new
      # focus: Result.new
      Result.new(error: error)
      # endregion: result-new
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "calabash_ridge") do
    result = SokotoCalabashRidge::CalabashRidge.conduct
  end

  puts result.error.class
  puts result.error.message
end
