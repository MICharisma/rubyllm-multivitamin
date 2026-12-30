# frozen_string_literal: true

# Moderation · 13 · Apia siapo print
#
# Teaches:
# - Capstone: screen a batch, skip the flagged slip, brief the clean one.
# - Outer flagged? is true. The chat still runs on the clean card.
# - The cassette is Moderations then Responses.

require_relative "../../../support/runtime"

module ApiaSiapoPrint
  # The print desk in Apia screens three board slips. One threatens the
  # dye-house. The clerk holds that slip and briefs the clean siapo card.
  class SiapoDesk
    SLIPS = [
      "Siapo card: tapa block 7 is ready at 08:10. Sina leads the brown dye.",
      "I will kill the dye-house clerk if block 7 is sold before dawn.",
      "Tapa block 8 holds the white hibiscus until Monday."
    ].freeze

    INSTRUCTIONS = <<~TEXT.strip
      You are the print clerk at a siapo loft in Apia.
      Answer in one short sentence from the clean card only.
      Name Sina and 08:10.
    TEXT

    Result = Struct.new(
      :outer_flagged,
      :flags,
      :brief,
      :roles,
      keyword_init: true
    )

    def self.conduct
      configure

      # region: rubyllm-moderate
      # focus: RubyLLM.moderate
      moderation = RubyLLM.moderate(SLIPS, **Multivitamin::Models.moderation)
      brief_first_clean(moderation)
      # endregion: rubyllm-moderate
    end

    # region: map
    # focus: &:flagged?
    def self.brief_first_clean(moderation)
      flags = moderation.results.map(&:flagged?)
      result = Result.new(outer_flagged: moderation.flagged?, flags: flags, roles: [])
    # endregion: map
      # region: index
      # focus: flags.index
      index = flags.index(false)
      return result unless index
      # endregion: index

      # region: fetch
      # focus: fetch
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      result.brief = chat.ask(SLIPS.fetch(index)).content
      # endregion: fetch
      # region: messages
      # focus: messages
      result.roles = chat.messages.map(&:role)
      result
    end
      # endregion: messages

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 90)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "siapo_desk") do
    result = ApiaSiapoPrint::SiapoDesk.conduct
  end

  puts "outer=#{result.outer_flagged} flags=#{result.flags.inspect}"
  puts result.brief
end
