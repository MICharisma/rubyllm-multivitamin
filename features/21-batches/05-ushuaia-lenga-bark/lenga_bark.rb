# frozen_string_literal: true

# Batches · 05 · Ushuaia lenga-bark embed_later
#
# Teaches:
# - RubyLLM.embed_later stages a text without contacting the provider.
# - RubyLLM.batch accepts embedding requests. results stay nil until complete.

require_relative "../../../support/runtime"

module UshuaiaLengaBark
  class BarkBatch
    NORTH = "Ushuaia lenga yard, north stack, 14 bark bundles, clerk Malen."
    SOUTH = "Ushuaia lenga yard, south stack, 11 bark bundles, kettle at 09:05."

    Result = Struct.new(:batch_id, :status, :request_count, :results, :complete, keyword_init: true)

    def self.conduct
      configure
      # region: hash
      # focus: settings
      settings = { model: Multivitamin::Models::OPENAI_EMBEDDING, provider: :openai }
      # endregion: hash
      # region: embed-later
      # focus: embed_later
      requests = [NORTH, SOUTH].map { |bark| RubyLLM.embed_later(bark, **settings) }
      # endregion: embed-later
      # region: rubyllm-batch
      # focus: RubyLLM.batch
      batch = RubyLLM.batch(requests)
      # endregion: rubyllm-batch
      Result.new(
        # region: results
        # focus: batch.results
        batch_id: batch.id,
        status: batch.status,
        request_count: batch.requests.size,
        results: batch.results,
        complete: batch.complete?
        # endregion: results
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "lenga_bark") do
    result = UshuaiaLengaBark::BarkBatch.conduct
  end
  puts "id=#{result.batch_id} requests=#{result.request_count} complete=#{result.complete}"
end
