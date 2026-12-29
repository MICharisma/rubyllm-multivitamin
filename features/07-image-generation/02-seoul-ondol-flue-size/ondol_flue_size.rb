# frozen_string_literal: true

# Image generation · 02 · Seoul ondol flue size
#
# Teaches:
# - size: is sent on the images/generations payload for OpenAI.
# - gpt-image-1-mini accepts 1024x1024, 1024x1536, 1536x1024, and auto.
# - The smallest of those, 1024x1024, is the bottled default.

require_relative "../../../support/runtime"

module SeoulOndolFlueSize
  class OndolFlueSize
    # region: heredoc
    # focus: PROMPT
    PROMPT = <<~TEXT.strip
      Square documentary plate of the ondol flue at Hanok 14, Bukchon-ro, Seoul.
      The flue cap stands above the kitchen ondol. Rain on the clay stack.
      Ondol survey reference for Bukchon, not a postcard.
      No people, no courtyard invented beyond the flue.
    TEXT
    # endregion: heredoc

    Result = Struct.new(:image, :size_on_wire, keyword_init: true)

    def self.conduct
      configure
      # region: image-paint
      # focus: size:
      options = Multivitamin::Models.image_paint(size: "1024x1024")
      # endregion: image-paint
      # region: rubyllm-paint
      # focus: **options
      image = RubyLLM.paint(PROMPT, **options)
      # endregion: rubyllm-paint
      # region: fetch
      # focus: fetch
      Result.new(image: image, size_on_wire: options.fetch(:size))
      # endregion: fetch
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "ondol_flue_size") do
    result = SeoulOndolFlueSize::OndolFlueSize.conduct
  end
  puts result.image.model
  puts result.size_on_wire
end
