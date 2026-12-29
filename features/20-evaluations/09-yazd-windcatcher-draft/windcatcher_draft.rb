# frozen_string_literal: true

# Evaluations · 09 · Yazd windcatcher JSON report tokens
#
# Teaches:
# - report.save writes tokens and cost beside the trial verdicts.
# - report.tokens sums the clerk and the grader.

require "json"
require "tmpdir"
require_relative "../../../support/runtime"

module YazdWindcatcherDraft
  class DraftWindow < RubyLLM::Evaluation
    dataset File.expand_path("windcatcher_draft.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai

    INSTRUCTIONS = <<~TEXT.strip
      You are the draft clerk at a windcatcher house in Yazd.
      Answer in one short sentence from the card only.
      Name 10:20 and Shirin.
    TEXT

    # region: heredoc
    # focus: card
    def perform(input)
      card = <<~TEXT.strip
        Yazd north-windcatcher card, Friday 16 October 2026.
        Draw at 10:20. Shirin opens the vent.
        #{input}
      TEXT
    # endregion: heredoc
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(card)
    end

    Result = Struct.new(:report, :path, :saved, keyword_init: true)

    def self.conduct
      configure
      # region: save
      # focus: save
      report = run
      path = File.join(Dir.mktmpdir("yazd-draft-"), "windcatcher.json")
      report.save(path)
      # endregion: save
      # region: json-parse
      # focus: JSON.parse
      Result.new(report: report, path: path, saved: JSON.parse(File.read(path)))
      # endregion: json-parse
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "windcatcher_draft") do
    result = YazdWindcatcherDraft::DraftWindow.conduct
  end
  puts result.report
  puts "tokens=#{result.report.tokens.input} saved=#{result.path}"
end
