# frozen_string_literal: true

# Tokenization · 07 · Rapa Nui moai survey
#
# Teaches:
# - ask_later stages a new PDF before count_tokens; counting takes no with: keyword.
# - An immutable field sheet carries its local path and the survey question.
# - The count includes inline PDF bytes; the chat stays incomplete without generating.

require_relative "../../../support/runtime"

module RapaNuiMoaiSurvey
  FieldSheet = Data.define(:path, :question)
  module_function

  def conduct
    Multivitamin::Runtime.configure(provider: :openai)
    # region: fieldsheet-new
    # focus: FieldSheet.new
    sheet = FieldSheet.new(
      path: File.expand_path("fixtures/ahu-tongariki.pdf", __dir__),
      question: "From the Ahu Tongariki field sheet, which moai does Hina keep under observation?"
    )
    # endregion: fieldsheet-new
    # region: ask-later
    # focus: ask_later
    chat = RubyLLM.chat(model: Multivitamin::Models::OPENAI_CHAT, provider: :openai)
      .with_instructions("Read only the attached Rapa Nui conservation field sheet.")
    chat.ask_later(sheet.question, with: sheet.path)
    # endregion: ask-later
    # region: count-tokens
    # focus: count_tokens
    estimate = chat.count_tokens
    # endregion: count-tokens
    # region: attachments
    # focus: chat.messages.last.attachments
    { estimate: estimate, roles: chat.messages.map(&:role), complete: chat.complete?,
      attachments: chat.messages.last.attachments.map(&:filename) }
    # endregion: attachments
  end
end

if $PROGRAM_NAME == __FILE__
  result = Multivitamin::Cassettes.play(__dir__, "moai_survey") do
    RapaNuiMoaiSurvey.conduct
  end

  puts "input estimate=#{result.fetch(:estimate)}; awaiting generation=#{!result.fetch(:complete)}"
end
