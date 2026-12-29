# frozen_string_literal: true

# Multimodal attachments · 08 · Riga schoolyard glass
#
# Teaches:
# - One ask can mix an image and a text file.
# - A text file is a text part wrapped as a file element, not an image.
# - The reply has to use the photograph and the written round.

require_relative "../../../support/runtime"

module RigaSchoolyardRound
  # The glass in the photograph is 08:00. The written round still has 06:00.
  class SchoolyardRound
    # region: file-expand-path
    # focus: File.expand_path
    GLASS = File.expand_path("schoolyard-glass.png", __dir__)
    ROUND = File.expand_path("schoolyard-round.txt", __dir__)
    # endregion: file-expand-path

    # region: heredoc
    # focus: <<~TEXT
    INSTRUCTIONS = <<~TEXT.strip
      You are the science teacher on the Riga schoolyard round.
      Use both attachments.
      The photograph is the glass at 08:00. The text file is the written round.
      Answer in one sentence.
      Include the 08:00 reading, the 06:00 reading, and the wind.
      Do not invent a figure.
    TEXT
    # endregion: heredoc

    ROUND_QUESTION = "What does the glass read now, what did it read at 06:00, and what is the wind?"

    Result = Struct.new(:round, :finish, :input_tokens, :cost, keyword_init: true)

    def self.conduct
      configure
      chat = open_chat
      # region: ask
      # focus: [GLASS
      chat.with_instructions(INSTRUCTIONS)
      round = chat.ask(ROUND_QUESTION, with: [GLASS, ROUND])
      # endregion: ask

      # region: message-content
      # focus: round.content
      Result.new(
        round: round.content,
        finish: round.finish_reason,
        input_tokens: round.tokens.input,
        cost: round.cost.total
      )
      # endregion: message-content
    end

    def self.open_chat
      chat = RubyLLM.chat(model: Multivitamin::Models::OPENAI_CHAT, provider: :openai)
      chat.with_temperature(0)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "schoolyard_round") do
    result = RigaSchoolyardRound::SchoolyardRound.conduct
  end

  puts result.round
end
