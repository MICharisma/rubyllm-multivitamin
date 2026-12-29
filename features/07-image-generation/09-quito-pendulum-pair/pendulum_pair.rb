# frozen_string_literal: true

# Image generation · 09 · Quito pendulum pair
#
# Teaches:
# - count: 2 sends n: 2 and returns an Array of Image.
# - Usage lives on the first image. The second image's tokens.output is nil.
# - A count of 1 (the default) returns a single Image, not a one-element array.

require_relative "../../../support/runtime"

module QuitoPendulumPair
  # The clerk at Ciudad Mitad del Mundo wants two plates of the Foucault
  # pendulum, one for the noon round and one for the relief's kit.
  class PendulumPair
    PROMPT = <<~TEXT.strip
      Foucault pendulum in the equatorial hall at Ciudad Mitad del Mundo, Quito.
      Bob at the noon mark, 16.4 s period, brass disk, lamp over the log.
      Two plates from one request for the noon round and the relief kit. Documentary.
    TEXT

    Result = Struct.new(
      :images,
      :first_output_tokens,
      :second_output_tokens,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-paint
      # focus: count:
      images = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint(count: 2))
      # endregion: rubyllm-paint

      # region: fetch
      # focus: fetch
      Result.new(
        images: images,
        first_output_tokens: images.fetch(0).tokens.output,
      # endregion: fetch
        # region: fetch-3
        # focus: fetch
        second_output_tokens: images.fetch(1).tokens.output
      )
        # endregion: fetch-3
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "pendulum_pair") do
    result = QuitoPendulumPair::PendulumPair.conduct
  end

  puts result.images.length
  puts result.first_output_tokens
  puts result.second_output_tokens.inspect
end
