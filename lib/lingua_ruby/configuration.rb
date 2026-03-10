# frozen_string_literal: true

module LinguaRuby
  class Configuration
    attr_accessor :default_languages, :min_confidence, :ngram_range,
                  :max_profile_size

    def initialize
      @default_languages = nil
      @min_confidence = 0.1
      @ngram_range = 1..3
      @max_profile_size = 300
    end
  end
end
