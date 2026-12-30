# frozen_string_literal: true

# Audio transcription · 11 · Shine Tidal tokens
#
# Teaches:
# - Transcription#tokens reads usage the way a chat message does.
# - cost.total is the priced total, or nil when the registry has no audio
#   rate and the response omits a reported cost.

require_relative "../../../support/runtime"

module ShineTidalTokens
  # The bridge tender at Shine Tidal files the Hood Canal opening tape and
  # records the token counts on the work order beside the barge name.
  class BridgeTape
    RECORDING = File.expand_path("shine-tidal-bridge.mp3", __dir__)

    Result = Struct.new(
      :text,
      :model,
      :duration,
      :input_tokens,
      :output_tokens,
      :cost_total,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: rubyllm-transcribe
      # focus: RubyLLM.transcribe
      tape = RubyLLM.transcribe(RECORDING, **Multivitamin::Models.transcribe)
      # endregion: rubyllm-transcribe

      # region: duration
      # focus: tape.duration
      Result.new(
        text: tape.text,
        model: tape.model,
        duration: tape.duration,
      # endregion: duration
        # region: cost
        # focus: tape.cost.total
        input_tokens: tape.tokens.input,
        output_tokens: tape.tokens.output,
        cost_total: tape.cost.total
      )
        # endregion: cost
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "shine_tokens") do
    result = ShineTidalTokens::BridgeTape.conduct
  end

  puts "duration #{result.duration} tokens #{result.input_tokens.inspect}/#{result.output_tokens.inspect} cost #{result.cost_total.inspect}"
  puts result.text
end
