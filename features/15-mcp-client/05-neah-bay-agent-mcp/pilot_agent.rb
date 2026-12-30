# frozen_string_literal: true

# MCP client · 05 · Neah Bay agent mcp macro
#
# Teaches:
# - An Agent declares servers with mcp, the way it declares tools.
# - A block runs when the chat is built.
# - Agent.chat.ask uses those servers without a separate with_mcp.

require "rbconfig"
require_relative "../../../support/runtime"

module NeahBayAgentMcp
  SERVER = File.expand_path("../stdio_server.rb", __dir__)
  PROFILE = File.expand_path("desk.json", __dir__)

  # region: command
  # focus: command
  class NeahBayPilotDesk < RubyLLM::MCP
    command RbConfig.ruby, SERVER, PROFILE
  end
  # endregion: command

  class PilotBoardingClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    temperature 0.2
    instructions <<~TEXT.strip
      You are the pilot clerk at Neah Bay.
      Call pilot_ladder once.
      Answer in one sentence. Include the boarding time the desk returns.
      Name the cutter Makah.
    TEXT
    # region: mcp
    # focus: mcp
    mcp { NeahBayPilotDesk.new }
    tool_options choice: "pilot_ladder"
  end
    # endregion: mcp

  class PilotAgent
    LADDER_QUESTION = <<~TEXT.strip
      Wednesday 14 October 2026 off Waadah Island.
      Station: https://www.makah.com/
      When does the cutter Makah board the inbound ship on the Neah Bay ladder?
    TEXT

    Result = Struct.new(:answer, :roles, :tool_content, :server_names, keyword_init: true)

    def self.conduct
      configure
      # region: chat
      # focus: PilotBoardingClerk.chat
      chat = PilotBoardingClerk.chat
      desk = chat.mcp.neah_bay_pilot_desk
      # endregion: chat
      # region: ask
      # focus: ask
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      answer = chat.ask(LADDER_QUESTION)
      tool_message = chat.messages.find { |message| message.role == :tool }
      # endregion: ask

      Result.new(
        answer: answer.content,
        roles: chat.messages.map(&:role),
        tool_content: tool_message&.content,
        server_names: chat.mcp.to_a.map(&:name)
      )
    # region: ensure
    # focus: ensure
    ensure
      desk&.close
    end
    # endregion: ensure

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "pilot_agent") do
    result = NeahBayAgentMcp::PilotAgent.conduct
  end

  puts result.answer
end
