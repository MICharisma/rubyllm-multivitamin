# frozen_string_literal: true

# Provider tools and citations · 10 · Double Bluff citations off
#
# Teaches:
# - with_citations then with_citations(false) clears the document flag.
# - nil is ArgumentError. The flag is only true or false.
# - Web search citations still arrive. They do not use that flag.

require_relative "../../../support/runtime"

module DoubleBluffCitationsOff
  # The clerk at Double Bluff, on the southwest shore of Whidbey, turns
  # document citations off, then still has to hail NOAA. Search citations
  # land anyway.
  class CitationsOff
    INSTRUCTIONS = <<~TEXT.strip
      You are the tide clerk at Double Bluff.
      Call web search. Answer in two short sentences.
      Begin the answer with: At Double Bluff, Alden copies this gauge.
      Include a markdown link to the NOAA page you used.
      Do not invent a station id.
    TEXT

    QUESTION = <<~TEXT.strip
      Thursday 15 October 2026, Double Bluff.
      Search NOAA Tides and Currents for station 9444900, the Port Townsend
      gauge Double Bluff copies.
      Station page: https://tidesandcurrents.noaa.gov/stationhome.html?id=9444900
      Which page names that gauge?
    TEXT

    Result = Struct.new(
      :nil_error,
      :citations_flag,
      :brief,
      :citation_urls,
      :call_types,
      :cost,
      keyword_init: true
    )

    def self.conduct
      configure
      chat = open_chat
      chat.with_instructions(INSTRUCTIONS)
      # region: with-citations
      # focus: with_citations
      chat.with_citations
      # endregion: with-citations
      # region: argumenterror
      # focus: ArgumentError
      nil_error = nil
      begin
        chat.with_citations(nil)
      rescue ArgumentError => raised
        nil_error = raised
      end
      # endregion: argumenterror
      # region: with-citations-3
      # focus: false
      chat.with_citations(false)
      # endregion: with-citations-3
      # region: with-provider-tools
      # focus: with_provider_tools
      chat.with_provider_tools(:web_search)
      brief = chat.ask(QUESTION)
      # endregion: with-provider-tools

      Result.new(
        nil_error: nil_error&.message,
        # region: citations
        # focus: chat.citations
        citations_flag: chat.citations,
        brief: brief.content,
        citation_urls: brief.citations.map(&:url),
        # endregion: citations
        call_types: brief.server_tool_calls.map(&:type),
        cost: brief.cost.total
      )
    end

    def self.open_chat
      chat = RubyLLM.chat(**Multivitamin::Models.chat(provider: :openai))
      chat.with_temperature(0.2)
      Multivitamin::Models.quiet_thinking(chat, provider: :openai)
      chat
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "citations_off") do
    result = DoubleBluffCitationsOff::CitationsOff.conduct
  end

  puts result.brief
  puts result.citation_urls
end
