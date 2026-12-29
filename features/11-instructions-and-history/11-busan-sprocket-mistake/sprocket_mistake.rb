# frozen_string_literal: true

# Instructions and history · 11 · Busan sprocket mistake left in
#
# Teaches:
# - An earlier assistant mistake can stay in chat.messages on purpose.
# - The next request still carries that wrong interval.
# - The follow-up can still read the front interval off the card.

require_relative "../../../support/runtime"

module BusanSprocketMistake
  # Last watch at a Busan film lab posted the rear sprocket as 6 frames.
  # The card says 2.5. The clerk leaves that mistake on the transcript
  # and asks only for the front sprocket.
  class SprocketMistake
    INSTRUCTIONS = <<~TEXT.strip
      You are the sprocket clerk at a 35 mm lab in Haeundae, Busan.
      Answer in two short sentences.
      Use only the sprocket card in this chat.
      Do not invent a frame interval.
    TEXT

    SEEDED_USER = <<~TEXT.strip
      Sprocket card posted at the Haeundae lab, Busan, Wednesday 14 October 2026.
      Festival page: https://www.biff.kr/
      Front sprocket: 4 frames.
      Rear sprocket: 2.5 frames.
      Both are fixed white when lined up the inbound printer to the contact gate.
      What is the rear sprocket interval?
    TEXT

    SEEDED_ASSISTANT = "The rear sprocket at Haeundae flashes every 6 frames."

    FRONT_QUESTION = "What is the front sprocket interval on the card?"

    Result = Struct.new(
      :front,
      :roles,
      :mistake_still_present,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      # region: with-instructions
      # focus: with_instructions
      chat.with_instructions(INSTRUCTIONS)
      # endregion: with-instructions
      # region: add-message
      # focus: add_message
      [[:user, SEEDED_USER], [:assistant, SEEDED_ASSISTANT]].each do |role, content|
        chat.add_message(role:, content:)
      end
      # endregion: add-message
      # region: ask
      # focus: ask
      chat.with_temperature(0.2)
      front = chat.ask(FRONT_QUESTION)
      # endregion: ask

      Result.new(
        front: front.content,
        # region: any
        # focus: any?
        roles: chat.messages.map(&:role),
        mistake_still_present: chat.messages.any? { |message|
          message.role == :assistant && message.content.include?("6 frames")
        }
        # endregion: any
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
  Multivitamin::Cassettes.play(__dir__, "sprocket_mistake") do
    result = BusanSprocketMistake::SprocketMistake.conduct
  end

  puts result.front
end
