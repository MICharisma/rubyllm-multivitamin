# frozen_string_literal: true

# OpenTelemetry · 08 · Angkor Wat causeway trials
#
# Teaches:
# - Evaluation trials create workflows without a manual workflow wrapper.
# - A YAML dataset supplies structured inputs; case/in destructures the inspection.
# - evaluator false retains Ruby assertions and avoids a second model grader.

require "json"
require_relative "../../../support/tracing"

module AngkorWatCausewayTrials
  # region: dataset
  # focus: dataset
  class CausewayInspection < RubyLLM::Evaluation
    dataset File.expand_path("causeway_cards.yml", __dir__)
    evaluator false
  # endregion: dataset

    # region: transform-keys
    # focus: transform_keys
    def perform(card)
      case card.transform_keys(&:to_sym)
      in { section:, keeper:, reopen: }
        RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
          .with_instructions("Brief the Angkor Wat causeway from the posted card only. Repeat the keeper and reopening time.")
          .ask("#{section} causeway: #{keeper} replaces the loose stone; reopen at #{reopen}. Brief the relief.")
      end
    # endregion: transform-keys
    end

    # region: assert-includes
    # focus: assert_includes
    def assertions
      assert_includes output.to_s, input.fetch("keeper")
      assert_includes output.to_s, input.fetch("reopen")
    end
    # endregion: assert-includes

    # region: tracing-capture
    # focus: Tracing.capture
    def self.conduct
      Multivitamin::Runtime.configure(provider: :openai)
      Multivitamin::Tracing.capture { run }
    end
    # endregion: tracing-capture
  end
end

if $PROGRAM_NAME == __FILE__
  capture = Multivitamin::Cassettes.play(__dir__, "causeway_trials") do
    AngkorWatCausewayTrials::CausewayInspection.conduct
  end
  puts capture.value.inspect
  puts capture.spans.map(&:name)
end
