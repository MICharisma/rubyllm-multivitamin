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
    PROMPT = <<~TEXT.strip
      Square documentary plate of the ondol flue at Hanok 14, Bukchon-ro, Seoul.
      The flue cap stands above the kitchen ondol. Rain on the clay stack.
      Ondol survey reference for Bukchon, not a postcard.
      No people, no courtyard invented beyond the flue.
    TEXT

    Result = Struct.new(:image, :size_on_wire, keyword_init: true)

    def self.conduct
      configure
      options = Multivitamin::Models.image_paint(size: "1024x1024")
      image = RubyLLM.paint(PROMPT, **options)
      Result.new(image: image, size_on_wire: options.fetch(:size))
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
