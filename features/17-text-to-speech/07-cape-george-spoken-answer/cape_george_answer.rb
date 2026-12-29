# frozen_string_literal: true

# Text to speech · 07 · Cape George spoken chat answer
#
# Teaches:
# - chat.ask writes a hail, then RubyLLM.speak reads that answer.
# - The speech request body is the assistant content, not the question.
# - Two HTTP calls share one cassette: chat, then speech.

require_relative "../../../support/runtime"

module CapeGeorgeSpokenAnswer
  # The watch at Cape George asks the clerk for a one-sentence inbound
  # hail, then speaks that answer over Discovery Bay.
  class CapeGeorgeAnswer
    INSTRUCTIONS = <<~TEXT.strip
      You are the watch at Cape George on Discovery Bay.
      Answer in one short sentence of at most ten words.
      Name Cape George and the packet Alden.
      Do not invent a tide height.
    TEXT

    QUESTION = "Write the inbound hail for the packet Alden off Cape George."

    Result = Struct.new(:answer, :speech_model, :roles, :spoken_bytes, keyword_init: true)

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
      # focus: answer.content
      speech = RubyLLM.speak(answer.content, **Multivitamin::Models.speech)
      # endregion: rubyllm-speak

      # region: to-blob
      # focus: to_blob
      Result.new(
        answer: answer.content,
        speech_model: speech.model,
        roles: chat.messages.map(&:role),
        spoken_bytes: speech.to_blob.bytesize
      )
      # endregion: to-blob
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "cape_george_answer") do
    result = CapeGeorgeSpokenAnswer::CapeGeorgeAnswer.conduct
  end

  puts result.answer
  puts result.speech_model
end
