# frozen_string_literal: true

# Image generation · 04 · Isfahan orsi window
#
# Teaches:
# - Image#url is nil when the provider returns inline bytes.
# - Image#base64? is true and Image#data holds the Base64 payload.
# - gpt-image-1-mini has no response_format: url. Asking for it is a
#   BadRequestError, shown in slot 12's cousin: this slot reads the
#   delivery that actually arrived.

require_relative "../../../support/runtime"

module IsfahanOrsiWindow
  # The restoration atelier in Jolfa needs a plate of the orsi window
  # delivered as bytes, not a hosted URL: the workshop PCs have no
  # outbound HTTP.
  class OrsiWindow
    PROMPT = <<~TEXT.strip
      Orsi stained-glass window of a Safavid house in Jolfa, Isfahan, at dusk.
      The wooden lattice and the cobalt-and-amber panes sit over the courtyard.
      Wet plaster, oil lamp, documentary. No figures invented in the courtyard.
    TEXT

    Result = Struct.new(:url, :base64, :data_bytes, :mime_type, keyword_init: true)

    def self.conduct
      configure
      # region: rubyllm-paint
      # focus: RubyLLM.paint
      image = RubyLLM.paint(PROMPT, **Multivitamin::Models.image_paint)
      # endregion: rubyllm-paint

      # region: base64
      # focus: base64?
      Result.new(
        url: image.url,
        base64: image.base64?,
      # endregion: base64
        # region: safe-navigation
        # focus: &.bytesize
        data_bytes: image.data&.bytesize,
        mime_type: image.mime_type
      )
        # endregion: safe-navigation
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "orsi_window") do
    result = IsfahanOrsiWindow::OrsiWindow.conduct
  end

  puts "url=#{result.url.inspect} base64=#{result.base64}"
end
