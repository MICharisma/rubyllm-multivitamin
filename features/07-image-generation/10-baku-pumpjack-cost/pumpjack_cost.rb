# frozen_string_literal: true

# Image generation · 10 · Baku pumpjack cost
#
# Teaches:
# - Image#tokens.input and tokens.output are filled from usage.
# - Image#cost.total is nil when the registry has no image price and the
#   response omits usage.cost.
# - That is not the same as a free chat model's cost of 0.

require_relative "../../../support/runtime"

module BakuPumpjackCost
  # The field clerk at Balakhani wants a plate of the pumpjack with the
  # walking beam on the noon stroke, then records the token counts on
  # the work order.
  class PumpjackCost
    PROMPT = <<~TEXT.strip
      Pumpjack at Balakhani field, Baku, with a walking beam on the noon stroke.
      Horsehead wet, pitman taut, 14 October 2026 morning run.
      Documentary engineering plate. No crew on the walkway.
    TEXT

    Result = Struct.new(
      :input_tokens,
      :output_tokens,
      :cost_total,
      :cost_input,
      :cost_output,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-paint
      # focus: RubyLLM.paint
      image = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint)
      # endregion: rubyllm-paint

      # region: tokens
      # focus: image.tokens.input
      Result.new(
        input_tokens: image.tokens.input,
        output_tokens: image.tokens.output,
      # endregion: tokens
        # region: cost
        # focus: image.cost.total
        cost_total: image.cost.total,
        cost_input: image.cost.input,
        cost_output: image.cost.output
      )
        # endregion: cost
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "pumpjack_cost") do
    result = BakuPumpjackCost::PumpjackCost.conduct
  end

  puts "tokens #{result.input_tokens}/#{result.output_tokens} cost #{result.cost_total.inspect}"
end
