# frozen_string_literal: true

# MCP client · 10 · Port Townsend input-request pause
#
# Teaches:
# - A server can stop a tool call to ask the watch a form question.
# - A request no callback answers pauses the chat, the way approvals do.
# - answer then complete sends the slip and finishes the call.

require "rbconfig"
require_relative "../../../support/runtime"

module PortTownsendMcpInput
  SERVER = File.expand_path("../stdio_server.rb", __dir__)
  PROFILE = File.expand_path("desk.json", __dir__)

  class PortTownsendSlipDesk < RubyLLM::MCP
    command RbConfig.ruby, SERVER, PROFILE
  end

  class SlipPause
    INSTRUCTIONS = <<~TEXT.strip
      You are the slip clerk at Port Townsend.
      Call choose_ferry_slip once.
      After the desk answers, speak one sentence that names the Chetzemoka and the slip.
    TEXT

    SLIP_QUESTION = <<~TEXT.strip
      Wednesday 14 October 2026 at the Port Townsend ferry terminal.
      Terminal: https://wsdot.wa.gov/travel/washington-state-ferries
      Which slip does the Chetzemoka take while the wind is up off Point Hudson?
    TEXT

    Result = Struct.new(
      :answer,
      :roles,
      :tool_content,
      :awaited,
      :message,
      :choices,
      keyword_init: true
    )

    def self.conduct
      configure
      desk = PortTownsendSlipDesk.new
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: with-mcp
      # focus: with_mcp
      chat.with_mcp(desk)
      chat.with_tool_options(choice: "choose_ferry_slip")
      chat.ask(SLIP_QUESTION)
      # endregion: with-mcp
      # region: pending-inputs
      # focus: pending_inputs
      awaited = chat.awaiting_input?
      request, = chat.pending_inputs
      # endregion: pending-inputs
      # region: answer
      # focus: chat.answer
      chat.answer(request, slip: "A")
      # endregion: answer
      # region: complete
      # focus: complete
      answer = chat.complete
      tool_message = chat.messages.find { |message| message.role == :tool }
      # endregion: complete

      Result.new(
        answer: answer.content,
        roles: chat.messages.map(&:role),
        tool_content: tool_message&.content,
        awaited: awaited,
        message: request.message,
        choices: request.fields.first.choices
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
  Multivitamin::Cassettes.play(__dir__, "slip_pause") do
    result = PortTownsendMcpInput::SlipPause.conduct
  end

  puts result.answer
end
