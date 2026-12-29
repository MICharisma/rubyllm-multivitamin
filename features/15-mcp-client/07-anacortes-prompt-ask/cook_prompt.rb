# frozen_string_literal: true

# MCP client · 07 · Anacortes prompt through ask
#
# Teaches:
# - A server prompt is messages the server writes, filled in with arguments.
# - ask adds every turn of that prompt before the model answers.
# - prompts are chosen by people, like a slash command on the cook desk.

require "rbconfig"
require_relative "../../../support/runtime"

module AnacortesMcpPrompt
  SERVER = File.expand_path("../stdio_server.rb", __dir__)
  PROFILE = File.expand_path("desk.json", __dir__)

  class AnacortesRetortDesk < RubyLLM::MCP
    command RbConfig.ruby, SERVER, PROFILE
  end

  class CookPrompt
    INSTRUCTIONS = <<~TEXT.strip
      You are the retort clerk at the Anacortes cannery.
      Stay with the cook card in the prompt.
      Name the tender Retort.
      Mention 242 F and 74 minutes.
    TEXT

    Result = Struct.new(:answer, :roles, :prompt_name, :prompt_turns, keyword_init: true)

    def self.conduct
      configure
      # region: prompt
      # focus: prompt
      desk = AnacortesRetortDesk.new
      brief = desk.prompt(:retort_cook_brief, basket: "3")
      # endregion: prompt
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: ask
      # focus: ask
      answer = chat.ask(brief)
      # endregion: ask

      # region: messages
      # focus: messages
      Result.new(
        answer: answer.content,
        roles: chat.messages.map(&:role),
        prompt_name: brief.name,
        prompt_turns: brief.messages.map(&:role)
      )
      # endregion: messages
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
  Multivitamin::Cassettes.play(__dir__, "cook_prompt") do
    result = AnacortesMcpPrompt::CookPrompt.conduct
  end

  puts result.answer
end
