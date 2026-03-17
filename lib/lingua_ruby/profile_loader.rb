# frozen_string_literal: true

require "json"

module LinguaRuby
  class ProfileLoader
    PROFILES_DIR = File.join(__dir__, "profiles")

    def initialize(custom_profiles_dir: nil)
      @cache = {}
      @custom_dir = custom_profiles_dir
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
      dirs = [PROFILES_DIR]
      dirs << @custom_dir if @custom_dir
      dirs.flat_map do |dir|
        Dir.glob(File.join(dir, "*.json")).map { |f| File.basename(f, ".json").to_sym }
      end.uniq.sort
    end

    # Load a custom profile from a hash or file
    def load_custom(language, ngrams: nil, path: nil)
      if path
        data = JSON.parse(File.read(path))
        @cache[language.to_sym] = Profile.new(language: language, ngrams: data)
      elsif ngrams
        @cache[language.to_sym] = Profile.new(language: language, ngrams: ngrams)
      else
        raise ArgumentError, "Either ngrams: or path: must be provided"
      end
    end

    private

    def load_from_file(language)
      # Check custom dir first, then built-in
      paths = []
      paths << File.join(@custom_dir, "#{language}.json") if @custom_dir
      paths << File.join(PROFILES_DIR, "#{language}.json")

      path = paths.find { |p| File.exist?(p) }
      raise Error, "No profile found for language: #{language}" unless path

      data = JSON.parse(File.read(path))
      Profile.new(language: language, ngrams: data)
    end
  end
end
