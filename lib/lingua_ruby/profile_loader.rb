# frozen_string_literal: true

require "json"

module LinguaRuby
  class ProfileLoader
    PROFILES_DIR = File.join(__dir__, "profiles")

    def initialize
      @cache = {}
    end

    def load(language)
      @cache[language.to_sym] ||= load_from_file(language)
    end

    def load_all(languages: nil)
      available = available_languages
      targets = languages ? languages.map(&:to_sym) & available : available
      targets.map { |lang| [lang, load(lang)] }.to_h
    end

    def available_languages
      Dir.glob(File.join(PROFILES_DIR, "*.json")).map do |f|
        File.basename(f, ".json").to_sym
      end.sort
    end

    private

    def load_from_file(language)
      path = File.join(PROFILES_DIR, "#{language}.json")
      raise Error, "No profile found for language: #{language}" unless File.exist?(path)

      data = JSON.parse(File.read(path))
      Profile.new(language: language, ngrams: data)
    end
  end
end
