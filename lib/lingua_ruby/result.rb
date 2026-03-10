# frozen_string_literal: true

module LinguaRuby
  class Result
    attr_reader :language, :confidence, :name

    LANGUAGE_NAMES = {
      id: "Indonesian",
      en: "English",
      ms: "Malay",
      jv: "Javanese",
      su: "Sundanese",
      nl: "Dutch",
      ar: "Arabic",
      zh: "Chinese",
      ja: "Japanese",
      ko: "Korean",
      fr: "French",
      de: "German",
      es: "Spanish",
      pt: "Portuguese",
      it: "Italian",
      ru: "Russian",
      tr: "Turkish",
      pl: "Polish",
      sv: "Swedish",
      da: "Danish",
      no: "Norwegian",
      fi: "Finnish",
      th: "Thai",
      vi: "Vietnamese",
      tl: "Tagalog",
      hi: "Hindi"
    }.freeze

    def initialize(language:, confidence:)
      @language = language.to_sym
      @confidence = confidence
      @name = LANGUAGE_NAMES[@language] || @language.to_s.upcase
    end

    def to_h
      { language: @language, confidence: @confidence, name: @name }
    end

    def to_s
      "#{@name} (#{@language}): #{(@confidence * 100).round(1)}%"
    end

    def <=>(other)
      other.confidence <=> @confidence
    end
  end
end
