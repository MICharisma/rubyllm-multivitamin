# frozen_string_literal: true

# Batches · 09 · Chisinau sunflower-press one-model rule
#
# Teaches:
# - OpenAI batch requests must use one model per submission.
# - Mixing gpt-4.1-mini and gpt-4o-mini raises before the upload.

require_relative "../../../support/runtime"

module ChisinauSunflowerPress
  class PressModels
    Result = Struct.new(:error_class, :message, keyword_init: true)

    def self.conduct
      configure
      # region: ask-later
      # focus: ask_later
      first = open_chat(model: Multivitamin::Models::OPENAI_CHAT)
      first.with_instructions("Name 30 presses and Ion.")
      first.ask_later("Chisinau sunflower loft. How many presses on the east line?")
      # endregion: ask-later
      # region: ask-later-2
      # focus: ask_later
      second = open_chat(model: Multivitamin::Models::OPENAI_CHAT_SWITCH)
      second.with_instructions("Name 30 presses and Ion.")
      second.ask_later("Chisinau sunflower loft. Who holds the hopper?")
      # endregion: ask-later-2
      # region: rescue
      # focus: rescue
      RubyLLM.batch([first, second])
    rescue RubyLLM::Error => error
      Result.new(error_class: error.class.name, message: error.message)
    end
      # endregion: rescue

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
  result = ChisinauSunflowerPress::PressModels.conduct
  puts "#{result.error_class}: #{result.message}"
end
