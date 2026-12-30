# frozen_string_literal: true

# Multimodal attachments · 02 · Lviv linotype label
#
# Teaches:
# - Build a RubyLLM::Attachment when the call needs resolution:.
# - :high asks the provider for the finer image detail.
# - The attachment object is what with: receives. A path is not required.

require_relative "../../../support/runtime"

module LvivMagazineLabel
  # The magazine label is small. The compositor asks for high detail so the
  # point size survives.
  class MagazineLabel
    # region: file-expand-path
    # focus: File.expand_path
    LABEL = File.expand_path("magazine-label.png", __dir__)
    # endregion: file-expand-path

    INSTRUCTIONS = <<~TEXT.strip
      You are the compositor at a Lviv linotype shop.
      Answer in one sentence from the label only.
      Include the magazine number and the point size.
      Do not invent a figure.
    TEXT

    LABEL_QUESTION = "What magazine is this, and what point size is printed for the Garamond matrices?"

    Result = Struct.new(:reading, :resolution, :finish, :input_tokens, :cost, keyword_init: true)

    def self.conduct
      configure
      # region: attachment-new
      # focus: resolution
      label = RubyLLM::Attachment.new(LABEL, resolution: :high)
      # endregion: attachment-new
      # region: ask
      # focus: ask
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      reading = chat.ask(LABEL_QUESTION, with: label)
      # endregion: ask

      # region: resolution
      # focus: label.resolution
      Result.new(
        reading: reading.content,
        resolution: label.resolution,
        finish: reading.finish_reason,
        input_tokens: reading.tokens.input,
        cost: reading.cost.total
      # endregion: resolution
      )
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
  Multivitamin::Cassettes.play(__dir__, "magazine_label") do
    result = LvivMagazineLabel::MagazineLabel.conduct
  end

  puts result.reading
end
