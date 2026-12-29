# frozen_string_literal: true

# Image generation · 12 · Vilnius stamp size refusal
#
# Teaches:
# - size: "256x256" raises RubyLLM::BadRequestError on gpt-image-1-mini.
# - The message lists the sizes the model accepts.
# - The cassette is the 400. There is no image payload to shrink.

require_relative "../../../support/runtime"

module VilniusStampSizeRefusal
  # The philatelic desk asked for a 256-pixel plate of the Gediminas
  # Tower issue. The model refuses that size.
  class StampSizeRefusal
    # region: heredoc
    # focus: PROMPT
    PROMPT = <<~TEXT.strip
      Stamp desk plate of the 1922 Gediminas-Tower issue, Vilnius philatelic bureau, with a
      watermark correction in the margin off the perforation. Tongs on the table.
      Documentary. No invented overprints.
    TEXT
    # endregion: heredoc

    Result = Struct.new(:error_class, :message, keyword_init: true)

    def self.conduct
      # region: rubyllm-paint
      # focus: size:
      configure
      RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint(size: "256x256"))
      Result.new(error_class: nil, message: nil)
      # endregion: rubyllm-paint
    # region: badrequesterror
    # focus: BadRequestError
    rescue RubyLLM::BadRequestError => error
      Result.new(error_class: error.class, message: error.message)
    end
    # endregion: badrequesterror

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "stamp_size_refusal") do
    result = VilniusStampSizeRefusal::StampSizeRefusal.conduct
  end

  puts result.error_class
  puts result.message
end
