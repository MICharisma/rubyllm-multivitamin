# frozen_string_literal: true

# Moderation · 11 · Recife frevo atelier
#
# Teaches:
# - A Rails-style job screens a stored photograph and writes needs_review.
# - moderate(with:) takes the file path off the record.
# - The photograph is clean, so needs_review stays false.

require_relative "../../../support/runtime"
require "active_record"

module RecifeFrevoAtelier
  class StudioPhoto < ActiveRecord::Base
    self.table_name = "recife_studio_photos"
  end

  class ReviewPhotoJob
    SQUARE = File.expand_path("frevo-studio.png", __dir__)

    Result = Struct.new(:flagged, :needs_review, :persisted, :atelier, keyword_init: true)

    def self.conduct
      configure
      boot
      # region: create
      # focus: create!
      photo = StudioPhoto.create!(atelier: "Paço do Frevo loft", image_path: SQUARE, needs_review: true)
      flagged = perform(photo.id)
      # endregion: create
      # region: reload
      # focus: reload
      photo.reload
      # endregion: reload

      # region: persisted
      # focus: persisted?
      Result.new(
        flagged: flagged,
        needs_review: photo.needs_review,
        persisted: photo.persisted?,
        atelier: photo.atelier
      )
      # endregion: persisted
    end

    # region: find
    # focus: find
    def self.perform(photo_id)
      photo = StudioPhoto.find(photo_id)
      result = RubyLLM.moderate(with: photo.image_path, **Multivitamin::Models.moderation)
    # endregion: find
      # region: update
      # focus: update!
      photo.update!(needs_review: result.flagged?)
      result.flagged?
    end
      # endregion: update

    def self.boot
      ActiveRecord::Base.connection_handler.clear_all_connections!
      ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
      ActiveRecord::Base.logger = Logger.new(File::NULL)
      ActiveRecord::Schema.verbose = false
      ActiveRecord::Schema.define do
        create_table :recife_studio_photos do |t|
          t.string :atelier
          t.string :image_path
          t.boolean :needs_review
        end
      end
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "frevo_job") do
    result = RecifeFrevoAtelier::ReviewPhotoJob.conduct
  end

  puts "flagged=#{result.flagged} needs_review=#{result.needs_review} atelier=#{result.atelier}"
end
