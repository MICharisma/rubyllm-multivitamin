# frozen_string_literal: true

# Agents · 02 · New Dungeness lens cabinet
#
# Teaches:
# - The tools macro registers a RubyLLM::Tool on every chat the agent builds.
# - tool_options choice: forces that tool on the first ask.
# - self.tool_name keeps a short domain name.

require_relative "../../../support/runtime"

module NewDungenessLensCabinet
  class PostedLensDrawer < RubyLLM::Tool
    description "Reads the bullseye drawer card posted in the New Dungeness lens cabinet"

    def self.tool_name
      "posted_lens_drawer"
    end

    CARD = <<~TEXT.strip
      New Dungeness lens cabinet, Wednesday 15 October 2026.
      Station notes: https://newdungenesslighthouse.com/
      Bullseye drawer: spare 4th-order panel, wrapped, marked ND-4.
    TEXT

    # region: execute
    # focus: execute
    def execute
      CARD
    end
    # endregion: execute
  end

  # region: tool-options
  # focus: tool_options
  class LensKeeper < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    tools PostedLensDrawer
    tool_options choice: PostedLensDrawer
    temperature 0.2
  # endregion: tool-options

    instructions <<~TEXT.strip
      You are the lens keeper at New Dungeness Light Station.
      Call posted_lens_drawer once.
      Answer in one short sentence and include the mark ND-4.
      Do not invent a drawer.
    TEXT
  end

  class CabinetBrief
    DRAWER_QUESTION = <<~TEXT.strip
      Gallery watch at New Dungeness, Wednesday 15 October 2026.
      Station notes: https://newdungenesslighthouse.com/
      The relief wants the bullseye drawer opened before the lamp is trimmed.
      What is in that drawer?
    TEXT

    Result = Struct.new(
      :answer,
      :roles,
      :tool_content,
      :tool_names,
      :finish,
      :cost,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: ask
      # focus: ask
      agent = open_agent
      answer = agent.ask(DRAWER_QUESTION)
      tool_message = agent.messages.find { |message| message.role == :tool }
      # endregion: ask

      # region: tools
      # focus: tools
      Result.new(
        answer: answer.content,
        roles: agent.messages.map(&:role),
        tool_content: tool_message&.content,
        tool_names: agent.tools.keys.map(&:to_s),
      # endregion: tools
        finish: answer.finish_reason,
        cost: answer.cost.total
      )
    end

    def self.open_agent
      chosen = Multivitamin::Models.chat(provider: :openai)
      kwargs = { provider: chosen[:provider] }
      kwargs[:assume_model_exists] = true if chosen[:assume_model_exists]
      agent = LensKeeper.new(model: chosen[:model], **kwargs)
      Multivitamin::Models.quiet_thinking(agent, provider: :openai)
      agent
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "lens_cabinet") do
    result = NewDungenessLensCabinet::CabinetBrief.conduct
  end

  puts result.answer
end
