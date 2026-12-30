# frozen_string_literal: true

# Prompt rendering · 07 · Yogyakarta wayang kulit
#
# Teaches:
# - An Agent with no conventional prompt and no instructions macro
#   starts without a system turn.
# - The first message is the dalang's question.
# - The missing file is not an error.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module YogyakartaWayangKulit
  # region: rubyllm-agent
  # focus: RubyLLM::Agent
  class PuppetClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    temperature 0.2
  end
  # endregion: rubyllm-agent

  class WayangKulit
    BOARD = "Board: Wayan cues figure YGY-2026-1016-W1 at 19:30. When does Wayan cue? One short sentence."

    Result = Struct.new(:brief, :roles, :first_role, :agent_class, keyword_init: true)

    def self.conduct
      configure
      # region: new
      # focus: PuppetClerk.new
      Multivitamin::Prompts.in_root(__dir__) do
        chosen = Multivitamin::Models.chat(provider: :openai)
        options = chosen.slice(:model, :provider, :assume_model_exists)
        agent = PuppetClerk.new(**options)
      # endregion: new
        # region: ask
        # focus: ask
        Multivitamin::Models.quiet_thinking(agent, provider: :openai)
        brief = agent.ask(BOARD)
        # endregion: ask
        Result.new(
          # region: first
          # focus: agent.messages.first.role
          brief: brief.content,
          roles: agent.messages.map(&:role),
          first_role: agent.messages.first.role,
          agent_class: agent.class.name
          # endregion: first
        )
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "wayang_kulit") do
    result = YogyakartaWayangKulit::WayangKulit.conduct
  end

  puts result.brief
  puts result.roles.inspect
end
