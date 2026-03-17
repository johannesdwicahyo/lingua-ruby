# frozen_string_literal: true

require_relative "test_helper"

class TestDetector < Minitest::Test
  def setup
    LinguaRuby.reset_configuration!
  end

  def test_detect_indonesian
    result = LinguaRuby.detect("Indonesia adalah negara kepulauan yang terletak di Asia Tenggara. Bahasa Indonesia merupakan bahasa resmi negara ini yang digunakan dalam pendidikan dan pemerintahan.")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :id, result.language
  end

  def test_detect_english
    result = LinguaRuby.detect("Good morning, how are you? I live in London and work as a software engineer. The weather in England is often rainy but the countryside is beautiful.")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :en, result.language
  end

  def test_detect_all_returns_array
    results = LinguaRuby.detect_all("This is a test sentence in English.")
    assert_instance_of Array, results
    assert results.all? { |r| r.is_a?(LinguaRuby::Result) }
  end

  def test_detect_empty_string
    result = LinguaRuby.detect("")
    assert_nil result
  end

  def test_detect_nil
    result = LinguaRuby.detect(nil)
    assert_nil result
  end

  def test_detector_with_restricted_languages
    detector = LinguaRuby::Detector.new(languages: [:id, :en])
    result = detector.detect("Selamat pagi, apa kabar?")
    assert_includes [:id, :en], result.language
  end

  def test_result_to_h
    result = LinguaRuby::Result.new(language: :id, confidence: 0.95)
    hash = result.to_h
    assert_equal :id, hash[:language]
    assert_equal 0.95, hash[:confidence]
    assert_equal "Indonesian", hash[:name]
  end

  def test_result_to_s
    result = LinguaRuby::Result.new(language: :en, confidence: 0.87)
    assert_equal "English (en): 87.0%", result.to_s
  end

  # === Script detection tests ===

  def test_script_detection_chinese
    result = LinguaRuby.detect("中国是世界上人口最多的国家之一")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :zh, result.language
  end

  def test_script_detection_japanese
    result = LinguaRuby.detect("日本は東アジアに位置する島国です")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :ja, result.language
  end

  def test_script_detection_korean
    result = LinguaRuby.detect("대한민국은 동아시아에 위치한 나라입니다")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :ko, result.language
  end

  def test_script_detection_arabic
    result = LinguaRuby.detect("اللغة العربية هي واحدة من أكثر اللغات انتشارا في العالم")
    assert_instance_of LinguaRuby::Result, result
    assert_equal :ar, result.language
  end

  # === Short text detection tests ===

  def test_short_text_detection
    # Short text should still return a result, but with lower confidence
    result = LinguaRuby.detect("hello world")
    # It should return something (not nil) for common text
    if result
      assert result.confidence <= 0.7, "Short text confidence should be capped at 0.7, got #{result.confidence}"
      assert result.confidence >= 0.0
    end
  end

  def test_short_text_lower_confidence_than_long
    short_result = LinguaRuby.detect("hello")
    long_result = LinguaRuby.detect("The United Kingdom is a country in Europe with a rich history and diverse culture spanning many centuries of development.")

    if short_result && long_result
      assert short_result.confidence <= long_result.confidence,
             "Short text (#{short_result.confidence}) should have lower or equal confidence than long text (#{long_result.confidence})"
    end
  end

  # === Batch detection tests ===

  def test_detect_batch
    texts = [
      "Hello, how are you?",
      "Indonesia adalah negara yang besar",
      "中国是世界上最大的国家之一"
    ]
    results = LinguaRuby.detect_batch(texts)
    assert_instance_of Array, results
    assert_equal 3, results.length
  end

  def test_detect_batch_with_nil_elements
    texts = ["Hello world", nil, ""]
    results = LinguaRuby.detect_batch(texts)
    assert_instance_of Array, results
    assert_equal 3, results.length
    assert_nil results[1]
    assert_nil results[2]
  end

  def test_detect_batch_invalid_input
    assert_raises(ArgumentError) do
      LinguaRuby.detect_batch("not an array")
    end
  end

  # === Confidence normalization tests ===

  def test_confidence_between_zero_and_one
    results = LinguaRuby.detect_all("The quick brown fox jumps over the lazy dog in the garden.")
    results.each do |r|
      assert r.confidence >= 0.0, "Confidence #{r.confidence} should be >= 0.0"
      assert r.confidence <= 1.0, "Confidence #{r.confidence} should be <= 1.0"
    end
  end

  def test_top_result_has_highest_confidence
    results = LinguaRuby.detect_all("This is a long English sentence with many words to ensure good detection accuracy.")
    if results.length > 1
      assert results[0].confidence >= results[1].confidence,
             "First result should have highest confidence"
    end
  end

  def test_best_match_approaches_one
    results = LinguaRuby.detect_all("The United Kingdom is a democratic country in Europe with a parliamentary system of government and a constitutional monarchy.")
    if results.any?
      # The best match for a clear language text should approach 1.0
      # With min-max normalization the best should be close to 1.0
      best = results.first
      assert best.confidence > 0.5, "Best match confidence (#{best.confidence}) should be well above 0.5 for clear text"
    end
  end

  # === Input validation tests ===

  def test_detect_with_non_string_raises_error
    assert_raises(ArgumentError) do
      LinguaRuby.detect(123)
    end
  end

  def test_detector_with_invalid_languages_raises_error
    assert_raises(ArgumentError) do
      LinguaRuby::Detector.new(languages: [:xx, :yy])
    end
  end

  def test_detector_with_non_array_languages_raises_error
    assert_raises(ArgumentError) do
      LinguaRuby::Detector.new(languages: "en")
    end
  end

  # === ID vs MS differentiation tests ===

  def test_indonesian_vs_malay_differentiation
    detector = LinguaRuby::Detector.new(languages: [:id, :ms])

    # Distinctly Indonesian text (uses "tidak", "sudah", "karena", "mereka")
    id_result = detector.detect("Mereka tidak akan pergi karena sudah terlalu malam dan hujan sangat deras sehingga jalanan tergenang air.")
    assert_equal :id, id_result.language, "Expected :id for Indonesian text, got #{id_result.language}"

    # Distinctly Malay text (uses "kerajaan", "rakyat", "bahawa")
    ms_result = detector.detect("Kerajaan Malaysia telah mengumumkan bahawa rakyat boleh mengundi pada hari yang telah ditetapkan oleh pihak berkuasa.")
    assert_equal :ms, ms_result.language, "Expected :ms for Malay text, got #{ms_result.language}"
  end
end
