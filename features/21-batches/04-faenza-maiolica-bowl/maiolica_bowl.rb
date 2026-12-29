# frozen_string_literal: true

# Batches · 04 · Faenza maiolica-bowl tool then rebatch
#
# Teaches:
# - A chat must be awaiting the model before it can enter a batch.
# - After a live tool round, ask_later stages the next turn for RubyLLM.batch.

require_relative "../../../support/runtime"

module FaenzaMaiolicaBowl
  class PostedMaiolicaCard < RubyLLM::Tool
    description "Reads the maiolica bowl card posted at the Faenza yard"

    def self.tool_name
      "posted_maiolica_card"
    end

    CARD = <<~TEXT.strip
      Faenza maiolica yard card for Friday 16 October 2026.
      Bench FZ-4, 9 bowls, cart Chiara alongside at 06:50.
    TEXT

    def execute
      CARD
    end
  end

  class BowlBatch
    INSTRUCTIONS = <<~TEXT.strip
      You are the bowl clerk at the maiolica yard in Faenza.
      Call posted_maiolica_card once when you need the card.
      Then answer in two short sentences. Name 9 bowls and Chiara.
    TEXT

    FIRST = <<~TEXT.strip
      Morning maiolica at the Faenza yard. How many bowls, and which cart is alongside?
    TEXT

    FOLLOW = <<~TEXT.strip
      Confirm the bench id from the same card.
    TEXT

    Result = Struct.new(:tool_roles, :batch_id, :status, :awaiting, keyword_init: true)

    def self.conduct
      configure
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      # region: with-tool-options
      # focus: with_tool_options
      chat.with_tools(PostedMaiolicaCard)
      chat.with_tool_options(choice: PostedMaiolicaCard)
      chat.ask(FIRST)
      tool_roles = chat.messages.map(&:role)
      # endregion: with-tool-options
      # region: ask-later
      # focus: ask_later
      chat.ask_later(FOLLOW)
      awaiting = !chat.complete? && %i[user tool].include?(chat.messages.last.role)
      # endregion: ask-later
      # region: rubyllm-batch
      # focus: RubyLLM.batch
      batch = RubyLLM.batch([chat])
      Result.new(tool_roles: tool_roles, batch_id: batch.id, status: batch.status, awaiting: awaiting)
      # endregion: rubyllm-batch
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
  Multivitamin::Cassettes.play(__dir__, "maiolica_bowl") do
    result = FaenzaMaiolicaBowl::BowlBatch.conduct
  end
  puts "roles=#{result.tool_roles.join(",")} id=#{result.batch_id} awaiting=#{result.awaiting}"
end
