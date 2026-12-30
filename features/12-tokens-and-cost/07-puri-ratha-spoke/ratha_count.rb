# frozen_string_literal: true

# Tokens and cost · 07 · Puri ratha-spoke reported price
#
# Teaches:
# - cost.total is the provider's usage.cost when one is present.
# - Component costs still come from the registry. An assumed free slug
#   has none, so cost.input stays nil while total is the reported 0.
# - cost_for on gpt-4.1-mini, using Tokens without reported_cost, is a
#   registry estimate for the same work.

require_relative "../../../support/runtime"

module PuriRathaSpoke
  # The spoke clerk at the Puri ratha yard files the morning count on
  # ratha 1, then compares the reported cost with a registry estimate
  # for the same token work.
  class RathaCount
    INSTRUCTIONS = <<~TEXT.strip
      You are the spoke clerk at the ratha yard in Puri.
      Answer in two short sentences.
      Use only the count board in the question.
      Name 86 spokes and ratha 1.
      Do not invent an axle figure.
    TEXT

    BOARD_QUESTION = <<~TEXT.strip
      Puri ratha-yard count board, Friday 16 October 2026, 07:15.
      Temple notes: https://www.shreejagannatha.in/
      Ratha 1, morning window 06:00 to 07:00: 86 spokes, 12 iron tyres, 0 cracked axles.
      The yard is holding the cart Gundicha for a 07:30 roll to the sand.
      How many spokes on ratha 1, and are cracked axles zero?
    TEXT

    Result = Struct.new(
      :brief,
      :cost_total,
      :cost_input,
      :cost_output,
      :reported_cost,
      :registry_mini_total,
      :unlisted_with_reported,
      :bare_unlisted_total,
      :input_tokens,
      :output_tokens,
      keyword_init: true
    )

    UNLISTED = "puri-ratha-clerk-unlisted"

    def self.conduct
      configure

      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      # region: ask
      # focus: ask
      brief = chat.ask(BOARD_QUESTION)
      # endregion: ask

      # region: tokens-new
      # focus: Tokens.new
      work = RubyLLM::Tokens.new(input: brief.tokens.input, output: brief.tokens.output)
      # endregion: tokens-new
      # region: model-default
      # focus: Model.default
      mini = RubyLLM.models.find("gpt-4.1-mini", provider: :openai)
      unlisted = RubyLLM::Model.default(UNLISTED, "openai")
      # endregion: model-default

      Result.new(
        brief: brief.content,
        # region: reported-cost
        # focus: brief.tokens.reported_cost
        cost_total: brief.cost.total,
        cost_input: brief.cost.input,
        cost_output: brief.cost.output,
        reported_cost: brief.tokens.reported_cost,
        # endregion: reported-cost
        # region: cost-for
        # focus: cost_for
        registry_mini_total: mini.cost_for(work).total,
        unlisted_with_reported: unlisted.cost_for(brief.tokens).total,
        bare_unlisted_total: unlisted.cost_for(work).total,
        # endregion: cost-for
        input_tokens: brief.tokens.input,
        output_tokens: brief.tokens.output
      )
    end

    def self.open_chat
      RubyLLM.chat(**Multivitamin::Models.chat(provider: :openrouter))
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "ratha_count") do
    result = PuriRathaSpoke::RathaCount.conduct
  end

  puts result.brief
  puts "reported=#{result.reported_cost.inspect} total=#{result.cost_total.inspect} " \
       "input=#{result.cost_input.inspect} mini=#{result.registry_mini_total.inspect} " \
       "bare_unlisted=#{result.bare_unlisted_total.inspect}"
end
