# frozen_string_literal: true

# Files · 09 · Perth sandalwood chip
#
# Teaches:
# - An IO needs filename: so the provider stores a useful name.
# - purpose: is still required on OpenAI.
# - The stored filename is sandalwood-chip.pdf, not a generated id.

require "stringio"
require_relative "../../../support/runtime"

module PerthSandalwoodChip
  class SandalwoodChip
    CARD = File.expand_path("sandalwood-chip.pdf", __dir__)

    Result = Struct.new(:file_id, :filename, :purpose, keyword_init: true)

    def self.conduct
      configure

      # region: stringio-new
      # focus: StringIO.new
      io = StringIO.new(File.binread(CARD))
      # endregion: stringio-new
      # region: filename
      # focus: filename
      file = RubyLLM.upload(
        io,
        provider: :openai,
        purpose: "user_data",
        filename: "sandalwood-chip.pdf"
      )
      # endregion: filename

      # region: filename-3
      # focus: file.filename
      Result.new(
        file_id: file.id,
        filename: file.filename,
        purpose: file.purpose
      )
      # endregion: filename-3
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sandalwood_chip") do
    result = PerthSandalwoodChip::SandalwoodChip.conduct
  end

  puts "#{result.file_id} #{result.filename}"
end
