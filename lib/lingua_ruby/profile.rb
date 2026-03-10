# frozen_string_literal: true

module LinguaRuby
  class Profile
    attr_reader :language, :ngrams

    def initialize(language:, ngrams:)
      @language = language.to_sym
      @ngrams = ngrams
    end

    def distance(other_profile)
      max_rank = ngrams.size
      total = 0

      other_profile.each do |gram, other_rank|
        if ngrams.key?(gram)
          total += (ngrams[gram] - other_rank).abs
        else
          total += max_rank
        end
      end

      total
    end

    def to_h
      { language: @language, ngrams: @ngrams }
    end
  end
end
