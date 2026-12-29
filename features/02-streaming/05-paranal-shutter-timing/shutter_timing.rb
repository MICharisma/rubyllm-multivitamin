# frozen_string_literal: true

# Streaming · 05 · Paranal shutter timing
#
# Teaches:
# - Empty chunks and reasoning-only chunks are not spoken on the control phone.
# - A tight with_max_output_tokens can cut the timing. On a reasoning model
#   the cap can fill with thinking and return nil content. On gpt-4.1-mini
#   the cap is max_output_tokens and the spoken fragment is short.

require_relative "../../../support/runtime"

module ParanalShutterTiming
  # The night astronomer times the UT1 Nasmyth shutter, then tries to
  # dictate a second timing under a tight output cap.
  class ShutterTiming
    INSTRUCTIONS = <<~TEXT.strip
      You are the night astronomer at Cerro Paranal in the Atacama.
      Use only the timing card.
      Name the open of 0.4 seconds and the closed of 9.6 seconds.
    TEXT

    TIMING_QUESTION = <<~TEXT.strip
      Shutter timing card for Wednesday 14 October 2026, UT1 Nasmyth at Cerro Paranal.
      Observatory notes: https://www.eso.org/public/teles-instr/paranal-observatory/vlt/
      UT1 Nasmyth, enclosure closed, lamp burning on the guide probe.
      Open 0.4 seconds. Closed 9.6 seconds.
      Speak the timing for the control phone in one short sentence.
    TEXT

    CLIPPED_QUESTION = <<~TEXT.strip
      The relief asks for the same Paranal UT1 Nasmyth timing again.
      Open 0.4 seconds. Closed 9.6 seconds. UT1 Nasmyth, enclosure closed,
      lamp burning on the guide probe.
      Write two sentences that name the open, the closed, Nasmyth, UT1,
      the enclosure, and the guide probe.
    TEXT

    CLIP = 16

    Result = Struct.new(
      :speech,
      :thinking,
      :spoken_pieces,
      :reasoning_chunks,
      :empty_chunks,
      :clipped_content,
      :clipped_thinking,
      :clipped_finish,
      :clipped_max_tokens,
      :clipped_reasoning_chunks,
      :clipped_spoken_pieces,
      keyword_init: true
    )

    def self.conduct
      configure

      # region: stream
      # focus: stream
      spoken = stream(TIMING_QUESTION, cap: nil)
      clipped = stream(CLIPPED_QUESTION, cap: CLIP)
      # endregion: stream

      Result.new(
        speech: spoken[:message].content,
        thinking: spoken[:message].thinking&.text,
        spoken_pieces: spoken[:spoken],
        reasoning_chunks: spoken[:reasoning],
        empty_chunks: spoken[:empty],
        # region: max-tokens
        # focus: max_tokens?
        clipped_content: clipped[:message].content,
        clipped_thinking: clipped[:message].thinking&.text,
        clipped_finish: clipped[:message].finish_reason,
        clipped_max_tokens: clipped[:message].max_tokens?,
        clipped_reasoning_chunks: clipped[:reasoning],
        clipped_spoken_pieces: clipped[:spoken]
        # endregion: max-tokens
      )
    end

    def self.stream(question, cap:)
      # region: with-max-output-tokens
      # focus: with_max_output_tokens
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.with_max_output_tokens(cap) if cap
      # endregion: with-max-output-tokens

      spoken = []
      reasoning = 0
      empty = 0
      # region: chunk-thinking
      # focus: chunk.thinking
      message = chat.ask(question) do |chunk|
        piece = chunk.content.to_s
        if piece.empty?
          empty += 1
          reasoning += 1 if chunk.thinking&.text
        else
          spoken << piece
        end
      end
      # endregion: chunk-thinking

      { message: message, spoken: spoken, reasoning: reasoning, empty: empty }
    end

    def self.open_chat
      RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = Multivitamin::Cassettes.play(__dir__, "shutter_timing") do
    ParanalShutterTiming::ShutterTiming.conduct
  end

  puts result.speech
  puts
  puts "clipped finish=#{result.clipped_finish} max_tokens=#{result.clipped_max_tokens}"
  puts result.clipped_content.inspect
end
