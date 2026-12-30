# frozen_string_literal: true

# Embeddings · 01 · Antananarivo vanilla cellar
#
# Teaches:
# - RubyLLM.embed turns one string into a vector on embedding.vectors.
# - A single string comes back as a flat Array of Float, not an array of vectors.
# - model, tokens.input, cost.total, and sparse_vectors are read off that result.

require_relative "../../../support/runtime"

module AntananarivoVanillaCellar
  # The Razafy household in Isotry embeds one posted curing note so later
  # harvests can search the desk without rereading the chalk.
  class CuringNote
    # region: heredoc
    # focus: BOARD_NOTE
    BOARD_NOTE = <<~TEXT.strip
      Antananarivo vanilla cellar, Wednesday 14 October 2026.
      Isotry curing shed, crate 4 of Bourbon beans.
      Noro opens crate 4 at 06:42, 0.4 m below the lid.
      Hery can take the first braid at 08:57.
      Lalao clears the sweating ledge at 10:46.
    TEXT
    # endregion: heredoc

    Result = Struct.new(
      :vectors,
      :model_id,
      :sparse_vectors,
      :input_tokens,
      :cost,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-embed
      # focus: RubyLLM.embed
      embedding = RubyLLM.embed(BOARD_NOTE, **embed_args)
      # endregion: rubyllm-embed

      Result.new(
        # region: vectors
        # focus: embedding.vectors
        vectors: embedding.vectors,
        model_id: embedding.model,
        sparse_vectors: embedding.sparse_vectors,
        input_tokens: embedding.tokens.input,
        cost: embedding.cost.total
        # endregion: vectors
      )
    end

    # region: models-embed
    # focus: Models.embed
    def self.embed_args
      Multivitamin::Models.embed(provider: :openai)
    end
    # endregion: models-embed

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = Multivitamin::Cassettes.play(__dir__, "curing_note") do
    AntananarivoVanillaCellar::CuringNote.conduct
  end

  puts "#{result.model_id} #{result.vectors.length} dimensions"
end
