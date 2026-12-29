# frozen_string_literal: true

# Text to speech · 10 · Rat Island mime_type
#
# Teaches:
# - Speech#mime_type follows format:, not the HTTP Content-Type header.
# - mp3 is audio/mpeg. wav is audio/wav.
# - Both clips stay on tts-1.

require_relative "../../../support/runtime"

module RatIslandMimeType
  # The channel watch between Rat Island and Indian Island files the same
  # hail as MP3 for the VHF desk and as WAV for the recorder.
  class RatMime
    HAIL = "Rat Island. Mime on the wire."

    Result = Struct.new(:mp3_mime, :wav_mime, :mp3_format, :wav_format, :mp3_magic, :wav_magic, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-speak
      # focus: RubyLLM.speak
      mp3 = RubyLLM.speak(HAIL, **Multivitamin::Models.speech)
      # endregion: rubyllm-speak
      # region: format
      # focus: format
      wav = RubyLLM.speak(HAIL, **Multivitamin::Models.speech(format: "wav"))
      # endregion: format

      # region: mime-type
      # focus: mime_type
      Result.new(
        mp3_mime: mp3.mime_type,
        wav_mime: wav.mime_type,
        mp3_format: mp3.format,
        wav_format: wav.format,
      # endregion: mime-type
        # region: getbyte
        # focus: getbyte
        mp3_magic: mp3.to_blob.getbyte(0),
        wav_magic: wav.to_blob.byteslice(0, 4)
        # endregion: getbyte
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "rat_mime") do
    result = RatIslandMimeType::RatMime.conduct
  end

  puts "#{result.mp3_format} #{result.mp3_mime}"
  puts "#{result.wav_format} #{result.wav_mime}"
end
