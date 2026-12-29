# frozen_string_literal: true

# Batches · 11 · Ohrid pearl-nacre poll job
#
# Teaches:
# - refresh re-fetches status. It does not loop by itself.
# - A job that polls should call refresh once per tick.

require_relative "../../../support/runtime"

module OhridPearlNacre
  class NacreJob
    INSTRUCTIONS = <<~TEXT.strip
      You are the nacre clerk at the pearl loft in Ohrid.
      Answer in one short sentence from the card only.
      Name 21 blanks and Zlata.
    TEXT

    CARD = <<~TEXT.strip
      Ohrid pearl loft card, Friday 16 October 2026.
      21 nacre blanks on the west tray. Zlata cuts the next disc.
      How many blanks, and who cuts the disc?
    TEXT

    Result = Struct.new(:before, :after, :complete, :id, keyword_init: true)

    def self.conduct
      configure
      # region: ask-later
      # focus: ask_later
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask_later(CARD)
      # endregion: ask-later
      # region: status
      # focus: status
      batch = RubyLLM.batch([chat])
      before = batch.status
      # endregion: status
      # region: refresh
      # focus: refresh
      batch.refresh
      Result.new(before: before, after: batch.status, complete: batch.complete?, id: batch.id)
      # endregion: refresh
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
  Multivitamin::Cassettes.play(__dir__, "pearl_nacre") do
    result = OhridPearlNacre::NacreJob.conduct
  end
  puts "before=#{result.before} after=#{result.after} complete=#{result.complete}"
end
