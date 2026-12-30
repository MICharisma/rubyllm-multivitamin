# frozen_string_literal: true

# Prompt rendering · 02 · Bandung batik stamp
#
# Teaches:
# - render_prompt raises PromptNotFoundError when the .txt.erb is absent.
# - PromptNotFoundError inherits StandardError, not RubyLLM::Error.
# - There is no cassette file.

require_relative "../../../support/runtime"
require_relative "../../../support/prompts"

module BandungBatikStamp
  class BatikStamp
    Result = Struct.new(:error, :message, :superclass, :caught_as_provider, keyword_init: true)

    def self.conduct
      configure
      error = nil
      caught_as_provider = false
      # region: render-prompt
      # focus: render_prompt
      Multivitamin::Prompts.in_root(__dir__) do
        begin
          RubyLLM.render_prompt("batik/missing_canting")
      # endregion: render-prompt
        # region: rubyllm-error
        # focus: RubyLLM::Error
        rescue RubyLLM::Error
          caught_as_provider = true
        # endregion: rubyllm-error
        # region: promptnotfounderror
        # focus: PromptNotFoundError
        rescue RubyLLM::PromptNotFoundError => raised
          error = raised
        end
      end
        # endregion: promptnotfounderror
      Result.new(
        # region: superclass
        # focus: error&.class&.superclass&.name
        error: error,
        message: error&.message,
        superclass: error&.class&.superclass&.name,
        # endregion: superclass
        caught_as_provider: caught_as_provider
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai)

  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "batik_stamp") do
    result = BandungBatikStamp::BatikStamp.conduct
  end

  puts result.error.class
  puts result.message
end
