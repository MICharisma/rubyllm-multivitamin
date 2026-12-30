# frozen_string_literal: true

# Instructions and history · 01 · Lyon Jacquard standing orders
#
# Teaches:
# - with_instructions sets the system prompt.
# - The first chat.messages entry is :system.
# - On OpenAI Responses the clerk's orders ride in instructions, not input.
#   On OpenRouter Chat Completions they are a "role":"system" message.

require_relative "../../../support/runtime"

module LyonJacquardOrders
  # The floor walker at a Croix-Rousse canut loft posts warp-weight
  # standing orders, then asks when weaver Amélie must be back at the loom.
  class JacquardOrders
    INSTRUCTIONS = <<~TEXT.strip
      You are the floor walker at a Croix-Rousse canut loft in Lyon.
      These are the warp-weight standing orders.
      Answer in two short sentences.
      The first sentence starts with Yes or No.
      Use only the evening board in the question.
      Name Amélie.
      Do not invent kilogram figures.
    TEXT

    BOARD_QUESTION = <<~TEXT.strip
      Evening board posted for Wednesday 14 October 2026 at the Jacquard loft, Croix-Rousse, Lyon.
      Maison des Canuts: https://www.maisondescanuts.com/
      Warp beam at 12:18, 8.1 kg remaining.
      Warp beam at 18:55, 2.6 kg remaining.
      Weaver Amélie must be back on the bench before the falling beam
      drops through 4.5 kg, or the punch-card chain fouls the comber-board.
      Must Amélie be back on the bench before the 18:55 reading, and is 4.5 kg
      still above that 2.6 kg remainder?
    TEXT

    Result = Struct.new(
      :brief,
      :roles,
      :first_role,
      :first_content,
      :finish,
      :input_tokens,
      :cost,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      # region: with-instructions
      # focus: with_instructions
      chat.with_instructions(INSTRUCTIONS)
      # endregion: with-instructions
      # region: ask
      # focus: ask
      chat.with_temperature(0.2)
      brief = chat.ask(BOARD_QUESTION)
      # endregion: ask

      Result.new(
        brief: brief.content,
        # region: messages
        # focus: chat.messages.first.role
        roles: chat.messages.map(&:role),
        first_role: chat.messages.first.role,
        first_content: chat.messages.first.content,
        # endregion: messages
        finish: brief.finish_reason,
        input_tokens: brief.tokens.input,
        cost: brief.cost.total
      )
    end

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "jacquard_orders") do
    result = LyonJacquardOrders::JacquardOrders.conduct
  end

  puts result.brief
end
