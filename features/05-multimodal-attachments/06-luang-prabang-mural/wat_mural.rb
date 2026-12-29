# frozen_string_literal: true

# Multimodal attachments · 06 · Luang Prabang mural
#
# Teaches:
# - with: takes an array of images in one ask.
# - Each image becomes its own input_image part, in that order.
# - The reply has to use both photographs, not only the first.

require_relative "../../../support/runtime"

module LuangPrabangWatMural
  # The painter looks at the west wall, then at the cracked panel.
  class WatMural
    # region: file-expand-path
    # focus: File.expand_path
    WALL = File.expand_path("mural-wall.png", __dir__)
    PANEL = File.expand_path("panel-five.png", __dir__)
    # endregion: file-expand-path

    INSTRUCTIONS = <<~TEXT.strip
      You are the mural painter at Wat Xieng Thong in Luang Prabang.
      The first photograph is the west wall.
      The second photograph is the close-up of one panel.
      Answer in one sentence.
      Include the panel count and the number of the cracked panel.
      Do not invent a figure.
    TEXT

    MURAL_QUESTION = "How many panels are on the wall, and which panel must the painter not gild?"

    Result = Struct.new(:report, :finish, :input_tokens, :cost, keyword_init: true)

    def self.conduct
      configure
      chat = open_chat
      # region: ask
      # focus: [WALL
      chat.with_instructions(INSTRUCTIONS)
      report = chat.ask(MURAL_QUESTION, with: [WALL, PANEL])
      # endregion: ask

      # region: message-content
      # focus: report.content
      Result.new(
        report: report.content,
        finish: report.finish_reason,
        input_tokens: report.tokens.input,
        cost: report.cost.total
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
  Multivitamin::Cassettes.play(__dir__, "wat_mural") do
    result = LuangPrabangWatMural::WatMural.conduct
  end

  puts result.report
end
