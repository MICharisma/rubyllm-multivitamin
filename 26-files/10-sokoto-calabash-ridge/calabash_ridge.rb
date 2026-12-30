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
    NOTE = File.expand_path("ridge-note.txt", __dir__)

    Result = Struct.new(:error, keyword_init: true)

    def self.conduct
      configure

      error = nil
      begin
        RubyLLM.upload(NOTE, provider: :openai)
      rescue RubyLLM::BadRequestError => raised
        error = raised
      end

      Result.new(error: error)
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
