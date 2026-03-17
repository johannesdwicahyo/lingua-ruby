# frozen_string_literal: true

require_relative "lingua_ruby/version"
require_relative "lingua_ruby/configuration"
require_relative "lingua_ruby/ngram"
require_relative "lingua_ruby/result"
require_relative "lingua_ruby/profile"
require_relative "lingua_ruby/profile_loader"
require_relative "lingua_ruby/detector"

module LinguaRuby
  class Error < StandardError; end

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
      @default_detector = nil
    end

    def detect(text)
      default_detector.detect(text)
    end

    def detect_all(text)
      default_detector.detect_all(text)
    end

    def detect_batch(texts)
      raise ArgumentError, "texts must be an Array" unless texts.is_a?(Array)

      detector = default_detector
      texts.map { |text| detector.detect(text) }
    end

    def detect_segments(text, min_segment_length: 20)
      default_detector.detect_segments(text, min_segment_length: min_segment_length)
    end

    private

    def default_detector
      @default_detector ||= Detector.new
    end
  end
end
