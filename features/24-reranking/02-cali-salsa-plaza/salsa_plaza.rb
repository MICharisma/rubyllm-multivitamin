# frozen_string_literal: true

# Reranking · 02 · Cali salsa plaza
#
# Teaches:
# - top_n: shrinks the response, not the work.
# - Eight flyers still go on the wire. Five come back.

require_relative "../../../support/runtime"

module CaliSalsaPlaza
  # The plaza clerk in Cali has eight salsa flyers and wants the five
  # that match tonight's sonoridad rehearsal. Voyage scores all eight
  # and returns five.
  class SalsaPlaza
    # region: array
    # focus: FLYERS
    QUERY = "Which flyers are for tonight's sonoridad rehearsal on Calle Quinta?"

    FLYERS = [
      "Sunday rumba at Parque del Perro, noon, outdoor.",
      "Sonoridad rehearsal tonight on Calle Quinta, 19:30, closed shoes.",
      "Cali salsa congress next July, ticket booth at Plaza Caicedo.",
      "Calle Quinta sonoridad call: second set at 20:15, bring the clave.",
      "Salsa aerobics at Unicentro, Tuesday mornings.",
      "Tonight's sonoridad on Calle Quinta needs two extra singers.",
      "Vallenato night in Granada, not salsa.",
      "Calle Quinta sonoridad: mute the brass after 21:00."
    ].freeze
    # endregion: array

    Result = Struct.new(:count, :documents, :model, keyword_init: true)

    def self.conduct
      configure

      # region: top-n
      # focus: top_n
      ranked = RubyLLM.rerank(QUERY, FLYERS, **Multivitamin::Models.rerank, top_n: 5)
      # endregion: top-n

      Result.new(
        # region: map
        # focus: map
        count: ranked.results.length,
        documents: ranked.results.map(&:document),
        model: ranked.model
      )
        # endregion: map
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "salsa_plaza") do
    result = CaliSalsaPlaza::SalsaPlaza.conduct
  end

  puts "count=#{result.count}"
  puts result.documents
end
