# frozen_string_literal: true

# Files · 13 · Salta empanada press
#
# Teaches:
# - Capstone: upload, find, ask, then download of user_data 400s.
# - The press card names Ines and SLA-2026-1016-E2.
# - Four HTTP calls: Files POST, GET metadata, Responses, GET content 400.

require_relative "../../../support/runtime"

module SaltaEmpanadaPress
  class EmpanadaPress
    CARD = File.expand_path("empanada-press.pdf", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the press clerk in Salta.
      Answer in one short sentence from the card only.
      Name Ines and SLA-2026-1016-E2.
    TEXT

    QUESTION = "Which lot is on the press card, and when does Ines fold? One sentence."

    Result = Struct.new(:file_id, :found_id, :brief, :download_error, keyword_init: true)

    def self.conduct
      configure

      # region: uploadedfile-find
      # focus: UploadedFile.find
      file = RubyLLM.upload(CARD, provider: :openai, purpose: "user_data")
      found = RubyLLM::UploadedFile.find(file.id, provider: :openai)
      # endregion: uploadedfile-find
      # region: ask
      # focus: ask
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      brief = chat.ask(QUESTION, with: file)
      # endregion: ask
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
        # region: download-error
        # focus: download_error: download_error
        file_id: file.id,
        found_id: found.id,
        brief: brief.content,
        download_error: download_error
      )
        # endregion: download-error
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "empanada_press") do
    result = SaltaEmpanadaPress::EmpanadaPress.conduct
  end

  puts result.file_id
  puts result.brief
  puts result.download_error.class
end
