# frozen_string_literal: true

# Multimodal attachments · 09 · Montevideo wool refusal
#
# Teaches:
# - A spreadsheet on Chat Completions raises UnsupportedAttachmentError
#   before any HTTP call.
# - The same protocol can format audio. gpt-4.1-mini still rejects that
#   part with HTTP 400.
# - convert_unsupported_attachments runs for the spreadsheet and does not
#   run for the API rejection. Returning nil keeps the original error.

require_relative "../../../support/runtime"

module MontevideoWoolRefusal
  # The wool office has a workbook and a spoken lot call. Neither one
  # is a photograph, and the chat in use is gpt-4.1-mini on Chat Completions.
  class WoolRefusal
    BOOK = File.expand_path("wool-book.xlsx", __dir__)
    LOT = File.expand_path("wool-lot.mp3", __dir__)

    BOOK_QUESTION = "Read the bale kilos and the clock time from the workbook."
    LOT_QUESTION = "What kilos does the lot call?"

    Result = Struct.new(
      :workbook_error,
      :audio_error,
      :audio_status,
      :workbook_converter_calls,
      :audio_converter_calls,
      :workbook_mime,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: try-attachment
      # focus: try_attachment
      workbook = RubyLLM::Attachment.new(BOOK)
      workbook_error, workbook_calls = try_attachment(BOOK_QUESTION, BOOK, expected: RubyLLM::UnsupportedAttachmentError)
      audio_error, audio_calls = try_attachment(LOT_QUESTION, LOT, expected: RubyLLM::Error)
      # endregion: try-attachment

      # region: safe-navigation
      # focus: &.status
      Result.new(
        workbook_error: workbook_error,
        audio_error: audio_error,
        audio_status: audio_error&.response&.status,
        workbook_converter_calls: workbook_calls,
        audio_converter_calls: audio_calls,
        workbook_mime: workbook.mime_type
      )
      # endregion: safe-navigation
    end

    # region: convert-unsupported-attachments
    # focus: convert_unsupported_attachments
    def self.try_attachment(question, file, expected:)
      calls = 0
      chat = open_chat
      chat.convert_unsupported_attachments do |_attachment|
        calls += 1
        nil
      end
    # endregion: convert-unsupported-attachments
      # region: rescue
      # focus: rescue
      chat.ask(question, with: file)
      [nil, calls]
    rescue expected => error
      [error, calls]
    end
      # endregion: rescue

    def self.open_chat
      chat = RubyLLM.chat(
        model: Multivitamin::Models::OPENAI_CHAT,
        provider: :openai,
        protocol: :chat_completions
      )
      chat.with_temperature(0)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "wool_refusal") do
    result = MontevideoWoolRefusal::WoolRefusal.conduct
  end

  puts result.workbook_error
  puts result.audio_error
end
