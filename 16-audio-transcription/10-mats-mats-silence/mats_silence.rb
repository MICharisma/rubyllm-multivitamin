# frozen_string_literal: true

# Audio transcription · 10 · Mats Mats silent tape
#
# Teaches:
# - A silent recording still returns a Transcription.
# - text is empty. That is not ContentFilterError and not a missing tape.

require_relative "../../../support/runtime"

module MatsMatsSilence
  # The Mats Mats Bay watch handed over a reel with the lid on the horn
  # mike. The desk still runs it so a blank tape is logged, not guessed.
  class SilentReel
    RECORDING = File.expand_path("mats-mats-silence.mp3", __dir__)

    Result = Struct.new(:text, :model, :blank, keyword_init: true)

    def self.conduct
      configure
      tape = RubyLLM.transcribe(RECORDING, **Multivitamin::Models.transcribe)

      Result.new(
        text: tape.text,
        model: tape.model,
        blank: tape.text.to_s.strip.empty?
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "mats_silence") do
    result = MatsMatsSilence::SilentReel.conduct
  end

  puts result.blank ? "(silent)" : result.text
end
