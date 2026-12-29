# frozen_string_literal: true

# Files · 06 · Mérida hammock loom
#
# Teaches:
# - auto_upload_large_files = false keeps attachments inline even if they
#   were large enough to upload.
# - A small hammock card is still file_data. There is no Files POST.

require_relative "../../../support/runtime"

module MeridaHammockLoom
  class HammockLoom
    CARD = File.expand_path("hammock-card.pdf", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the loom clerk in Mérida.
      Answer in one short sentence from the card only.
      Name Itzel and MER-2026-1016-H7.
    TEXT

    QUESTION = "Which hammock is on the card, and when does Itzel start? One sentence."

    Result = Struct.new(:brief, :auto_upload, keyword_init: true)

    def self.conduct
      # region: rubyllm-context
      # focus: RubyLLM.context
      loom = RubyLLM.context do |config|
        Multivitamin::Runtime.apply(config, provider: :openai)
        config.auto_upload_large_files = false
      end
      # endregion: rubyllm-context

      # region: ask
      # focus: ask
      chat = loom.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      brief = chat.ask(QUESTION, with: CARD)
      # endregion: ask

      # region: auto-upload-large-files
      # focus: auto_upload_large_files
      Result.new(
        brief: brief.content,
        auto_upload: loom.config.auto_upload_large_files
      )
      # endregion: auto-upload-large-files
    end
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "hammock_loom") do
    result = MeridaHammockLoom::HammockLoom.conduct
  end

  puts "auto=#{result.auto_upload}"
  puts result.brief
end
