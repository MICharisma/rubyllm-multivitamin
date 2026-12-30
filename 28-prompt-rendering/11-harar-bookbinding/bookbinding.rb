# frozen_string_literal: true

# Prompt rendering · 11 · Harar bookbinding
#
# Teaches:
# - instructions display_name: -> { } passes locals to the conventional prompt.
# - The lambda is evaluated when the agent is built.
# - The ERB file is app/prompts/<agent>/instructions.txt.erb.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module HararBookbinding
  class BinderyClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    temperature 0.2
    instructions display_name: -> { "Zahra" }
  end

  class Bookbinding
    BOARD = "Board: Zahra sews quire HAR-2026-1016-Q4 at 08:50. When does Zahra sew?"

    Result = Struct.new(:brief, :system, :agent_class, keyword_init: true)

    def self.conduct
      configure
      Multivitamin::Prompts.in_root(__dir__) do
        chosen = Multivitamin::Models.chat(provider: :openai)
        options = chosen.slice(:model, :provider, :assume_model_exists)
        agent = BinderyClerk.new(**options)
        Multivitamin::Models.quiet_thinking(agent, provider: :openai)
        brief = agent.ask(BOARD)
        system = agent.messages.find { |message| message.role == :system }
        Result.new(
          brief: brief.content,
          system: system&.content,
          agent_class: agent.class.name
        )
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "bookbinding") do
    result = HararBookbinding::Bookbinding.conduct
  end

  puts result.brief
end
