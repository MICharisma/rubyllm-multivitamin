# frozen_string_literal: true

# Text to speech · 03 · Irondale WAV format
#
# Teaches:
# - format: "wav" is sent as response_format on the payload.
# - Speech#format is wav and mime_type is audio/wav.
# - save writes RIFF bytes and returns the path.

require "tmpdir"
require_relative "../../../support/runtime"

module IrondaleWavFormat
  # The mill clerk at Irondale files the pile hail as WAV for the dock
  # recorder, which will not take an MP3.
  class IrondaleWav
    HAIL = "Irondale mill. Tide at the piles."

    Result = Struct.new(:format, :mime_type, :magic, :returned_path, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-speak
      # focus: format:
      speech = RubyLLM.speak(HAIL, **Multivitamin::Models.speech(format: "wav"))
      # endregion: rubyllm-speak
      # region: save
      # focus: save
      path = File.join(Dir.mktmpdir("irondale-mill-"), "pile_hail.wav")
      returned = speech.save(path)
      bytes = File.binread(path)
      # endregion: save

      # region: byteslice
      # focus: byteslice
      Result.new(
        format: speech.format,
        mime_type: speech.mime_type,
        magic: bytes.byteslice(0, 4),
        returned_path: returned
      # endregion: byteslice
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "irondale_wav") do
    result = IrondaleWavFormat::IrondaleWav.conduct
  end

  puts result.format
  puts result.mime_type
  puts result.magic.inspect
end
