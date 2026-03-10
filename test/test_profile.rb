# frozen_string_literal: true

require_relative "test_helper"

class TestProfile < Minitest::Test
  def test_profile_distance
    profile1 = LinguaRuby::Profile.new(language: :en, ngrams: { "th" => 0, "he" => 1, "in" => 2 })
    text_profile = { "th" => 0, "he" => 2, "in" => 1 }

    distance = profile1.distance(text_profile)
    assert distance > 0
  end

  def test_profile_distance_exact_match
    ngrams = { "th" => 0, "he" => 1, "in" => 2 }
    profile = LinguaRuby::Profile.new(language: :en, ngrams: ngrams)

    distance = profile.distance(ngrams)
    assert_equal 0, distance
  end

  def test_profile_to_h
    profile = LinguaRuby::Profile.new(language: :en, ngrams: { "th" => 0 })
    hash = profile.to_h
    assert_equal :en, hash[:language]
    assert hash[:ngrams].key?("th")
  end

  def test_profile_loader_available_languages
    loader = LinguaRuby::ProfileLoader.new
    langs = loader.available_languages
    assert langs.include?(:en)
    assert langs.include?(:id)
  end
end
