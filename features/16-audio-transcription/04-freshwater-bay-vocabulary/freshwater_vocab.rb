# frozen_string_literal: true

# Audio transcription · 04 · Freshwater Bay vocabulary prompt
#
# Teaches:
# - prompt: sends station vocabulary on the transcription request.
# - The hint is for names the tape already speaks: Dungeness, kelp ledge,
#   MLLW, Fresnel.

require_relative "../../../support/runtime"

module FreshwaterBayVocabulary
  # The mate at Freshwater Bay files a Dungeness Spit kelp-ledge tape.
  # The prompt lists the spellings the chart desk already uses.
  class VocabularyPrompt
    # region: vocabulary
    # focus: VOCABULARY
    RECORDING = File.expand_path("freshwater-bay-vocab.mp3", __dir__)
    VOCABULARY = "Dungeness Spit, kelp ledge, MLLW, Fresnel."
    # endregion: vocabulary

    Result = Struct.new(:text, :prompt, :model, keyword_init: true)

    def self.conduct
      configure
      # region: prompt
      # focus: prompt
      tape = RubyLLM.transcribe(
        RECORDING,
        **Multivitamin::Models.transcribe,
        prompt: VOCABULARY
      )
      # endregion: prompt

      # region: transcription-text
      # focus: tape.text
      Result.new(text: tape.text, prompt: VOCABULARY, model: tape.model)
      # endregion: transcription-text
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "freshwater_vocab") do
    result = FreshwaterBayVocabulary::VocabularyPrompt.conduct
  end

  puts result.model
  puts result.text
end
