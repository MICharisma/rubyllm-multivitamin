# frozen_string_literal: true

# Prompt rendering · 03 · Kraków obwarzanek stall
#
# Teaches:
# - A prompt file does not need locals.
# - render_prompt("reviewer") resolves reviewer.txt.erb at the prompt root.
# - The rendered string is still a with_instructions argument.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module KrakowObwarzanekStall
  class ObwarzanekStall
    BOARD = "Board: Zofia bags stall KRK-2026-1016-O2 at 06:40. When does Zofia bag?"

    Result = Struct.new(:rendered, :brief, :roles, keyword_init: true)

    def self.conduct
      configure
      # region: in-root
      # focus: in_root
      Multivitamin::Prompts.in_root(__dir__) do
      # endregion: in-root
        # region: render-prompt
        # focus: render_prompt
        rendered = RubyLLM.render_prompt("obwarzanek")
        # endregion: render-prompt
        # region: with-instructions
        # focus: with_instructions
        chat = open_chat
        chat.with_instructions(rendered)
        chat.with_temperature(0.2)
        brief = chat.ask(BOARD)
        # endregion: with-instructions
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
  Multivitamin::Cassettes.play(__dir__, "obwarzanek") do
    result = KrakowObwarzanekStall::ObwarzanekStall.conduct
  end

  puts result.brief
end
