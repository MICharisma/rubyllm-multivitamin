# frozen_string_literal: true

# Image generation · 06 · Tbilisi sulfur-bath prompt
#
# Teaches:
# - Image#revised_prompt is the provider's rewrite when one is reported.
# - gpt-image-1-mini does not rewrite. revised_prompt is nil.
# - The original prompt is the one on the wire.

require_relative "../../../support/runtime"

module TbilisiSulfurBathPrompt
  # The bath desk at Abanotubani wants a blue-hour plate of the brick
  # domes and logs whether the provider rewrote the prompt on the way.
  class SulfurBath
    # region: heredoc
    # focus: PROMPT
    PROMPT = <<~TEXT.strip
      Abanotubani sulfur baths at blue hour, Tbilisi.
      Bath 4 holds the men's hall; bath 9 is empty for the night fireman.
      Steam on the brick domes. Sodium lamps on the lane.
      Documentary, wet brick, no bathers on the steps.
    TEXT
    # endregion: heredoc

    Result = Struct.new(:revised_prompt, :original_prompt, :model, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-paint
      # focus: RubyLLM.paint
      image = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint)
      # endregion: rubyllm-paint

      # region: revised-prompt
      # focus: image.revised_prompt
      Result.new(
        revised_prompt: image.revised_prompt,
        original_prompt: PROMPT,
        model: image.model
      )
      # endregion: revised-prompt
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sulfur_bath") do
    result = TbilisiSulfurBathPrompt::SulfurBath.conduct
  end

  puts result.revised_prompt.inspect
end
