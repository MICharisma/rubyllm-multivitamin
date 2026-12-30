# frozen_string_literal: true

# Extended thinking · 01 · Rovaniemi duodji knife
#
# Teaches:
# - with_thinking with no options uses the model's registered controls.
# - On Nemotron that is a toggle: the wire sends reasoning.enabled true.
# - thinking.text is the spoken reasoning, not the brief.

require_relative "../../../support/runtime"

module RovaniemiDuodjiKnife
  class DuodjiKnife
    INSTRUCTIONS = <<~TEXT.strip
      You are the duodji clerk in Rovaniemi.
      Answer in one short sentence from the board only.
      The sentence must include the name Aila and the time 08:00.
      Do not replace Aila with a pronoun.
    TEXT

    BOARD = "Board: Aila hones knife ROV-2026-1016-D3 at 08:00. When does Aila hone?"

    Result = Struct.new(
      :brief,
      :thinking_text,
      :enabled,
      :roles,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: with-thinking
      # focus: with_thinking
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openrouter))
      chat.with_thinking
      # endregion: with-thinking
      # region: ask
      # focus: ask
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      brief = chat.ask(BOARD)
      # endregion: ask
      Result.new(
        # region: thinking
        # focus: brief.thinking&.text
        brief: brief.content,
        thinking_text: brief.thinking&.text,
        enabled: chat.thinking,
        roles: chat.messages.map(&:role)
      )
        # endregion: thinking
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openrouter, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "duodji") do
    result = RovaniemiDuodjiKnife::DuodjiKnife.conduct
  end

  puts result.brief
  puts "thinking=#{result.thinking_text.to_s.bytesize} enabled=#{result.enabled.inspect}"
end
