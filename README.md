# langdetect-ruby

Pure Ruby language detection using character n-gram frequency profiles.

## Installation

```ruby
gem "langdetect-ruby", "~> 0.1"
```

## Usage

```ruby
require "lingua_ruby"

result = LinguaRuby.detect("Selamat pagi, apa kabar?")
result.language   # => :id
result.confidence # => 0.94
result.name       # => "Indonesian"

results = LinguaRuby.detect_all("Good morning everyone")

detector = LinguaRuby::Detector.new(languages: [:id, :en, :ms])
detector.detect("Ini bahasa apa?")
```

## Supported Languages

Indonesian, English, Malay, Javanese, Sundanese, Dutch, Arabic, Chinese, Japanese, Korean

## License

MIT
