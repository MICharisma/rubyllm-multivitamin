# frozen_string_literal: true

# Agents · 10 · Port Townsend slip find
#
# Teaches:
# - create! persists the slip chat and the first brief.
# - find loads that row and applies the agent at runtime.
# - find does not write a second system row. The follow-up still sees the gust.

require_relative "../../../support/runtime"
require_relative "../../../support/active_record"

module PortTownsendSlipFind
  class SlipChat < ActiveRecord::Base
    self.table_name = "port_townsend_agent_slips"
    acts_as_chat messages: :slip_turns,
                 message_class: "PortTownsendSlipFind::SlipTurn",
                 messages_foreign_key: :port_townsend_agent_slip_id
  end

  class SlipTurn < ActiveRecord::Base
    self.table_name = "port_townsend_agent_turns"
    acts_as_message chat: :slip_chat,
                    chat_class: "PortTownsendSlipFind::SlipChat",
                    chat_foreign_key: :port_townsend_agent_slip_id
  end

  # region: chat-model
  # focus: chat_model
  class SlipClerk < RubyLLM::Agent
    chat_model SlipChat
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
  # endregion: chat-model
    temperature 0.2

    instructions <<~TEXT.strip
      You are the slip clerk at the Port Townsend ferry slip.
      Answer in one short sentence from the wind board only.
      Name the 28-knot gust and the Kalakala holding.
    TEXT
  end

  class WindBoard
    WIND_QUESTION = <<~TEXT.strip
      Wind board at the Port Townsend ferry slip, Wednesday 15 October 2026.
      Terminal page: https://wsdot.wa.gov/travel/washington-state-ferries
      Southwesterly 18 knots, gusting 28. The Kalakala holds for the gust.
      What does the incoming watch post?
    TEXT

    HOLD_QUESTION = "The Kalakala asks again: does she hold for that 28-knot gust?"

    Result = Struct.new(
      :opening,
      :follow_up,
      :same_id,
      :system_count,
      :roles,
      :found_class,
      keyword_init: true
    )

    def self.conduct
      # region: create
      # focus: create!
      chosen = boot
      options = chosen.slice(:model, :provider, :assume_model_exists)
      slip = SlipClerk.create!(**options)
      # endregion: create
      # region: ask
      # focus: ask
      Multivitamin::Models.quiet_thinking(slip, provider: :openai)
      opening = slip.ask(WIND_QUESTION)
      # endregion: ask
      # region: find
      # focus: find
      found = SlipClerk.find(slip.id)
      follow_up = found.ask(HOLD_QUESTION)
      # endregion: find

      Result.new(
        opening: opening.content,
        follow_up: follow_up.content,
        same_id: found.id == slip.id,
        system_count: found.slip_turns.where(role: :system).count,
        roles: found.slip_turns.map { |turn| turn.role.to_sym },
        found_class: found.class.name
      )
    end

    def self.boot
      Multivitamin::ActiveRecordBoot.prepare!(
        chat_table: :port_townsend_agent_slips,
        message_table: :port_townsend_agent_turns,
        message_foreign_key: :port_townsend_agent_slip_id
      )
      chosen = Multivitamin::Models.chat(provider: :openai)
      Multivitamin::ActiveRecordBoot.seed_model(model_id: chosen[:model], provider: chosen[:provider])
      configure
      chosen
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "slip_find") do
    result = PortTownsendSlipFind::WindBoard.conduct
  end

  puts result.opening
  puts
  puts result.follow_up
end
