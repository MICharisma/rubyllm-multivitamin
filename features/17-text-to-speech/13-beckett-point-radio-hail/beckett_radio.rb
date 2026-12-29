# frozen_string_literal: true

# Text to speech · 13 · Beckett Point radio hail capstone
#
# Teaches:
# - chat.ask writes a radio card, then speak, then save.
# - The saved path is the spoken answer.
# - Roles, the speech model, and the file bytes sit on one card.

require "tmpdir"
require_relative "../../../support/runtime"

module BeckettPointRadioHail
  # The radio clerk at Beckett Point writes a one-sentence card for the
  # packet Alden, speaks it, and files the clip next to the card.
  class BeckettRadio
    INSTRUCTIONS = <<~TEXT.strip
      You are the radio clerk at Beckett Point on Discovery Bay.
      Answer in one short sentence of at most ten words.
      Name Beckett Point and the packet Alden.
      Do not invent a tide height.
    TEXT

    QUESTION = "Write the radio card hail for Alden inbound at Beckett Point."

    Result = Struct.new(
      :answer,
      :speech_model,
      :saved_path,
      :file_bytes,
      :roles,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: ask
      # focus: ask
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      answer = chat.ask(QUESTION)
      # endregion: ask

      # region: rubyllm-speak
      # focus: RubyLLM.speak
      speech = RubyLLM.speak(answer.content, **Multivitamin::Models.speech)
      # endregion: rubyllm-speak
      # region: save
      # focus: save
      path = File.join(Dir.mktmpdir("beckett-point-"), "radio_card.mp3")
      speech.save(path)
      # endregion: save

      # region: file-binread
      # focus: File.binread
      Result.new(
        answer: answer.content,
        speech_model: speech.model,
        saved_path: path,
        file_bytes: File.binread(path),
        roles: chat.messages.map(&:role)
      )
      # endregion: file-binread
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "beckett_radio") do
    result = BeckettPointRadioHail::BeckettRadio.conduct
  end

  puts result.answer
  puts result.saved_path
end
