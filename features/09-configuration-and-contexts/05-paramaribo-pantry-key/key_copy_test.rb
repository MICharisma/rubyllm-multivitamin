# frozen_string_literal: true

require "minitest/autorun"
require_relative "key_copy"

class ParamariboPantryKeyTest < Minitest::Test
  CASSETTE = File.expand_path("cassettes/key_copy.yml", __dir__)

  def test_a_tenant_key_on_one_context_leaves_the_global_key
    result = nil
    Multivitamin::Cassettes.play(__dir__, "key_copy") do
      result = ParamariboPantryKey::KeyCopy.conduct
    end

    assert_includes result.assignment, "Meena"
    assert_includes result.assignment, "C-14"
    assert result.spare_uses_copy
    refute result.spare_matches_global
    assert result.working_inherited
    assert result.global_unchanged
    refute_includes result.inspect, ParamariboPantryKey::KeyCopy::SPARE_KEY
    refute result.to_a.include?(RubyLLM.config.openrouter_api_key)
  end

  def test_cassette_does_not_carry_a_live_key
    cassette = File.read(CASSETTE)

    refute_match(/sk-or-v1-[A-Za-z0-9_\-]{8,}/, cassette)
    refute_includes cassette, ParamariboPantryKey::KeyCopy::SPARE_KEY
    assert_includes cassette, "<OPENROUTER_API_KEY>"
  end
end
