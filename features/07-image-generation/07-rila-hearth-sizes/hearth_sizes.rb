# frozen_string_literal: true

# Image generation · 07 · Rila hearth sizes
#
# Teaches:
# - Two paint calls with two sizes produce two request bodies.
# - 1024x1024 is square. 1536x1024 is the landscape size this model lists.
# - Each call is its own images/generations interaction.

require_relative "../../../support/runtime"

module RilaHearthSizes
  # The kitchen at Rila Monastery wants a square plate of the hearth and
  # a landscape plate of the same hearth against the courtyard colonnade.
  class HearthSizes
    # region: heredoc
    # focus: SQUARE
    SQUARE = <<~TEXT.strip
      Square plate of the kitchen hearth at Rila Monastery, hanging chain and copper cauldron,
      one bay west of the courtyard well.
      Six links above the grate, andirons taut, documentary.
    TEXT
    # endregion: heredoc

    # region: heredoc-2
    # focus: LANDSCAPE
    LANDSCAPE = <<~TEXT.strip
      Landscape plate of the same Rila kitchen hearth against the courtyard colonnade,
      Rila Monastery, Rilska valley, afternoon light from the west.
      The hearth and the colonnade in one frame. Documentary.
    TEXT
    # endregion: heredoc-2

    Result = Struct.new(:square, :landscape, keyword_init: true)

    def self.conduct
      configure
      # region: hash
      # focus: views
      views = { square: [SQUARE, "1024x1024"], landscape: [LANDSCAPE, "1536x1024"] }
      # endregion: hash
      # region: transform-values
      # focus: transform_values
      plates = views.transform_values do |prompt, size|
        RubyLLM.paint(prompt, **Multivitamin::Models.image_paint(size:))
      end
      # endregion: transform-values
      # region: keyword-splat
      # focus: **plates
      Result.new(**plates)
      # endregion: keyword-splat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "hearth_sizes") do
    result = RilaHearthSizes::HearthSizes.conduct
  end

  puts result.square.model
  puts result.landscape.model
end
