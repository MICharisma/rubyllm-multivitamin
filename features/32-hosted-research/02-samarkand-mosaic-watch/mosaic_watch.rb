# frozen_string_literal: true

# Hosted research · 02 · Samarkand mosaic watch
#
# Teaches:
# - An instance owns a research_later job and polls refresh in a bounded loop.
# - The watch pauses between refreshes and keeps a history even when the state repeats.

require_relative "../../../support/research"

module SamarkandMosaicWatch
  class MosaicWatch
    attr_reader :job, :states, :pending_report

    def initialize
      @context = Multivitamin::Research.context
      @states = []
    end

    def conduct
      # region: research-later
      # focus: research_later
      @job = @context.research_later(
        "Compare documented mosaic conservation methods at Samarkand's Registan. " \
        "Distinguish salt damage from missing tesserae and cite institutional sources.",
        provider: :vertexai, agent: Multivitamin::Models::VERTEXAI_RESEARCH
      )
      # endregion: research-later
      # region: job-message
      # focus: job.message
      @pending_report = job.message
      @states << job.status
      # endregion: job-message
      # region: job-refresh
      # focus: job.refresh
      3.times do |attempt|
        break if job.done?

        sleep Multivitamin::Research.interval if attempt.positive?
        job.refresh
        @states << job.status
      end
      # endregion: job-refresh
      # region: job-id
      # focus: job.id
      raise "Mosaic watch still pending; recover #{job.id}" if job.pending?
      # endregion: job-id

      self
    end

    def report = job.message.content
  end
end

if $PROGRAM_NAME == __FILE__
  watch = Multivitamin::Cassettes.play(__dir__, "mosaic_watch") { SamarkandMosaicWatch::MosaicWatch.new.conduct }
  puts watch.report
  puts watch.states.join(" -> ")
end
