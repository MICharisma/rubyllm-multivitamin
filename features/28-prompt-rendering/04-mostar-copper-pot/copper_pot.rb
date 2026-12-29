# frozen_string_literal: true

# Prompt rendering · 04 · Mostar copper pot
#
# Teaches:
# - Nested prompt names resolve under app/prompts.
# - The full filename with .txt.erb is accepted too.
# - Both paths render the same coppersmith card.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module MostarCopperPot
  class CopperPot
    BOARD = "Board: Emir hammers pot MST-2026-1016-C5 at 10:20. When does Emir hammer?"

    Result = Struct.new(:nested, :full_name, :brief, :roles, keyword_init: true)

    def self.conduct
      configure
      # region: hash
      # focus: locals
      Multivitamin::Prompts.in_root(__dir__) do
        locals = { smith: "Emir", lot: "MST-2026-1016-C5" }
      # endregion: hash
        # region: render-prompt
        # focus: render_prompt
        nested = RubyLLM.render_prompt("coppersmith/instructions", **locals)
        # endregion: render-prompt
        # region: render-prompt-3
        # focus: .txt.erb
        full_name = RubyLLM.render_prompt("coppersmith/instructions.txt.erb", **locals)
        # endregion: render-prompt-3
        # region: with-instructions
        # focus: with_instructions
        chat = open_chat
        chat.with_instructions(nested)
        chat.with_temperature(0.2)
        brief = chat.ask(BOARD)
        Result.new(nested: nested, full_name: full_name, brief: brief.content, roles: chat.messages.map(&:role))
        # endregion: with-instructions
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
  Multivitamin::Cassettes.play(__dir__, "copper_pot") do
    result = MostarCopperPot::CopperPot.conduct
  end

  puts result.brief
end
