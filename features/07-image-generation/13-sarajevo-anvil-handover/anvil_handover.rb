# frozen_string_literal: true

# Image generation · 13 · Sarajevo anvil handover
#
# Teaches:
# - paint, then save, then chat.ask with: the saved path.
# - The generated plate is the user attachment on the next turn.
# - A 1x1 PNG stand-in replaces the saved bytes before ask so the
#   cassette stays small. Replay and live send the same attachment.

require "tmpdir"
require_relative "../../../support/runtime"

module SarajevoAnvilHandover
  # The outgoing smith on Kazandžiluk paints the anvil table, files
  # the plate, and asks the relief whether the plate is in hand.
  class AnvilHandover
    PAINT_PROMPT = <<~TEXT.strip
      Anvil table at a Kazandziluk coppersmith, Sarajevo, with raising hammer,
      dzezva pattern DZ-41, and the annealing-pan board in the margin.
      Lamp over the table. Documentary. No people.
    TEXT

    INSTRUCTIONS = <<~TEXT.strip
      You are the relief smith at the Kazandziluk coppersmith.
      You have been handed a painted plate of the anvil table.
      Answer in one short sentence.
      Name Kazandziluk.
      Say whether you have the plate.
      Do not invent a hammer weight.
    TEXT

    QUESTION = "Confirm you have the painted anvil-table plate and name the street."

    Result = Struct.new(:paint_model, :saved_path, :answer, :roles, keyword_init: true)

    def self.conduct
      configure

      # region: save
      # focus: save
      image = RubyLLM.paint(PAINT_PROMPT, **Multivitamin::Models.image_paint)
      path = File.join(Dir.mktmpdir("sarajevo-anvil-"), "anvil_table.png")
      image.save(path)
      # endregion: save
      # region: file-binwrite
      # focus: File.binwrite
      # Live bytes are megabytes of PNG. The stand-in keeps the chat request
      # small and identical on replay, after the cassette has shrunk b64_json.
      File.binwrite(path, Multivitamin::Cassettes::TINY_PNG)
      # endregion: file-binwrite

      # region: ask
      # focus: with:
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      answer = chat.ask(QUESTION, with: path)
      # endregion: ask

      # region: message-content
      # focus: answer.content
      Result.new(
        paint_model: image.model,
        saved_path: path,
        answer: answer.content,
        roles: chat.messages.map(&:role)
      )
      # endregion: message-content
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "anvil_handover") do
    result = SarajevoAnvilHandover::AnvilHandover.conduct
  end

  puts result.answer
end
