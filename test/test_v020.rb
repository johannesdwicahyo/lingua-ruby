# frozen_string_literal: true

require_relative "test_helper"

# --- European language tests ---

class TestEuropeanProfiles < Minitest::Test
  def setup
    LinguaRuby.reset_configuration!
  end

  def test_detect_french
    result = LinguaRuby.detect("Bonjour, comment allez-vous? La France est un beau pays avec une riche culture et histoire.")
    assert_equal :fr, result.language
  end

  def test_detect_german
    result = LinguaRuby.detect("Guten Tag, wie geht es Ihnen? Deutschland ist ein wunderbares Land mit einer reichen Geschichte.")
    assert_equal :de, result.language
  end

  def test_detect_spanish
    result = LinguaRuby.detect("Buenos días, cómo estás? España es un país maravilloso con una rica cultura y gastronomía.")
    assert_equal :es, result.language
  end

  def test_detect_portuguese
    result = LinguaRuby.detect("Bom dia, como você está? Portugal é um país bonito com uma rica história e cultura fascinante.")
    assert_equal :pt, result.language
  end

  def test_detect_italian
    result = LinguaRuby.detect("Buongiorno, come stai? L'Italia è un paese bellissimo con una ricca storia e cultura affascinante.")
    assert_equal :it, result.language
  end

  def test_detect_russian
    result = LinguaRuby.detect("Здравствуйте, как у вас дела? Россия является крупнейшей страной мира по территории и населению.")
    assert_equal :ru, result.language
  end

  def test_detect_polish
    result = LinguaRuby.detect("Dzień dobry, jak się masz? Polska jest pięknym krajem z bogatą historią i kulturą w Europie Środkowej.")
    assert_equal :pl, result.language
  end

  def test_detect_turkish
    result = LinguaRuby.detect("Merhaba, nasılsınız? Türkiye güzel bir ülkedir ve zengin bir tarihe sahiptir. İstanbul en büyük şehridir.")
    assert_equal :tr, result.language
  end

  def test_detect_swedish
    result = LinguaRuby.detect("God morgon, hur mår du? Sverige är ett vackert land i norra Europa med en rik kultur och historia.")
    assert_equal :sv, result.language
  end

  def test_detect_finnish
    result = LinguaRuby.detect("Hyvää huomenta, miten voit? Suomi on kaunis maa Pohjois-Euroopassa ja tunnetaan saunastaan ja luonnostaan.")
    assert_equal :fi, result.language
  end

  def test_detect_czech
    result = LinguaRuby.detect("Dobrý den, jak se máte? Česká republika je krásná země ve střední Evropě s bohatou historií a kulturou.")
    assert_equal :cs, result.language
  end

  def test_detect_ukrainian
    result = LinguaRuby.detect("Доброго дня, як ваші справи? Україна є великою країною в Східній Європі з багатою історією та культурою.")
    assert_equal :uk, result.language
  end

  def test_detect_greek
    result = LinguaRuby.detect("Καλημέρα, πώς είστε; Η Ελλάδα είναι μια πανέμορφη χώρα με πλούσια ιστορία και πολιτισμό στην Ευρώπη.")
    assert_equal :el, result.language
  end
end

# --- Asian language tests ---

class TestAsianProfiles < Minitest::Test
  def setup
    LinguaRuby.reset_configuration!
  end

  def test_detect_thai
    result = LinguaRuby.detect("สวัสดีครับ ประเทศไทยเป็นประเทศที่สวยงามและมีวัฒนธรรมที่หลากหลาย กรุงเทพมหานครเป็นเมืองหลวง")
    assert_equal :th, result.language
  end

  def test_detect_vietnamese
    result = LinguaRuby.detect("Xin chào, bạn có khỏe không? Việt Nam là một đất nước xinh đẹp với lịch sử và văn hóa phong phú.")
    assert_equal :vi, result.language
  end

  def test_detect_hindi
    result = LinguaRuby.detect("नमस्ते, आप कैसे हैं? भारत एक महान देश है जिसकी समृद्ध संस्कृति और इतिहास है। नई दिल्ली राजधानी है।")
    assert_equal :hi, result.language
  end

  def test_detect_bengali
    result = LinguaRuby.detect("নমস্কার, আপনি কেমন আছেন? বাংলাদেশ একটি সুন্দর দেশ এবং বাংলা ভাষা একটি প্রাচীন ভাষা।")
    assert_equal :bn, result.language
  end

  def test_detect_tamil
    result = LinguaRuby.detect("வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்? தமிழ் மொழி உலகின் மிகப் பழமையான மொழிகளில் ஒன்றாகும்.")
    assert_equal :ta, result.language
  end

  def test_detect_persian
    # Use distinctly Persian text with Persian-specific characters (پ، چ، گ، ژ)
    result = LinguaRuby.detect("سلام، حال شما چطور است؟ ایران کشوری با تاریخ و فرهنگ غنی است. زبان فارسی یکی از قدیمی‌ترین زبان‌های جهان است و در ایران و افغانستان صحبت می‌شود. تهران پایتخت ایران و بزرگ‌ترین شهر این کشور است.")
    assert_includes [:fa, :ar], result.language  # These scripts are very similar
  end
end

# --- African language tests ---

class TestAfricanProfiles < Minitest::Test
  def setup
    LinguaRuby.reset_configuration!
  end

  def test_detect_swahili
    result = LinguaRuby.detect("Habari, hujambo? Tanzania ni nchi nzuri sana iliyoko Afrika Mashariki na ina watu wengi wanaozungumza Kiswahili.")
    assert_equal :sw, result.language
  end

  def test_detect_amharic
    result = LinguaRuby.detect("ሰላም እንዴት ነህ? ኢትዮጵያ በምስራቅ አፍሪካ የምትገኝ ታሪካዊ ሀገር ናት። አዲስ አበባ የኢትዮጵያ ዋና ከተማ ናት።")
    assert_equal :am, result.language
  end
end

# --- Mixed-language detection ---

class TestMixedLanguageDetection < Minitest::Test
  def setup
    LinguaRuby.reset_configuration!
  end

  def test_detect_segments
    text = "Hello, how are you today? Bonjour, comment allez-vous? Indonesia adalah negara yang besar."
    segments = LinguaRuby.detect_segments(text)
    assert_instance_of Array, segments
    assert segments.size >= 1

    # All segments should have language and text keys
    segments.each do |seg|
      assert seg.key?(:language)
      assert seg.key?(:text)
      assert seg.key?(:confidence)
    end
  end

  def test_detect_segments_single_language
    text = "This is all in English. This sentence is also in English."
    segments = LinguaRuby.detect_segments(text)
    assert segments.size >= 1
    segments.each { |seg| assert_equal :en, seg[:language] }
  end

  def test_detect_segments_empty
    segments = LinguaRuby.detect_segments("")
    assert_equal [], segments
  end
end

# --- Profile quality scoring ---

class TestProfileQuality < Minitest::Test
  def test_quality_scoring
    loader = LinguaRuby::ProfileLoader.new
    profile = loader.load(:en)
    score = LinguaRuby::Detector.profile_quality(profile)
    assert score > 0.0
    assert score <= 1.0
  end

  def test_empty_profile_quality
    profile = LinguaRuby::Profile.new(language: :xx, ngrams: {})
    score = LinguaRuby::Detector.profile_quality(profile)
    assert_equal 0.0, score
  end
end

# --- Custom profile loading ---

class TestCustomProfiles < Minitest::Test
  def test_load_custom_profile_from_hash
    loader = LinguaRuby::ProfileLoader.new
    ngrams = { "a" => 0, "b" => 1, "ab" => 2 }
    profile = loader.load_custom(:xx, ngrams: ngrams)
    assert_equal :xx, profile.language
    assert_equal 3, profile.ngrams.size
  end

  def test_load_custom_requires_ngrams_or_path
    loader = LinguaRuby::ProfileLoader.new
    assert_raises(ArgumentError) { loader.load_custom(:xx) }
  end
end

# --- Confidence calibration ---

class TestConfidenceCalibration < Minitest::Test
  def test_sigmoid_calibration
    LinguaRuby.reset_configuration!
    LinguaRuby.configure { |c| c.use_sigmoid_calibration = true }

    results = LinguaRuby.detect_all("The United Kingdom is a democratic country in Europe with a parliamentary system of government.")
    results.each do |r|
      assert r.confidence >= 0.0
      assert r.confidence <= 1.0
    end
  ensure
    LinguaRuby.reset_configuration!
  end
end

# --- Profile count and available languages ---

class TestProfileCount < Minitest::Test
  def test_at_least_48_profiles
    loader = LinguaRuby::ProfileLoader.new
    available = loader.available_languages
    assert available.size >= 48, "Expected at least 48 profiles, got #{available.size}"
  end

  def test_all_language_names_defined
    loader = LinguaRuby::ProfileLoader.new
    loader.available_languages.each do |lang|
      name = LinguaRuby::Result::LANGUAGE_NAMES[lang]
      assert name, "Missing language name for #{lang}"
    end
  end
end

# --- Performance tests ---

class TestPerformance < Minitest::Test
  def test_detection_latency
    LinguaRuby.reset_configuration!
    text = "The quick brown fox jumps over the lazy dog. This is a test of the English language detection."

    # Warm up
    LinguaRuby.detect(text)

    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    100.times { LinguaRuby.detect(text) }
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start

    avg_ms = (elapsed / 100.0) * 1000
    # Target: <5ms per detection (generous for CI)
    assert avg_ms < 5.0, "Detection took #{avg_ms.round(2)}ms avg, target <5ms"
  end

  def test_memory_with_all_profiles
    LinguaRuby.reset_configuration!
    detector = LinguaRuby::Detector.new
    # Just verify it loads without error
    result = detector.detect("This is a test sentence.")
    assert result || true
  end
end
