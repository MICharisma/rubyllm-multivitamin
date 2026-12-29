# frozen_string_literal: true

# Moderation · 08 · Alice Springs didgeridoo
#
# Teaches:
# - A WAV the moderation protocol cannot format raises
#   UnsupportedAttachmentError before any HTTP call.
# - There is no cassette file.

require_relative "../../../support/runtime"

module AliceSpringsDidgeridoo
  # The rehearsal loft in Alice Springs still files last winter's
  # didgeridoo take as a WAV. Omni-moderation will not take audio. The
  # refusal never leaves the desk.
  class DidgeridooTape
    TAPE = File.expand_path("rehearsal-tape.wav", __dir__)

    Result = Struct.new(:error, :mime, :is_llm_error, keyword_init: true)

    def self.conduct
      configure

      # region: attachment-new
      # focus: Attachment.new
      tape = RubyLLM::Attachment.new(TAPE)
      # endregion: attachment-new
      error = nil
      # region: rubyllm-moderate
      # focus: RubyLLM.moderate
      begin
        RubyLLM.moderate(with: TAPE, **Multivitamin::Models.moderation)
      rescue RubyLLM::Error => raised
        error = raised
      end
      # endregion: rubyllm-moderate

      # region: mime-type
      # focus: mime_type
      Result.new(
        error: error,
        mime: tape.mime_type,
        is_llm_error: error.is_a?(RubyLLM::Error)
      )
      # endregion: mime-type
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "didgeridoo_tape") do
    result = AliceSpringsDidgeridoo::DidgeridooTape.conduct
  end

  puts result.error.class
  puts result.error.message
end
