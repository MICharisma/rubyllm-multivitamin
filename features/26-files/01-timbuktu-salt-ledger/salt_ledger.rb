# frozen_string_literal: true

# Files · 01 · Timbuktu salt ledger
#
# Teaches:
# - RubyLLM.upload stores a PDF with purpose: "user_data".
# - chat.ask(..., with: file) reuses the provider file id.
# - The cassette is a Files POST then a Responses POST.

require_relative "../../../support/runtime"

module TimbuktuSaltLedger
  class SaltLedger
    LEDGER = File.expand_path("salt-ledger.pdf", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the salt clerk in Timbuktu.
      Answer in one short sentence from the ledger only.
      Name Aisha and TMB-2026-1016-S3.
    TEXT

    QUESTION = "Which lot is on the ledger, and when does Aisha weigh? One sentence."

    Result = Struct.new(:file_id, :filename, :purpose, :brief, :roles, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-upload
      # focus: RubyLLM.upload
      file = RubyLLM.upload(LEDGER, provider: :openai, purpose: "user_data")
      # endregion: rubyllm-upload
      # region: ask
      # focus: with:
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      brief = chat.ask(QUESTION, with: file)
      # endregion: ask

      Result.new(
        # region: purpose
        # focus: file.purpose
        file_id: file.id,
        filename: file.filename,
        purpose: file.purpose,
        brief: brief.content,
        roles: chat.messages.map(&:role)
      )
        # endregion: purpose
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "salt_ledger") do
    result = TimbuktuSaltLedger::SaltLedger.conduct
  end

  puts "#{result.file_id} #{result.purpose}"
  puts result.brief
end
