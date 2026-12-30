# frozen_string_literal: true

# Prompt rendering · 08 · Mbarara ankole hide
#
# Teaches:
# - instructions { prompt("instructions") } requires the conventional file.
# - Agent.new raises PromptNotFoundError when that file is absent.
# - There is no cassette file.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module MbararaAnkoleHide
  class HideClerk < RubyLLM::Agent
    model Multivitamin::Models::OPENAI_CHAT, provider: :openai
    instructions { prompt("instructions") }
  end

  class AnkoleHide
    Result = Struct.new(:error, :message, keyword_init: true)

    def self.conduct
      configure
      error = nil
      Multivitamin::Prompts.in_root(__dir__) do
        begin
          chosen = Multivitamin::Models.chat(provider: :openai)
          options = chosen.slice(:model, :provider, :assume_model_exists)
          HideClerk.new(**options)
        rescue RubyLLM::PromptNotFoundError => raised
          error = raised
        end
      end
      Result.new(error: error, message: error&.message)
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "ankole_hide") do
    result = MbararaAnkoleHide::AnkoleHide.conduct
  end

  puts result.error.class
  puts result.message
end
