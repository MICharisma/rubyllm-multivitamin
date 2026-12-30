# frozen_string_literal: true

# Batches · 02 · Plovdiv rose-attar Batch.find
#
# Teaches:
# - Persist batch.id, then Batch.find(id, provider:) from another process.
# - The found batch carries the same id and a fresh status.

require_relative "../../../support/runtime"

module PlovdivRoseAttar
  class AttarBatch
    INSTRUCTIONS = <<~TEXT.strip
      You are the attar clerk at the rose loft in Plovdiv.
      Answer in one short sentence from the card only.
      Name 22 flasks and Nevena.
    TEXT

    CARD = <<~TEXT.strip
      Plovdiv rose-attar card, Friday 16 October 2026.
      22 flasks on the north shelf. Nevena corks the next flask.
      How many flasks, and who corks the next one?
    TEXT

    Result = Struct.new(:submitted_id, :found_id, :found_status, :same_id, keyword_init: true)

    def self.conduct
      configure
      # region: ask-later
      # focus: ask_later
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask_later(CARD)
      # endregion: ask-later
      # region: rubyllm-batch
      # focus: RubyLLM.batch
      submitted = RubyLLM.batch([chat])
      # endregion: rubyllm-batch
      # region: batch-find
      # focus: Batch.find
      found = RubyLLM::Batch.find(submitted.id, provider: :openai)
      # endregion: batch-find
      Result.new(
        # region: status
        # focus: found.status
        submitted_id: submitted.id,
        found_id: found.id,
        found_status: found.status,
        same_id: submitted.id == found.id
      )
        # endregion: status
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
  Multivitamin::Cassettes.play(__dir__, "rose_attar") do
    result = PlovdivRoseAttar::AttarBatch.conduct
  end
  puts "submitted=#{result.submitted_id} found=#{result.found_id} status=#{result.found_status}"
end
