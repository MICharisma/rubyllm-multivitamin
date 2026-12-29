# frozen_string_literal: true

# Hosted research · 07 · Reykjavík heat cancel
#
# Teaches:
# - cancel requests a remote transition; cancelled message raises an error retaining the job.
# - A lambda captures an audit snapshot before and after provider confirmation.

require_relative "../../../support/research"

module ReykjavikHeatCancel
  # region: snapshot
  # focus: SNAPSHOT
  SNAPSHOT = ->(job) { { id: job.id, status: job.status, pending: job.pending? }.freeze }
  # endregion: snapshot

  module_function

  def conduct
    # region: research-later
    # focus: research_later
    job = Multivitamin::Research.context.research_later(
      "Research archive sources for Reykjavík district heating pipe replacement. " \
      "Compare historical network maps with public maintenance reports and cite each source.",
      provider: :vertexai, agent: Multivitamin::Models::VERTEXAI_RESEARCH
    )
    # endregion: research-later
    # region: cancel
    # focus: job.cancel
    before = SNAPSHOT.call(job)
    job.cancel
    after = SNAPSHOT.call(job)
    # endregion: cancel
    # region: rubyllm-researchjob-error
    # focus: RubyLLM::ResearchJob::Error
    cancellation_error = begin
      job.message
      nil
    rescue RubyLLM::ResearchJob::Error => cancellation
      cancellation
    end
    # endregion: rubyllm-researchjob-error
    { before: before, after: after, cancelled: job.cancelled?, error: cancellation_error }
  end
end

if $PROGRAM_NAME == __FILE__
  audit = Multivitamin::Cassettes.play(__dir__, "heat_cancel") { ReykjavikHeatCancel.conduct }
  puts audit.fetch(:before)
  puts audit.fetch(:after)
end
