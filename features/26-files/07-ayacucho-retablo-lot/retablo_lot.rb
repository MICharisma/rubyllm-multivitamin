# frozen_string_literal: true

# Files · 07 · Ayacucho retablo lot
#
# Teaches:
# - One upload serves two asks. The second with: is the same UploadedFile.
# - Anthropic reuse needs a key this catalog does not have.
# - The cassette is Files once, then two Responses.

require_relative "../../../support/runtime"

module AyacuchoRetabloLot
  class RetabloLot
    LOT = File.expand_path("retablo-lot.pdf", __dir__)

    INSTRUCTIONS = <<~TEXT.strip
      You are the retablo clerk in Ayacucho.
      Answer in one short sentence from the lot card only.
      Name Rosa and AYC-2026-1016-R5.
    TEXT

    BOX_QUESTION = "How many boxes are on the lot card? Reply with the number only."
    TIME_QUESTION = "When does Rosa pack? Reply with the clock only."

    Result = Struct.new(:file_id, :boxes, :clock, :roles, keyword_init: true)

    def self.conduct
      configure

      # region: upload
      # focus: upload
      file = RubyLLM.upload(LOT, provider: :openai, purpose: "user_data")
      # endregion: upload
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      # region: ask
      # focus: with:
      boxes = chat.ask(BOX_QUESTION, with: file)
      # endregion: ask
      # region: ask-3
      # focus: with:
      clock = chat.ask(TIME_QUESTION, with: file)
      # endregion: ask-3

      Result.new(
        # region: roles
        # focus: chat.messages.map(&:role)
        file_id: file.id,
        boxes: boxes.content,
        clock: clock.content,
        roles: chat.messages.map(&:role)
      )
        # endregion: roles
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "retablo_lot") do
    result = AyacuchoRetabloLot::RetabloLot.conduct
  end

  puts result.file_id
  puts result.boxes
  puts result.clock
end
