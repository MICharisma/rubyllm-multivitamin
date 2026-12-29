# frozen_string_literal: true

# Prompt rendering · 10 · Gyumri khachkar carving
#
# Teaches:
# - ask can take a rendered question template, not only a literal string.
# - Instructions and the question can come from different prompt files.
# - Locals in the question template are ERB, not a second provider call.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module GyumriKhachkarCarving
  class KhachkarCarving
    Result = Struct.new(:question, :brief, :roles, keyword_init: true)

    def self.conduct
      configure
      # region: render-prompt
      # focus: render_prompt
      Multivitamin::Prompts.in_root(__dir__) do
        instructions = RubyLLM.render_prompt("khachkar/instructions")
      # endregion: render-prompt
        # region: render-prompt-2
        # focus: render_prompt
        question = RubyLLM.render_prompt(
          "khachkar/question",
          carver: "Aram",
          lot: "GYU-2026-1016-K8"
        )
        # endregion: render-prompt-2
        # region: ask
        # focus: ask
        chat = open_chat
        chat.with_instructions(instructions)
        chat.with_temperature(0.2)
        brief = chat.ask(question)
        # endregion: ask
        # region: result-new
        # focus: Result.new
        Result.new(question: question, brief: brief.content, roles: chat.messages.map(&:role))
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
  Multivitamin::Cassettes.play(__dir__, "khachkar") do
    result = GyumriKhachkarCarving::KhachkarCarving.conduct
  end

  puts result.brief
end
