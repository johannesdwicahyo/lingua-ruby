# frozen_string_literal: true

require_relative "test_helper"

class TestNgram < Minitest::Test
  def test_extract_unigrams
    ngrams = LinguaRuby::Ngram.extract("hello", range: 1..1)
    assert_equal 4, ngrams.size
    assert_equal 2, ngrams["l"]
    assert_equal 1, ngrams["h"]
  end

  def test_extract_bigrams
    ngrams = LinguaRuby::Ngram.extract("hello", range: 2..2)
    assert ngrams.key?("he")
    assert ngrams.key?("el")
    assert ngrams.key?("ll")
    assert ngrams.key?("lo")
  end

  def test_normalize
    result = LinguaRuby::Ngram.normalize("Hello World! 123")
    assert_equal "hello world", result
  end

  def test_profile_returns_ranked_hash
    profile = LinguaRuby::Ngram.profile("aaa bbb", range: 1..2, max_size: 10)
    assert profile.is_a?(Hash)
    assert_equal 0, profile.values.min
  end
end
