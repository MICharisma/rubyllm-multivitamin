# frozen_string_literal: true

# Multimodal attachments · 10 · Kingston sprint wind
#
# Teaches:
# - convert_unsupported_attachments turns a spreadsheet into a text
#   attachment before the request.
# - The user message keeps the original workbook.
# - The wire carries the replacement text, wrapped as a file element,
#   and does not carry the xlsx bytes.

require "stringio"
require "zlib"
require_relative "../../../support/runtime"

module KingstonSprintWind
  # Chat Completions cannot send the wind book. The starter reads the
  # sheet and hands the model a text attachment instead.
  class WindBook
    # region: sheet-rows
    # focus: Sheet.rows
    def self.plain_text(attachment)
      rows = Sheet.rows(attachment.content)
      _header, *body = rows
      lines = body.map do |lane, gust, direction, clock|
        "#{lane}, gust #{gust} knots, direction #{direction} degrees, clock #{clock}."
      end
      (["Kingston National Stadium sprint wind book."] + lines).join("\n")
    end
    # endregion: sheet-rows
  end

  # Reads the one sheet this catalog writes. ZIP uses raw deflate.
  class Sheet
    def self.rows(bytes)
      files = entries(bytes)
      strings = files.fetch("xl/sharedStrings.xml").scan(%r{<t[^>]*>(.*?)</t>}m).flatten
      strings = strings.map { |text| text.gsub("&amp;", "&").gsub("&lt;", "<").gsub("&gt;", ">") }
      files.fetch("xl/worksheets/sheet1.xml").split("<row").drop(1).map do |row|
        row.scan(%r{<v>(\d+)</v>}).flatten.map { |id| strings.fetch(id.to_i) }
      end
    end

    def self.entries(bytes)
      io = StringIO.new(bytes)
      files = {}
      until io.eof?
        signature = io.read(4)
        break if signature.nil? || signature != "PK\x03\x04"

        _version, _flag, method, _time, _date, _crc, compressed, _plain, name_len, extra_len =
          io.read(26).unpack("vvvvvVVVvv")
        name = io.read(name_len)
        io.read(extra_len)
        data = io.read(compressed)
        files[name] = method.zero? ? data : Zlib::Inflate.new(-Zlib::MAX_WBITS).inflate(data)
      end
      files
    end
  end

  class SprintWind
    BOOK = File.expand_path("sprint-wind.xlsx", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the starter at Kingston National Stadium.
      Answer in one sentence from the wind book text.
      Include the lane, the gust in knots, the direction, and the clock time.
      Do not invent a figure.
    TEXT

    WIND_QUESTION = "What gust did the east lane record, from which direction, and at what clock time?"

    Result = Struct.new(
      :reading,
      :replacement,
      :kept_name,
      :kept_type,
      :finish,
      :cost,
      keyword_init: true
    )

    def self.conduct
      configure
      replacement = nil
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      # region: convert-unsupported-attachments
      # focus: convert_unsupported_attachments
      chat.convert_unsupported_attachments do |attachment|
        next unless attachment.document?
      # endregion: convert-unsupported-attachments

        # region: stringio-new
        # focus: StringIO.new
        text = WindBook.plain_text(attachment)
        replacement = RubyLLM::Attachment.new(StringIO.new(text), filename: "sprint-wind.txt")
      end
        # endregion: stringio-new
      # region: ask
      # focus: ask
      reading = chat.ask(WIND_QUESTION, with: BOOK)
      kept = chat.messages.find { |message| message.role == :user }.attachments.first
      # endregion: ask

      # region: filename
      # focus: filename
      Result.new(
        reading: reading.content,
        replacement: replacement&.content,
        kept_name: kept.filename,
        kept_type: kept.type,
      # endregion: filename
        finish: reading.finish_reason,
        cost: reading.cost.total
      )
    end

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
  Multivitamin::Cassettes.play(__dir__, "sprint_wind") do
    result = KingstonSprintWind::SprintWind.conduct
  end

  puts result.reading
end
