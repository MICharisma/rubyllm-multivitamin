# frozen_string_literal: true

# Files · 03 · Bridgetown flying fish
#
# Teaches:
# - expires_in: is seconds. OpenAI deletes the file after that window.
# - expires_at is a Time on the UploadedFile.
# - One day is 86_400 seconds.

require_relative "../../../support/runtime"

module BridgetownFlyingFish
  class FlyingFish
    CARD = File.expand_path("fish-card.pdf", __dir__)
    DAY = 24 * 60 * 60

    Result = Struct.new(:file_id, :expires_at, :purpose, keyword_init: true)

    def self.conduct
      configure

      file = RubyLLM.upload(CARD, provider: :openai, purpose: "user_data", expires_in: DAY)

      Result.new(
        file_id: file.id,
        expires_at: file.expires_at,
        purpose: file.purpose
      )
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 60)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "flying_fish") do
    result = BridgetownFlyingFish::FlyingFish.conduct
  end

  puts "#{result.file_id} expires=#{result.expires_at}"
end
