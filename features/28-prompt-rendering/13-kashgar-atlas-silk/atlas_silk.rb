# frozen_string_literal: true

# Prompt rendering · 13 · Kashgar atlas silk
#
# Teaches:
# - An Agent with no instructions macro auto-loads the conventional ERB.
# - That file can nest a path and pull a partial.
# - A follow-up ask still sees the rendered orders.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module KashgarAtlasSilk
  # region: rubyllm-agent
  # focus: RubyLLM::Agent
  class IkatClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    temperature 0.2
  end
  # endregion: rubyllm-agent

  class AtlasSilk
    BOARD = "Board: Dilber warps lot KAS-2026-1016-A2 at 11:05. When does Dilber warp?"
    FOLLOW = "Does the standing order allow mixing the warp with the weft? Answer No or Yes."

    Result = Struct.new(:opening, :follow_up, :system, :roles, keyword_init: true)

    def self.conduct
      configure
      # region: new
      # focus: IkatClerk.new
      Multivitamin::Prompts.in_root(__dir__) do
        chosen = Multivitamin::Models.chat(provider: :openai)
        options = chosen.slice(:model, :provider, :assume_model_exists)
        agent = IkatClerk.new(**options)
      # endregion: new
        # region: ask
        # focus: ask
        Multivitamin::Models.quiet_thinking(agent, provider: :openai)
        opening = agent.ask(BOARD)
        follow_up = agent.ask(FOLLOW)
        # endregion: ask
        # region: messages
        # focus: messages
        system = agent.messages.find { |message| message.role == :system }
        Result.new(
          opening: opening.content,
          follow_up: follow_up.content,
          system: system&.content,
          roles: agent.messages.map(&:role)
        )
        # endregion: messages
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "atlas_silk") do
    result = KashgarAtlasSilk::AtlasSilk.conduct
  end

  puts result.opening
  puts result.follow_up
end
