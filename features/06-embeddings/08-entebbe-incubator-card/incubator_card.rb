# frozen_string_literal: true

# Embeddings · 08 · Entebbe incubator plaque
#
# Teaches:
# - with: sends an image beside one text on a multimodal embedding model.
# - OpenRouter wraps that as a content array of text and image_url.
# - OpenAI text-embedding-3-small raises UnsupportedAttachmentError
#   before any HTTP call.

require_relative "../../../support/runtime"

module EntebbeIncubatorCard
  # The night clerk at UVRI embeds the photographed incubator plaque with a
  # one-line caption so a later query can retrieve the falling reading.
  class IncubatorCard
    # region: file-expand-path
    # focus: File.expand_path
    PLAQUE = File.expand_path("incubator-plaque.png", __dir__)
    CAPTION = "Entebbe UVRI incubator plaque, Wednesday 14 October 2026, 37.4 C, falling."
    VISION_MODEL = "google/gemini-embedding-2"
    CARD_WIDTH = 768
    # endregion: file-expand-path

    Result = Struct.new(
      :vectors,
      :model_id,
      :input_tokens,
      :cost,
      keyword_init: true
    )

    def self.conduct
      # region: rubyllm-embed
      # focus: RubyLLM.embed
      configure_openrouter
      embedding = RubyLLM.embed(
        CAPTION,
        model: VISION_MODEL,
        provider: :openrouter,
        assume_model_exists: true,
      # endregion: rubyllm-embed
        # region: with
        # focus: with:
        with: PLAQUE,
        dimensions: CARD_WIDTH
      )
        # endregion: with

      # region: vectors
      # focus: embedding.vectors
      Result.new(
        vectors: embedding.vectors,
        model_id: embedding.model,
        input_tokens: embedding.tokens.input,
        cost: embedding.cost.total
      # endregion: vectors
      )
    end

    def self.configure_openrouter = Multivitamin::Runtime.configure(provider: :openrouter)

    def self.configure_openai = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = Multivitamin::Cassettes.play(__dir__, "incubator_card") do
    EntebbeIncubatorCard::IncubatorCard.conduct
  end

  puts "#{result.model_id} #{result.vectors.length} dimensions"
end
