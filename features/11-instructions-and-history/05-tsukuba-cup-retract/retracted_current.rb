# frozen_string_literal: true

# Instructions and history · 05 · Tsukuba Faraday-cup retraction
#
# Teaches:
# - chat.messages is the transcript the next request will send.
# - Assigning messages drops a retracted user and assistant turn.
# - The next request body no longer carries the bad current.

require_relative "../../../support/runtime"

module TsukubaCupRetract
  # The beam clerk at KEK Tsukuba logs a fouled Faraday cup of 14 nA
  # under line DH, then retracts that pair from the transcript before
  # posting the corrected 22 nA current.
  class RetractedCurrent
    INSTRUCTIONS = <<~TEXT.strip
      You are the beam clerk working the Faraday cup on linac line DH at KEK Tsukuba.
      Answer in two short sentences.
      Use only the current that is still in this chat.
      Quote the current in nanoamperes.
      Do not invent a current.
    TEXT

    FOULED_QUESTION = <<~TEXT.strip
      Current ticket for Faraday cup DH, Wednesday 14 October 2026.
      Lab page: https://www.kek.jp/
      Faraday cup under the beam: 14 nA.
      The cup is on station. Record the current on the ticket.
    TEXT

    CORRECTED_QUESTION = <<~TEXT.strip
      The cup was fouled on a stray secondary. That 14 nA reading is retracted.
      Corrected Faraday cup under DH: 22 nA.
      What current goes on the ticket?
    TEXT

    Result = Struct.new(
      :fouled,
      :corrected,
      :roles_before_trim,
      :roles_after_trim,
      :roles,
      :trimmed_still_has_fouled,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      fouled = chat.ask(FOULED_QUESTION)
      roles_before_trim = chat.messages.map(&:role)
      # endregion: ask

      # region: messages
      # focus: messages =
      system = chat.messages.first
      chat.messages = [system]
      roles_after_trim = chat.messages.map(&:role)
      # endregion: messages
      # region: ask-3
      # focus: ask
      corrected = chat.ask(CORRECTED_QUESTION)
      # endregion: ask-3

      Result.new(
        fouled: fouled.content,
        corrected: corrected.content,
        roles_before_trim: roles_before_trim,
        roles_after_trim: roles_after_trim,
        # region: any
        # focus: any?
        roles: chat.messages.map(&:role),
        trimmed_still_has_fouled: chat.messages.any? { |message|
          message.content.to_s.include?("Faraday cup under the beam: 14 nA.")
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
  Multivitamin::Cassettes.play(__dir__, "retracted_current") do
    result = TsukubaCupRetract::RetractedCurrent.conduct
  end

  puts result.fouled
  puts
  puts result.corrected
end
