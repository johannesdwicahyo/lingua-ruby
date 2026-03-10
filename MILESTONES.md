# lingua-ruby Milestones

## Current State (v0.1.0)

- N-gram profile detection for 10 languages (ID, EN, MS, JV, SU, NL, AR, ZH, JA, KO)
- Module-level `detect`/`detect_all` API, configurable language set + confidence threshold
- 16 tests, 30 assertions — all passing

---

## v0.1.1 — Bug Fixes & Accuracy

### Fix
- [ ] **Indonesian vs Sundanese confusion** — Short Indonesian sentences misdetect as Sundanese; improve profiles with larger training corpus (minimum 10KB per language)
- [ ] **Malay vs Indonesian confusion** — Very closely related; add differentiating bi-grams (e.g., "ny" patterns, "daripada" vs "dari")
- [ ] **Confidence scores not normalized** — Distance-based confidence doesn't sum to 1.0; implement proper normalization
- [ ] **Empty text handling inconsistency** — `detect("")` returns nil, `detect_all("")` returns []; standardize to return nil/[] consistently
- [ ] **Configuration validation** — `min_confidence` should be clamped to 0.0..1.0, `ngram_range` should validate start <= end

### Add
- [ ] **Short text mode** — Enhanced detection for texts < 20 characters using character frequency + script detection fallback
- [ ] **Script detection** — Detect writing system first (Latin, Cyrillic, Arabic, CJK, Hangul, Devanagari, Thai) to narrow candidates
- [ ] **Batch detection** — `LinguaRuby.detect_batch(texts)` for processing arrays efficiently (share profile loading)

### Test
- [ ] Accuracy benchmark: 100 sentences per language, target >90% for each
- [ ] Short text detection (5-15 characters)
- [ ] Mixed-script text (e.g., "Hello 世界")
- [ ] Numbers-only, punctuation-only, emoji-only inputs
- [ ] Profile loading error scenarios (missing file, corrupt JSON)
- [ ] Thread safety of default detector singleton

---

## v0.2.0 — 50+ Languages & Multi-Script

### Add: Languages (40 more)
- [ ] **European**: French, German, Spanish, Portuguese, Italian, Russian, Turkish, Polish, Swedish, Danish, Norwegian, Finnish, Czech, Romanian, Hungarian, Greek, Ukrainian, Bulgarian, Croatian, Serbian, Slovak, Slovenian, Lithuanian, Latvian, Estonian
- [ ] **Asian**: Thai, Vietnamese, Tagalog, Hindi, Bengali, Tamil, Telugu, Urdu, Persian, Hebrew
- [ ] **African**: Swahili, Amharic, Yoruba, Hausa, Zulu
- [ ] Generate profiles from Wikipedia dumps (minimum 50KB corpus per language)

### Add: Features
- [ ] **Mixed-language detection** — `detect_segments(text)` returns `[{text: "Hello", lang: :en}, {text: "世界", lang: :zh}]`
- [ ] **Profile quality scoring** — Report profile completeness/reliability per language
- [ ] **Custom profile loading** — `LinguaRuby.add_profile(:custom_lang, ngrams_hash)` for domain-specific languages
- [ ] **Confidence calibration** — Map raw distances to calibrated probabilities using sigmoid function

### Refine
- [ ] **Profile compression** — Reduce JSON profile sizes (currently ~15KB each, target ~5KB with binary format)
- [ ] **Detection speed** — Cache normalized text n-grams, lazy-load profiles only for requested languages
- [ ] **Update gemspec description** — Change "50+ languages" to match actual count

### Test
- [ ] Accuracy benchmark across all 50+ languages
- [ ] Profile generation script (reproducible from corpus)
- [ ] Memory usage with all profiles loaded
- [ ] Detection latency (target <1ms for 100-char text)

---

## v0.3.0 — Ecosystem Integration

### Integrate: guardrails-ruby
- [ ] `GuardrailsRuby::Checks::LanguageCheck` — Block/warn if input not in expected language
- [ ] Configuration: `allowed_languages: [:id, :en]`, `on_violation: :warn`

### Integrate: pattern-ruby
- [ ] Language-aware pattern routing — `Pattern.new("*", language: :id)` routes to Indonesian intent router
- [ ] Auto-detect and tag incoming messages with language before pattern matching

### Integrate: sastrawi-ruby
- [ ] Only apply Indonesian stemming when `LinguaRuby.detect(text).language == :id`
- [ ] Language-conditional preprocessing pipeline

### Integrate: rag-ruby
- [ ] Select language-appropriate embedding model based on detected language
- [ ] Language tag in document metadata for filtered retrieval

### Add
- [ ] **Rails integration** — `LinguaRuby::Rails::Railtie` with auto-configuration
- [ ] **ActiveRecord scope** — `Document.where_language(:id)` with stored detection results

---

## v1.0.0 — Production Ready

### Refine
- [ ] Binary profile format for faster loading
- [ ] Thread-safe lazy initialization
- [ ] Statistical confidence intervals
- [ ] Comprehensive accuracy report (precision/recall per language)
- [ ] API stability guarantee
