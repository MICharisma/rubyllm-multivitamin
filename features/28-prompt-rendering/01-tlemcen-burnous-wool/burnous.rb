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
      # region: in-root
      # focus: in_root
      Multivitamin::Prompts.in_root(__dir__) do
      # endregion: in-root
        # region: render-prompt
        # focus: render_prompt
        rendered = RubyLLM.render_prompt(
          "burnous/instructions",
          weaver: "Yasmina",
          lot: "TLM-2026-1016-B4"
        )
        # endregion: render-prompt
        # region: with-instructions
        # focus: with_instructions
        chat = open_chat
        chat.with_instructions(rendered)
        chat.with_temperature(0.2)
        brief = chat.ask(BOARD)
        # endregion: with-instructions
        # region: result-new
        # focus: Result.new
        Result.new(rendered: rendered, brief: brief.content, roles: chat.messages.map(&:role))
        # endregion: result-new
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
