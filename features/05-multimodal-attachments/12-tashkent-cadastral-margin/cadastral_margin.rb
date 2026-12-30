# frozen_string_literal: true

# Multimodal attachments · 12 · Tashkent cadastral margin
#
# Teaches:
# - A scan with no extension is still an image when the bytes are a PNG.
# - RubyLLM sniffs the MIME type from the bytes. The caller does not pass one.
# - The request sends image/png, and the reply names the correction in the margin.

require_relative "../../../support/runtime"

module TashkentCadastralMargin
  # The plotter saved the margin scan without an extension. The clerk
  # still hands that path to ask.
  class CadastralMargin
    # region: file-expand-path
    # focus: File.expand_path
    SCAN = File.expand_path("cadastral-margin", __dir__)
    # endregion: file-expand-path

    INSTRUCTIONS = <<~TEXT.strip
      You are the cadastre clerk in Tashkent.
      Answer in one sentence from the scan only.
      Name the plot number, the marker, and the area in the margin correction.
      Do not invent a figure.
    TEXT

    CORRECTION_QUESTION = <<~TEXT.strip
      The plotter dropped the filename extension on this margin scan.
      What plot is it, which marker moved, and how far?
    TEXT

    Result = Struct.new(:notice, :mime_type, :extension, :attachment_type, :finish, :cost, keyword_init: true)

    def self.conduct
      configure
      # region: attachment-new
      # focus: Attachment.new
      scan = RubyLLM::Attachment.new(SCAN)
      # endregion: attachment-new
      # region: ask
      # focus: ask
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      notice = chat.ask(CORRECTION_QUESTION, with: scan)
      # endregion: ask

      # region: mime-type
      # focus: scan.mime_type
      Result.new(
        notice: notice.content,
        mime_type: scan.mime_type,
        extension: scan.extension,
        attachment_type: scan.type,
        finish: notice.finish_reason,
      # endregion: mime-type
        cost: notice.cost.total
      )
    end

    def self.open_chat
      chat = RubyLLM.chat(model: Multivitamin::Models::OPENAI_CHAT, provider: :openai)
      chat.with_temperature(0)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "cadastral_margin") do
    result = TashkentCadastralMargin::CadastralMargin.conduct
  end

  puts result.notice
end
