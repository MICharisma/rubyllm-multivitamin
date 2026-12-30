# frozen_string_literal: true

# Instructions and history · 09 · Hobart hydrometer message roles
#
# Teaches:
# - messages.map(&:role) is the transcript the model saw.
# - After one ask the roles are system, user, assistant.
# - Each message still has its own content.

require_relative "../../../support/runtime"

module HobartHydrometerRoles
  # The still-house clerk at a family whisky warehouse in Hobart reads
  # the hydrometer round back from chat.messages, role by role, after
  # posting the glass.
  class HydrometerRoles
    INSTRUCTIONS = <<~TEXT.strip
      You are the still-house clerk at the Chen family whisky warehouse in Hobart.
      Answer in two short sentences.
      Quote the hydrometer reading exactly.
      Do not invent a proof.
    TEXT

    GLASS_QUESTION = <<~TEXT.strip
      Warehouse round at the Chen still-house, Hobart, Wednesday 14 October 2026, 08:00.
      Warehouse page: https://www.sullivanscove.com/
      Hydrometer 29.92 percent, falling.
      The glass is cracked at the seven o'clock mark.
      Cask loft 8 C, visibility down the aisle 7 metres.
      What is the hydrometer reading, and is it falling?
    TEXT

    Result = Struct.new(
      :round,
      :roles,
      :system_content,
      :user_content,
      :assistant_content,
      :assistant_role,
      keyword_init: true
    )

    def self.conduct
      configure

      chat = open_chat
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      round = chat.ask(GLASS_QUESTION)
      # endregion: ask

      # region: pattern-matching
      # focus: =>
      chat.messages => [system, user, assistant]
      # endregion: pattern-matching
      Result.new(
        round: round.content,
        # region: map
        # focus: &:role
        roles: chat.messages.map(&:role),
        system_content: system.content,
        user_content: user.content,
        # endregion: map
        # region: content
        # focus: assistant.content
        assistant_content: assistant.content,
        assistant_role: assistant.role
      )
        # endregion: content
    end

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "hydrometer_roles") do
    result = HobartHydrometerRoles::HydrometerRoles.conduct
  end

  puts "#{result.roles.join(' / ')}"
  puts
  puts result.round
end
