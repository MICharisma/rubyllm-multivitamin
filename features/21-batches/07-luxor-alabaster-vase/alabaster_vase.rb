# frozen_string_literal: true

# Batches · 07 · Luxor alabaster-vase cost until complete
#
# Teaches:
# - batch.cost.total is nil until the batch ends.
# - tokens stay empty while messages are still nil.

require_relative "../../../support/runtime"

module LuxorAlabasterVase
  class VaseBatch
    INSTRUCTIONS = <<~TEXT.strip
      You are the vase clerk at the alabaster loft in Luxor.
      Answer in one short sentence from the card only.
      Name 7 vases and Nefret.
    TEXT

    CARD = <<~TEXT.strip
      Luxor alabaster loft card, Friday 16 October 2026.
      7 vases on the west bench. Nefret polishes the next rim.
      How many vases, and who polishes the rim?
    TEXT

    Result = Struct.new(:complete, :cost_total, :token_input, :status, keyword_init: true)

    def self.conduct
      configure
      chat = open_chat
      # region: rubyllm-batch
      # focus: RubyLLM.batch
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask_later(CARD)
      batch = RubyLLM.batch([chat])
      # endregion: rubyllm-batch
      # region: refresh
      # focus: refresh
      batch.refresh
      # endregion: refresh
      Result.new(
        # region: tokens
        # focus: tokens
        complete: batch.complete?,
        cost_total: batch.cost.total,
        token_input: batch.tokens.input,
        status: batch.status
        # endregion: tokens
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)

    def self.open_chat(model: nil)
      kwargs = Multivitamin::Models.chat(provider: :openai)
      kwargs = kwargs.merge(model: model) if model
      chat = RubyLLM.chat(**kwargs)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "alabaster_vase") do
    result = LuxorAlabasterVase::VaseBatch.conduct
  end
  puts "complete=#{result.complete} cost=#{result.cost_total.inspect} tokens=#{result.token_input.inspect}"
end
