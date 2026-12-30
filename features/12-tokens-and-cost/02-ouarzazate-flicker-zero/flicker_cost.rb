# frozen_string_literal: true

# Tokens and cost · 02 · Ouarzazate kasbah flicker zero
#
# Teaches:
# - A free slug reports usage.cost 0, and cost.total is that 0.
# - A reported zero is not nil. Missing prices would have been nil.

require_relative "../../../support/runtime"

module OuarzazateFlickerZero
  # The flicker clerk at the kasbah set reads the posted lamp card,
  # then files the cost of that hail. The free clerk reports zero.
  class FlickerCost
    INSTRUCTIONS = <<~TEXT.strip
      You are the flicker clerk on the kasbah night set at Ouarzazate.
      Answer in two short sentences.
      Use only the lamp card in the question.
      Name the 4-second flicker and the 16-second dark.
      Do not invent an amperage.
    TEXT

    CARD_QUESTION = <<~TEXT.strip
      Lamp card at Kasbah Taourirt, Ouarzazate, Friday 16 October 2026, 05:50.
      Studio notes: https://www.ccouarzazate.com/
      Haze 0.6 over the alley. Practical running.
      Flicker 4 seconds, dark 16 seconds.
      The grip cart Ait Benhaddou is standing in for the night interior and needs the pattern.
      Speak the pattern for the log.
    TEXT

    Result = Struct.new(
      :brief,
      :cost_total,
      :reported_cost,
      :cost_is_nil,
      :input_tokens,
      :output_tokens,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      # region: ask
      # focus: ask
      brief = chat.ask(CARD_QUESTION)
      # endregion: ask

      # region: reported-cost
      # focus: brief.tokens.reported_cost
      Result.new(
        brief: brief.content,
        cost_total: brief.cost.total,
        reported_cost: brief.tokens.reported_cost,
      # endregion: reported-cost
        # region: nil
        # focus: nil?
        cost_is_nil: brief.cost.total.nil?,
        input_tokens: brief.tokens.input,
        output_tokens: brief.tokens.output
      )
        # endregion: nil
    end

    def self.open_chat
      RubyLLM.chat(**Multivitamin::Models.chat(provider: :openrouter))
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "flicker_cost") do
    result = OuarzazateFlickerZero::FlickerCost.conduct
  end

  puts result.brief
  puts "cost=#{result.cost_total.inspect} reported=#{result.reported_cost.inspect} nil?=#{result.cost_is_nil}"
end
