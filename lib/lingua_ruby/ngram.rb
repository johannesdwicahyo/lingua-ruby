# frozen_string_literal: true

module LinguaRuby
  module Ngram
    def self.extract(text, range: 1..3)
      text = normalize(text)
      ngrams = Hash.new(0)

      range.each do |n|
        chars = text.chars
        (0..chars.length - n).each do |i|
          gram = chars[i, n].join
          ngrams[gram] += 1 unless gram.strip.empty?
        end
      end

      ngrams
    end

    def self.profile(text, range: 1..3, max_size: 300)
      counts = extract(text, range: range)
      sorted = counts.sort_by { |_, count| -count }
      sorted.first(max_size).each_with_index.map { |(gram, _), idx| [gram, idx] }.to_h
    end

    def self.normalize(text)
      text.downcase
          .gsub(/[0-9]/, "")
          .gsub(/[\p{P}\p{S}]/, " ")
          .gsub(/\s+/, " ")
          .strip
    end
  end
end
