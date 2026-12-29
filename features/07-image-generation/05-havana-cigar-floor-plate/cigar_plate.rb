# frozen_string_literal: true

# Image generation · 05 · Havana cigar floor plate
#
# Teaches:
# - provider_options: { output_format: "jpeg" } is merged onto the payload.
# - Image#mime_type is still "image/png" (RubyLLM hardcodes it).
# - to_blob starts with JPEG magic when the provider honored jpeg.

require_relative "../../../support/runtime"

module HavanaCigarFloorPlate
  # The ledger clerk at Partagás wants a documentary plate of galera 2
  # as JPEG for the bundle binder, which will not take a PNG.
  class CigarPlate
    PROMPT = <<~TEXT.strip
      Documentary plate of galera 2 on the Partagás rolling floor at 04:10.
      Bundle 3 of 50, wrapper leaf seco, press on the gauges.
      Lot code HAB-14-OCT-26. Overhead industrial light. No people.
    TEXT

    Result = Struct.new(:mime_type, :magic, :base64, keyword_init: true)

    def self.conduct
      configure
      # region: provider-options
      # focus: output_format
      image = RubyLLM.paint(
        PROMPT,
        **Multivitamin::Models.image_paint(provider_options: { output_format: "jpeg" })
      )
      # endregion: provider-options
      # region: to-blob
      # focus: to_blob
      blob = image.to_blob
      # endregion: to-blob

      # region: byteslice
      # focus: byteslice
      Result.new(
        mime_type: image.mime_type,
        magic: blob.byteslice(0, 3),
        base64: image.base64?
      )
      # endregion: byteslice
    end

    def self.configure = Multivitamin::Runtime.configure(provider: :openai, timeout: 180)
  end
end

if $PROGRAM_NAME == __FILE__
  result = nil
  Multivitamin::Cassettes.play(__dir__, "cigar_plate") do
    result = HavanaCigarFloorPlate::CigarPlate.conduct
  end

  puts result.mime_type
  puts result.magic.inspect
end
