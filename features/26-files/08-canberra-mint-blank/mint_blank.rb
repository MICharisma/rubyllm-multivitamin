# frozen_string_literal: true

# Files · 08 · Canberra mint blank
#
# Teaches:
# - expires_at is set when expires_in: is given. Gemini's 48h window is
#   not this API.
# - expired? is false while the window is still open.

require_relative "../../../support/runtime"

module CanberraMintBlank
  class MintBlank
    # region: hour
    # focus: HOUR
    CARD = File.expand_path("mint-blank.pdf", __dir__)
    HOUR = 60 * 60
    # endregion: hour

    Result = Struct.new(:file_id, :expires_at, :expired, keyword_init: true)

    def self.conduct
      configure

      # region: expires-in
      # focus: expires_in
      file = RubyLLM.upload(CARD, provider: :openai, purpose: "user_data", expires_in: HOUR)
      # endregion: expires-in

      # region: expired
      # focus: expired?
      Result.new(
        file_id: file.id,
        expires_at: file.expires_at,
        expired: file.expired?
      )
      # endregion: expired
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "mint_blank") do
    result = CanberraMintBlank::MintBlank.conduct
  end

  puts "#{result.file_id} expired=#{result.expired} at=#{result.expires_at}"
end
