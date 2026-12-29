# frozen_string_literal: true

# Prompt rendering · 05 · Taroudant tadelakt plaster
#
# Teaches:
# - render "tone" looks next to the current prompt for _tone.txt.erb.
# - Partials receive only the locals you pass.
# - There is no cassette file.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module TaroudantTadelaktPlaster
  class TadelaktPlaster
    Result = Struct.new(:card, :tone_only, keyword_init: true)

    def self.conduct
      configure
      Multivitamin::Prompts.in_root(__dir__) do
        # region: render-prompt
        # focus: render_prompt
        card = RubyLLM.render_prompt(
          "tadelakt/instructions",
          plasterer: "Fatima",
          lot: "TAR-2026-1016-T3"
        )
        # endregion: render-prompt
        # region: render-prompt-2
        # focus: _tone
        tone_only = RubyLLM.render_prompt("tadelakt/_tone", plasterer: "Fatima")
        # endregion: render-prompt-2
        # region: result-new
        # focus: Result.new
        Result.new(card: card, tone_only: tone_only)
        # endregion: result-new
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "tadelakt") do
    result = TaroudantTadelaktPlaster::TadelaktPlaster.conduct
  end

  puts result.card
end
