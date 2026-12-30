# frozen_string_literal: true

# MCP client · 06 · Ediz Hook resource attachment
#
# Teaches:
# - MCP resources are files as far as RubyLLM is concerned.
# - resource(uri) reads through the server, never the URI itself.
# - ask(..., with: resource) attaches that card like any other file.

require "rbconfig"
require_relative "../../../support/runtime"

module EdizHookMcpResource
  SERVER = File.expand_path("../stdio_server.rb", __dir__)
  PROFILE = File.expand_path("desk.json", __dir__)

  class EdizHookBuoyDesk < RubyLLM::MCP
    command RbConfig.ruby, SERVER, PROFILE
  end

  class BuoyCard
    INSTRUCTIONS = <<~TEXT.strip
      You are the buoy clerk at Ediz Hook.
      Answer in one sentence from the attached battery card only.
      Include the 14.8 V figure.
      Name buoy EH-2.
      Do not invent a voltage.
    TEXT

    CARD_QUESTION = <<~TEXT.strip
      Wednesday 14 October 2026 on the Ediz Hook spit.
      Station: https://www.portofpa.com/
      The attached card is the battery sheet for bell buoy EH-2.
      What voltage is posted, and should the bank be replaced tonight?
    TEXT

    Result = Struct.new(
      :answer,
      :roles,
      :uri,
      :mime_type,
      :filename,
      :card_text,
      :attachment_type,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: resource
      # focus: resource
      desk = EdizHookBuoyDesk.new
      # Resource#to_attachment names the file from the URI path, not mimeType.
      # A watch:// path without an extension becomes application/octet-stream.
      card = desk.resource("watch://ediz-hook/buoy-battery.md")
      # endregion: resource
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: ask
      # focus: with:
      answer = chat.ask(CARD_QUESTION, with: card)
      # endregion: ask
      # region: attachments
      # focus: attachments
      attachment = chat.messages.find { |message| message.role == :user }.attachments.first
      # endregion: attachments

      Result.new(
        answer: answer.content,
        roles: chat.messages.map(&:role),
        # region: filename
        # focus: attachment&.filename
        uri: card.uri,
        mime_type: card.mime_type,
        filename: attachment&.filename,
        card_text: card.content,
        # endregion: filename
        attachment_type: attachment&.type
      )
    ensure
      desk&.close
    end

    def self.open_chat
      RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "buoy_card") do
    result = EdizHookMcpResource::BuoyCard.conduct
  end

  puts result.answer
end
