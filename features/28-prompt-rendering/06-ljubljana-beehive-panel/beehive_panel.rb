# frozen_string_literal: true

# Prompt rendering · 06 · Ljubljana beehive panel
#
# Teaches:
# - Prompt.roots is the search path. The scenario app/prompts is first.
# - An engine directory appended with << is searched next.
# - A host file at the same relative path overrides the engine.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module LjubljanaBeehivePanel
  class BeehivePanel
    ENGINE = File.expand_path("engine/app/prompts", __dir__)

    Result = Struct.new(:host_card, :engine_only, :without_engine_error, keyword_init: true)

    def self.conduct
      configure
      # region: promptnotfounderror
      # focus: PromptNotFoundError
      Multivitamin::Prompts.in_root(__dir__) do
        without_engine_error = nil
        begin
          RubyLLM.render_prompt("engine_only/card")
        rescue RubyLLM::PromptNotFoundError => raised
          without_engine_error = raised
        end
      # endregion: promptnotfounderror

        # region: prompt-roots
        # focus: Prompt.roots
        RubyLLM::Prompt.roots << ENGINE
        # endregion: prompt-roots
        # region: render-prompt
        # focus: render_prompt
        host_card = RubyLLM.render_prompt("panel/instructions")
        engine_only = RubyLLM.render_prompt("engine_only/card")
        # endregion: render-prompt
        # region: result-new
        # focus: Result.new
        Result.new(
          host_card: host_card,
          engine_only: engine_only,
          without_engine_error: without_engine_error
        )
        # endregion: result-new
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "beehive_panel") do
    result = LjubljanaBeehivePanel::BeehivePanel.conduct
  end

  puts result.host_card
  puts result.engine_only
end
