# frozen_string_literal: true

# Extended thinking · 07 · Agadez silver cross
#
# Teaches:
# - with_thinking(false) stores a disable intent. chat.thinking resolves
#   it and raises ArgumentError: gpt-4.1-mini has no off control.
# - There is no cassette file.

require_relative "../../../support/runtime"

module AgadezSilverCross
  class SilverCross
    Result = Struct.new(:error, :message, keyword_init: true)

    def self.conduct
      configure
      error = nil
      # region: with-thinking
      # focus: with_thinking
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      begin
        chat.with_thinking(false)
      # endregion: with-thinking
        # region: thinking
        # focus: chat.thinking
        chat.thinking
        # endregion: thinking
      # region: argumenterror
      # focus: ArgumentError
      rescue ArgumentError => raised
        error = raised
      end
      Result.new(error: error, message: error&.message)
      # endregion: argumenterror
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "silver_cross") do
    result = AgadezSilverCross::SilverCross.conduct
  end

  puts result.error.class
  puts result.message
end
