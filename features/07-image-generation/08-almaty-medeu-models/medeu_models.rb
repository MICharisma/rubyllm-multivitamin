# frozen_string_literal: true

# Image generation · 08 · Almaty Medeu models
#
# Teaches:
# - model: selects gpt-image-1-mini or gpt-image-2.
# - Both ids are in the bundled registry, so assume_model_exists is off.
# - The cassette request names the id that was painted.

require_relative "../../../support/runtime"

module AlmatyMedeuModels
  # The rink clerk at Medeu wants the same oval painted on the cheap
  # mini model and on gpt-image-2, then files which id each plate used.
  class MedeuModels
    PROMPT = <<~TEXT.strip
      Speed-skating oval at Medeu, Almaty, 1,691 m.
      Ice last resurfaced 12 March 2026, dam wall wet from melt.
      Looking from the stands toward the dam. Documentary, no skaters invented.
    TEXT

    Result = Struct.new(:mini, :full, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-paint
      # focus: RubyLLM.paint
      mini = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint)
      # endregion: rubyllm-paint
      # region: image-paint
      # focus: model:
      full = RubyLLM.paint(
        PROMPT,
        **Multivitamin::Models.image_paint(model: "gpt-image-2")
      )
      # endregion: image-paint
      # region: result-new
      # focus: Result.new
      Result.new(mini: mini, full: full)
      # endregion: result-new
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "medeu_models") do
    result = AlmatyMedeuModels::MedeuModels.conduct
  end

  puts result.mini.model
  puts result.full.model
end
