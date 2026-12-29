# frozen_string_literal: true

# Reranking · 11 · Kampala bark cloth
#
# Teaches:
# - An empty document list still has to go through the provider.
# - Voyage answers with an error or an empty ranking. The desk records
#   whichever shape comes back.

require_relative "../../../support/runtime"

module KampalaBarkCloth
  class BarkEmpty
    QUERY = "Which bark-cloth panel is the morning dye for the Kasubi cloak?"

    Result = Struct.new(:error, :count, :empty, keyword_init: true)

    def self.conduct
      configure

      # region: rubyllm-rerank
      # focus: []
      error = nil
      count = nil
      begin
        ranked = RubyLLM.rerank(QUERY, [], **Multivitamin::Models.rerank)
        count = ranked.results.length
      # endregion: rubyllm-rerank
      # region: rescue
      # focus: rescue
      rescue RubyLLM::Error, ArgumentError => raised
        error = raised
      end
      # endregion: rescue

      # region: result-new
      # focus: Result.new
      Result.new(error: error, count: count, empty: true)
      # endregion: result-new
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "bark_empty") do
    result = KampalaBarkCloth::BarkEmpty.conduct
  end

  puts "error=#{result.error&.class} count=#{result.count.inspect}"
  puts result.error&.message
end
