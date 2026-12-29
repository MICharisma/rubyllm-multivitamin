# frozen_string_literal: true

# Tokenization · 08 · Valparaíso funicular dispatch
#
# Teaches:
# - Tokenize extracts only a staged bulletin's plain text, excluding the chat's instructions.
# - A refinement cleans posted lines without changing String globally.
# - Lazy lines and numbered block parameters build the dispatch bulletin.

require_relative "../../../support/runtime"

module ValparaisoFunicularDispatch
  # region: refine
  # focus: refine
  module PostedLines
    refine String do
      def dispatch_lines = each_line.lazy.map(&:strip).reject(&:empty?)
    end
  # endregion: refine
  end
  using PostedLines

  BOARD = <<~TEXT
    Ascensor El Peral: Camila opens gate VAP-2 at 09:10.

    Ascensor Reina Victoria: Tomás holds cabin VAP-7 for inspection.
  TEXT
  module_function

  def conduct
    # region: map
    # focus: map
    context = RubyLLM.context { |config| Multivitamin::Runtime.apply(config, provider: :xai) }
    bulletin = BOARD.dispatch_lines.map { "Dispatch: #{_1}" }.to_a.join("\n")
    # endregion: map
    # region: ask-later
    # focus: ask_later
    chat = context.chat(model: Multivitamin::Models::XAI_TOKENIZER, provider: :xai)
      .with_instructions("You are the Valparaíso funicular dispatcher. Name only the cabin that must wait.")
    chat.ask_later(bulletin)
    # endregion: ask-later
    # region: tokenize
    # focus: tokenize
    tokens = context.tokenize(chat.messages.last.content,
      model: Multivitamin::Models::XAI_TOKENIZER, provider: :xai)
    # endregion: tokenize
    # region: count
    # focus: count
    { plain: tokens.count, model: tokens.model, complete: chat.complete?,
      roles: chat.messages.map(&:role), bulletin: bulletin }
    # endregion: count
  end
end

if $PROGRAM_NAME == __FILE__
  result = Multivitamin::Cassettes.play(__dir__, "funicular_dispatch") do
    ValparaisoFunicularDispatch.conduct
  end

  puts "plain bulletin=#{result.fetch(:plain)} on #{result.fetch(:model)}; chat awaits generation=#{!result.fetch(:complete)}"
end
