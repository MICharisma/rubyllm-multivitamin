# frozen_string_literal: true

# Hosted research · 12 · Granada Alhambra approval
#
# Teaches:
# - Vertex research rejects MCP approval options and unsupported provider options before HTTP.
# - A table of requests and keyword forwarding keep local validation failures inspectable.

require_relative "../../../support/research"

module GranadaAlhambraApproval
  # region: require-approval
  # focus: require_approval
  QUESTION = "Research queue management for Alhambra timed-entry tickets in Granada; cite official guidance."
  RESTRICTIONS = {
    approval: { provider_tools: { mcp: { name: "learn", url: "https://learn.microsoft.com/api/mcp",
                                       require_approval: "always" } } },
    generation: { provider_options: { max_output_tokens: 1024 } }
  }.freeze
  # endregion: require-approval

  module_function

  def conduct
    # region: to-h
    # focus: to_h
    context = Multivitamin::Research.context
    RESTRICTIONS.to_h do |policy, options|
    # endregion: to-h
      # region: options
      # focus: **options
      refusal = begin
        context.research_later(QUESTION, provider: :vertexai,
                               agent: Multivitamin::Models::VERTEXAI_RESEARCH, **options)
        raise "Alhambra #{policy} restriction unexpectedly accepted"
      # endregion: options
      # region: argumenterror
      # focus: ArgumentError
      rescue ArgumentError => error
        error.message
      end
      [policy, refusal]
      # endregion: argumenterror
    end
  end
end

if $PROGRAM_NAME == __FILE__
  refusals = GranadaAlhambraApproval.conduct
  refusals.each { |policy, refusal| puts "#{policy}: #{refusal}" }
end
