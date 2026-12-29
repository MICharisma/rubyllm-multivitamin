# frozen_string_literal: true

# Prompt rendering · 12 · Chichicastenango huipil
#
# Teaches:
# - local_assigns reads an optional local without raising.
# - A missing weaver name still renders.
# - There is no cassette file.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module ChichicastenangoHuipil
  class Huipil
    Result = Struct.new(:with_weaver, :without_weaver, keyword_init: true)

    def self.conduct
      configure
      # region: in-root
      # focus: in_root
      Multivitamin::Prompts.in_root(__dir__) do
        lot = "CHC-2026-1016-H2"
      # endregion: in-root
        # region: render-prompt
        # focus: weaver:
        with_weaver = RubyLLM.render_prompt("huipil/tone", lot:, weaver: "Ixchel")
        # endregion: render-prompt
        # region: render-prompt-3
        # focus: render_prompt
        without_weaver = RubyLLM.render_prompt("huipil/tone", lot:)
        # endregion: render-prompt-3
        # region: result-new
        # focus: Result.new
        Result.new(with_weaver: with_weaver, without_weaver: without_weaver)
        # endregion: result-new
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "huipil") do
    result = ChichicastenangoHuipil::Huipil.conduct
  end

  puts result.with_weaver
  puts result.without_weaver
end
