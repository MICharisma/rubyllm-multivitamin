# frozen_string_literal: true

# Evaluations · 05 · Brno puppet-string custom evaluator
#
# Teaches:
# - evaluation :names_the_bar declares a second semantic criterion.
# - Declared criteria replace implicit correctness unless correctness is named.

require_relative "../../../support/runtime"

module BrnoPuppetString
  class StringCount < RubyLLM::Evaluation
    dataset File.expand_path("puppet_string.yml", __dir__)
    evaluator Multivitamin::Models::OPENAI_CHAT, provider: :openai
    # region: evaluation
    # focus: evaluation
    evaluation :correctness
    evaluation :names_the_bar, "The answer names Eliska as the person holding the bar."
    # endregion: evaluation

    INSTRUCTIONS = <<~TEXT.strip
      You are the string clerk at the puppet loft in Brno.
      Answer in two short sentences from the card only.
      Name 9 strings and Eliska.
    TEXT

    # region: heredoc
    # focus: card
    def perform(input)
      card = <<~TEXT.strip
        Puppet loft card, Brno, Friday 16 October 2026.
        Marionette B-7, 9 strings, bar held by Eliska.
        #{input}
      TEXT
    # endregion: heredoc
      # region: ask
      # focus: ask
      chat = self.class.open_chat
      chat.with_instructions(INSTRUCTIONS)
      chat.with_temperature(0.2)
      chat.ask(card)
    end
      # endregion: ask

    # region: run
    # focus: run
    def self.conduct
      configure
      run
    end
    # endregion: run

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

  end
end

if $PROGRAM_NAME == __FILE__
  report = nil
  Multivitamin::Cassettes.play(__dir__, "puppet_string") do
    report = BrnoPuppetString::StringCount.conduct
  end
  puts report
end
