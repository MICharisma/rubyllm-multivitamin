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
      Multivitamin::Prompts.in_root(__dir__) do
        lot = "CHC-2026-1016-H2"
        with_weaver = RubyLLM.render_prompt("huipil/tone", lot:, weaver: "Ixchel")
        without_weaver = RubyLLM.render_prompt("huipil/tone", lot:)
        Result.new(with_weaver: with_weaver, without_weaver: without_weaver)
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
