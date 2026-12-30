# frozen_string_literal: true

# Batches · 13 · Vientiane pha-nung desk capstone
#
# Teaches:
# - A desk can stage two chats, submit, find, and refresh once.
# - statuses is empty until results arrive; messages keeps one slot per chat.

require_relative "../../../support/runtime"

module VientianePhaNung
  class NungDesk
    INSTRUCTIONS = <<~TEXT.strip
      You are the cloth clerk at the pha nung loft in Vientiane.
      Answer in one short sentence from the card only.
      Name 19 lengths and Khamla.
    TEXT

    COUNT = <<~TEXT.strip
      Vientiane pha nung loft card, Friday 16 October 2026.
      19 lengths on the east beam. Khamla folds the next hem.
      How many lengths sit on the beam?
    TEXT

    FOLD = <<~TEXT.strip
      Vientiane pha nung loft card, Friday 16 October 2026.
      Khamla folds the next hem at 15:10.
      Who folds the next hem?
    TEXT

    Result = Struct.new(
      :submitted_id,
      :found_id,
      :status,
      :complete,
      :message_slots,
      :statuses,
      keyword_init: true
    )

    def self.conduct
      configure
      # region: transform-values
      # focus: transform_values
      pending = { count: COUNT, fold: FOLD }.transform_values do |card|
        open_chat.with_instructions(INSTRUCTIONS).with_temperature(0.2).ask_later(card)
      end
      # endregion: transform-values
      # region: rubyllm-batch
      # focus: RubyLLM.batch
      submitted = RubyLLM.batch(pending.values)
      # endregion: rubyllm-batch
      # region: batch-find
      # focus: Batch.find
      found = RubyLLM::Batch.find(submitted.id, provider: :openai)
      # endregion: batch-find
      # region: refresh
      # focus: refresh
      submitted.refresh
      slots = submitted.messages
      # endregion: refresh
      Result.new(
        # region: statuses
        # focus: submitted.statuses
        submitted_id: submitted.id,
        found_id: found.id,
        status: submitted.status,
        complete: submitted.complete?,
        message_slots: slots.size,
        statuses: submitted.statuses
      )
        # endregion: statuses
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)

    def self.open_chat(model: nil)
      kwargs = Multivitamin::Models.chat(provider: :openai)
      kwargs = kwargs.merge(model: model) if model
      chat = RubyLLM.chat(**kwargs)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "pha_nung") do
    result = VientianePhaNung::NungDesk.conduct
  end
  puts "id=#{result.found_id} status=#{result.status} slots=#{result.message_slots}"
end
