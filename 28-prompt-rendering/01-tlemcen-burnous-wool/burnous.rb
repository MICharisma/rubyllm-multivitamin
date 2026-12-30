# frozen_string_literal: true

# Prompt rendering · 01 · Tlemcen burnous wool
#
# Teaches:
# - RubyLLM.render_prompt fills ERB locals and returns a string.
# - That string is a normal with_instructions argument.
# - Rendering is local; the cassette is the ask that uses it.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module TlemcenBurnousWool
  class BurnousDesk
    BOARD = "Board: Yasmina cards lot TLM-2026-1016-B4 at 09:15. When does Yasmina card?"

    Result = Struct.new(:rendered, :brief, :roles, keyword_init: true)

    def self.conduct
      configure
      Multivitamin::Prompts.in_root(__dir__) do
        rendered = RubyLLM.render_prompt(
          "burnous/instructions",
          weaver: "Yasmina",
          lot: "TLM-2026-1016-B4"
        )
        chat = open_chat
        chat.with_instructions(rendered)
        chat.with_temperature(0.2)
        brief = chat.ask(BOARD)
        Result.new(rendered: rendered, brief: brief.content, roles: chat.messages.map(&:role))
      end
    end

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)

  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "burnous") do
    result = TlemcenBurnousWool::BurnousDesk.conduct
  end

  puts result.brief
end
