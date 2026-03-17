# frozen_string_literal: true

module LinguaRuby
  class Detector
    # Valid language symbols that can be passed to the languages parameter
    VALID_LANGUAGES = Result::LANGUAGE_NAMES.keys.freeze

    # Unicode ranges for script-based fast-path detection
    CJK_RANGES = [
      (0x4E00..0x9FFF),   # CJK Unified Ideographs
      (0x3400..0x4DBF),   # CJK Unified Ideographs Extension A
      (0x20000..0x2A6DF), # CJK Unified Ideographs Extension B
      (0x2A700..0x2B73F), # CJK Unified Ideographs Extension C
      (0x2B740..0x2B81F), # CJK Unified Ideographs Extension D
      (0xF900..0xFAFF),   # CJK Compatibility Ideographs
      (0x2F800..0x2FA1F)  # CJK Compatibility Ideographs Supplement
    ].freeze

    HIRAGANA_RANGE = (0x3040..0x309F)
    KATAKANA_RANGE = (0x30A0..0x30FF)
    HANGUL_RANGES = [
      (0xAC00..0xD7AF),   # Hangul Syllables
      (0x1100..0x11FF),   # Hangul Jamo
      (0x3130..0x318F)    # Hangul Compatibility Jamo
    ].freeze

    ARABIC_RANGES = [
      (0x0600..0x06FF),   # Arabic
      (0x0750..0x077F),   # Arabic Supplement
      (0x08A0..0x08FF),   # Arabic Extended-A
      (0xFB50..0xFDFF),   # Arabic Presentation Forms-A
      (0xFE70..0xFEFF)    # Arabic Presentation Forms-B
    ].freeze

    THAI_RANGE = (0x0E00..0x0E7F)
    DEVANAGARI_RANGE = (0x0900..0x097F)

    SHORT_TEXT_THRESHOLD = 20

    def initialize(languages: nil, min_confidence: nil, ngram_range: nil, max_profile_size: nil)
      config = LinguaRuby.configuration

      if languages
        validate_languages!(languages)
      end

      @languages = languages
      @min_confidence = min_confidence || config.min_confidence
      @ngram_range = ngram_range || config.ngram_range
      @max_profile_size = max_profile_size || config.max_profile_size
      @use_sigmoid = config.use_sigmoid_calibration
      @loader = ProfileLoader.new(custom_profiles_dir: config.custom_profiles_dir)
      @profiles = @loader.load_all(languages: @languages)
    end

    def detect(text)
      validate_text!(text)
      results = detect_all(text)
      results.first
    end

    # Detect language segments within mixed-language text
    def detect_segments(text, min_segment_length: 20)
      validate_text!(text)
      return [] if text.nil? || text.strip.empty?

      sentences = text.split(/(?<=[.!?。！？])\s+/)
      segments = []
      current_lang = nil
      current_text = ""

      sentences.each do |sentence|
        next if sentence.strip.empty?
        result = detect(sentence)
        lang = result&.language

        if lang == current_lang || current_text.length < min_segment_length
          current_text += " " unless current_text.empty?
          current_text += sentence
          current_lang ||= lang
        else
          segments << { language: current_lang, text: current_text, confidence: detect(current_text)&.confidence } unless current_text.empty?
          current_lang = lang
          current_text = sentence
        end
      end

      segments << { language: current_lang, text: current_text, confidence: detect(current_text)&.confidence } unless current_text.empty?
      segments
    end

    def detect_all(text)
      validate_text!(text)
      return [] if text.nil? || text.strip.empty?

      # Script-based fast-path for unambiguous scripts
      script_result = detect_by_script(text)
      return script_result if script_result

      short_text = text.strip.length < SHORT_TEXT_THRESHOLD

      # For short text, use higher n-gram orders if available
      ngram_range = if short_text
                      high_start = [@ngram_range.begin, 2].max
                      high_end = [@ngram_range.end, 5].max
                      high_start..high_end
                    else
                      @ngram_range
                    end

      text_profile = Ngram.profile(text, range: ngram_range, max_size: @max_profile_size)
      return [] if text_profile.empty?

      distances = @profiles.map do |lang, profile|
        [lang, profile.distance(text_profile)]
      end

      return [] if distances.empty?

      # Normalize confidence using inverse distance with min-max normalization
      min_distance = distances.map(&:last).min.to_f
      max_distance = distances.map(&:last).max.to_f

      # If all distances are the same, we cannot differentiate
      return [] if min_distance == max_distance

      results = distances.map do |lang, dist|
        # Inverse: lowest distance = highest confidence
        # Map [min_distance, max_distance] → [1.0, 0.0]
        confidence = 1.0 - ((dist - min_distance) / (max_distance - min_distance))

        # Apply sigmoid calibration if enabled
        if @use_sigmoid
          confidence = sigmoid_calibrate(confidence)
        end

        # For short texts, reduce confidence to reflect unreliability
        if short_text
          confidence *= 0.7
        end

        Result.new(language: lang, confidence: confidence.round(4))
      end

      results.sort
             .select { |r| r.confidence >= @min_confidence }
    end

    # Score profile quality (0.0–1.0) based on n-gram diversity and coverage
    def self.profile_quality(profile)
      return 0.0 unless profile.is_a?(Profile)
      ngram_count = profile.ngrams.size
      return 0.0 if ngram_count == 0

      # Measure n-gram order diversity
      orders = profile.ngrams.keys.map(&:length).uniq.sort
      order_diversity = orders.size / 5.0  # max 5 orders

      # Size score (more ngrams = better, up to 300)
      size_score = [ngram_count / 300.0, 1.0].min

      ((order_diversity + size_score) / 2.0).round(4)
    end

    private

    def validate_text!(text)
      return if text.nil?

      unless text.is_a?(String)
        raise ArgumentError, "text must be a String, got #{text.class}"
      end
    end

    def validate_languages!(languages)
      unless languages.is_a?(Array)
        raise ArgumentError, "languages must be an Array, got #{languages.class}"
      end

      available = @loader ? @loader.available_languages : ProfileLoader.new.available_languages

      languages.each do |lang|
        sym = lang.to_sym
        unless available.include?(sym)
          raise ArgumentError, "unknown language: #{lang.inspect}. Available: #{available.join(', ')}"
        end
      end
    end

    def detect_by_script(text)
      chars = text.strip.chars.reject { |c| c.match?(/[\s\p{P}\p{S}0-9]/) }
      return nil if chars.empty?

      # Count characters by script
      cjk_count = 0
      hiragana_count = 0
      katakana_count = 0
      hangul_count = 0
      arabic_count = 0
      thai_count = 0
      devanagari_count = 0

      chars.each do |char|
        cp = char.ord
        if CJK_RANGES.any? { |r| r.include?(cp) }
          cjk_count += 1
        elsif HIRAGANA_RANGE.include?(cp)
          hiragana_count += 1
        elsif KATAKANA_RANGE.include?(cp)
          katakana_count += 1
        elsif HANGUL_RANGES.any? { |r| r.include?(cp) }
          hangul_count += 1
        elsif ARABIC_RANGES.any? { |r| r.include?(cp) }
          arabic_count += 1
        elsif THAI_RANGE.include?(cp)
          thai_count += 1
        elsif DEVANAGARI_RANGE.include?(cp)
          devanagari_count += 1
        end
      end

      total = chars.length.to_f
      threshold = 0.5 # At least 50% of chars must be in the script

      # Japanese: has hiragana/katakana (unique to Japanese)
      if (hiragana_count + katakana_count) / total >= 0.2
        return script_result(:ja) if language_available?(:ja)
      end

      # Korean: has hangul
      if hangul_count / total >= threshold
        return script_result(:ko) if language_available?(:ko)
      end

      # Chinese: CJK ideographs without kana/hangul
      if cjk_count / total >= threshold && hiragana_count == 0 && katakana_count == 0 && hangul_count == 0
        return script_result(:zh) if language_available?(:zh)
      end

      # Arabic
      if arabic_count / total >= threshold
        return script_result(:ar) if language_available?(:ar)
      end

      # Thai
      if thai_count / total >= threshold
        return script_result(:th) if language_available?(:th)
      end

      # Hindi (Devanagari)
      if devanagari_count / total >= threshold
        return script_result(:hi) if language_available?(:hi)
      end

      nil
    end

    def language_available?(lang)
      @languages.nil? || @languages.map(&:to_sym).include?(lang)
    end

    def script_result(lang, confidence: 0.99)
      [Result.new(language: lang, confidence: confidence)]
    end

    # Sigmoid calibration: maps linear [0,1] to sigmoid-shaped [0,1]
    # Steeper around the middle, compresses extremes
    def sigmoid_calibrate(x, k: 10.0)
      1.0 / (1.0 + Math.exp(-k * (x - 0.5)))
    end
  end
end
