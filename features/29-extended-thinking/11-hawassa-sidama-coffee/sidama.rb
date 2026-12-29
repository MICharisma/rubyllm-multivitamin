# frozen_string_literal: true

# Extended thinking · 11 · Hawassa sidama coffee
#
# Teaches:
# - An Agent thinking macro maps onto Chat#with_thinking.
# - display: :summarized and effort: :medium ride on the class.
# - Agent.new.ask runs that configuration.

require_relative "../../../support/runtime"

module HawassaSidamaCoffee
  # region: thinking
  # focus: thinking
  class MillClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_REASONING, provider: :openai
    thinking effort: :medium, display: :summarized
  # endregion: thinking
    instructions <<~TEXT.strip
      You are the sidama clerk in Hawassa.
      Answer in one short sentence from the board only.
      The sentence must include the name Tigist and the time 06:20.
      Do not replace Tigist with a pronoun.
    TEXT
  end

  class SidamaCoffee
    BOARD = "Board: Tigist pulps lot HAW-2026-1016-C3 at 06:20. When does Tigist pulp?"

    Result = Struct.new(:brief, :thinking_text, :agent_class, keyword_init: true)

    def self.conduct
      configure
      # region: ask
      # focus: ask
      agent = MillClerk.new
      brief = agent.ask(BOARD)
      # endregion: ask
      Result.new(
        # region: content
        # focus: content
        brief: brief.content,
        thinking_text: brief.thinking&.text,
        agent_class: agent.class.name
      )
        # endregion: content
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "sidama") do
    result = HawassaSidamaCoffee::SidamaCoffee.conduct
  end

  puts result.brief
end
