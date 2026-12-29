# frozen_string_literal: true

# Error handling · 05 · Hue imperial lantern
#
# Teaches:
# - A strict schema that leaves a property out of required is HTTP 400
#   and BadRequestError.
# - request_shape names roles and sizes. It does not hold the ward
#   counts.
# - request_shape.to_h has the same keys every time.

require_relative "../../../support/runtime"

module HueImperialLantern
  # The festival clerk in Hue posts a silk-frame lantern count through a
  # broken schema. OpenAI refuses the format. The desk logs the shape,
  # not the hung numbers.
  class LanternSchema
    # region: schema
    # focus: schema
    BROKEN = {
      name: "LanternCount",
      strict: true,
      schema: {
        type: "object",
        properties: {
          ward: { type: "string", description: "Ward or street the count names" },
          hung: { type: "integer", description: "Silk-frame lanterns already hung" },
          spare_wicks: { type: "integer", description: "Spare wicks, only when the card has one" }
    # endregion: schema
        # region: required
        # focus: required
        },
        required: %w[ward hung],
        additionalProperties: false
      }
    }.freeze
        # endregion: required

    INSTRUCTIONS = <<~TEXT.strip
      You are the festival clerk in Hue.
      Fill LanternCount from the card. Copy the ward and the hung count.
    TEXT

    CARD_QUESTION = <<~TEXT.strip
      Silk-frame lantern card, Hue, Friday 16 October 2026.
      Festival notes: https://vietnam.travel/.
      Ward: Gia Hoi.
      Hung: 186.
      The card has no spare-wick count.
    TEXT

    Result = Struct.new(
      :error,
      :status,
      :message,
      :shape,
      :shape_hash,
      :shape_text,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: with-schema
      # focus: with_schema
      chat.with_schema(BROKEN)

      error = nil
      begin
        chat.ask(CARD_QUESTION)
      rescue RubyLLM::Error => raised
        error = raised
      end
      # endregion: with-schema

      Result.new(
        # region: request-shape
        # focus: request_shape
        error: error,
        status: error&.response&.status,
        message: error&.message,
        shape: error&.request_shape,
        shape_hash: error&.request_shape&.to_h,
        shape_text: error&.request_shape&.to_s
        # endregion: request-shape
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "lantern_schema") do
    result = HueImperialLantern::LanternSchema.conduct
  end

  puts "#{result.error.class} #{result.status}"
  puts result.message
  puts result.shape_text
end
