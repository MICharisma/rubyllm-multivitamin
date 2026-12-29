# frozen_string_literal: true

# Multimodal attachments · 07 · Penang cable check-in
#
# Teaches:
# - A follow-up ask with no new file still sends the earlier recording.
# - The first user message keeps the attachment. The second user message
#   has none. The wire still carries the audio on the first turn.

require_relative "../../../support/runtime"

module PenangCableCheckIn
  # Mei Lin checks in from the landing station. The second question is
  # only the battery voltage, and the recording is not attached again.
  class CableCheckIn
    RECORDING = File.expand_path("cable-check-in.mp3", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the cable watch at the Penang landing station.
      Report what the recording says. Do not add a task Mei Lin did not call.
      Name Mei Lin when you log the check-in.
    TEXT

    CHECK_IN = "Log the check-in. Include the clock time and the battery voltage."
    VOLTAGE = "What voltage did Mei Lin call? Reply with the number of volts only."

    Result = Struct.new(
      :check_in,
      :voltage,
      :roles,
      :attachment_counts,
      :finish,
      :input_tokens,
      :follow_up_input_tokens,
      keyword_init: true
    )

    def self.conduct
      configure
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      # region: ask
      # focus: with:
      check_in = chat.ask(CHECK_IN, with: RECORDING)
      # endregion: ask
      # region: ask-2
      # focus: ask
      voltage = chat.ask(VOLTAGE)
      # endregion: ask-2
      # region: select
      # focus: select
      users = chat.messages.select { |message| message.role == :user }
      # endregion: select

      # region: attachments
      # focus: attachments
      Result.new(
        check_in: check_in.content,
        voltage: voltage.content,
        roles: chat.messages.map(&:role),
        attachment_counts: users.map { |message| message.attachments.length },
      # endregion: attachments
        finish: voltage.finish_reason,
        input_tokens: check_in.tokens.input,
        follow_up_input_tokens: voltage.tokens.input
      )
    end

    def self.open_chat
      chat = RubyLLM.chat(model: Multivitamin::Models::OPENAI_AUDIO, provider: :openai)
      chat.with_temperature(0)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "cable_check_in") do
    result = PenangCableCheckIn::CableCheckIn.conduct
  end

  puts result.check_in
  puts result.voltage
end
