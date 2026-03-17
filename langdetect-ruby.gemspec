# frozen_string_literal: true

require_relative "lib/lingua_ruby/version"

Gem::Specification.new do |spec|
  spec.name = "langdetect-ruby"
  spec.version = LinguaRuby::VERSION
  spec.authors = ["Johannes Dwi Cahyo"]
  spec.email = ["johannes@example.com"]
  spec.summary = "Language detection for Ruby using n-gram profiles"
  spec.description = "Pure Ruby language detection library using character n-gram frequency profiles. Detects 48 languages including European, Asian, and African languages with script-based fast-path and mixed-language segment detection."
  spec.homepage = "https://github.com/johannesdwicahyo/lingua-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir[
    "lib/**/*.rb",
    "lib/**/*.json",
    "README.md",
    "LICENSE",
    "CHANGELOG.md",
    "Rakefile",
    "langdetect-ruby.gemspec"
  ]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
