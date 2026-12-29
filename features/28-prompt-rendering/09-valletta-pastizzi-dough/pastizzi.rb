# frozen_string_literal: true

# Prompt rendering · 09 · Valletta pastizzi dough
#
# Teaches:
# - Do not interpolate an untrusted stall name into a prompt path.
# - Map a known card onto a constant prompt name.
# - An unknown card is ArgumentError before render_prompt runs.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module VallettaPastizziDough
  class PastizziDesk
    # region: hash
    # focus: CARDS
    CARDS = {
      "pastizzi" => "pastizzi/instructions"
    }.freeze
    # endregion: hash

    BOARD = "Board: Lucia folds lot VLT-2026-1016-P6 at 07:10. When does Lucia fold?"

    Result = Struct.new(:rendered, :brief, :unknown, keyword_init: true)

    def self.conduct
      configure
      Multivitamin::Prompts.in_root(__dir__) do
        # region: argumenterror
        # focus: ArgumentError
        rendered = render_stall("pastizzi")
        unknown = nil
        begin
          render_stall("../etc/passwd")
        rescue ArgumentError => raised
          unknown = raised
        end
        # endregion: argumenterror
        # region: ask
        # focus: ask
        chat = open_chat
        chat.with_instructions(rendered)
        chat.with_temperature(0.2)
        brief = chat.ask(BOARD)
        Result.new(rendered: rendered, brief: brief.content, unknown: unknown)
        # endregion: ask
      end
    end

    # region: fetch
    # focus: fetch
    def self.render_stall(choice)
      name = CARDS.fetch(choice) { raise ArgumentError, "unknown stall card #{choice}" }
      RubyLLM.render_prompt(name, baker: "Lucia", lot: "VLT-2026-1016-P6")
    end
    # endregion: fetch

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
  Multivitamin::Cassettes.play(__dir__, "pastizzi") do
    result = VallettaPastizziDough::PastizziDesk.conduct
  end

  puts result.brief
  puts result.unknown.message
end
