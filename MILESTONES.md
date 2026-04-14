# lingua-ruby — Milestones

> **Source of truth:** https://github.com/johannesdwicahyo/lingua-ruby/milestones
> **Last synced:** 2026-04-14

This file mirrors the GitHub milestones for this repo. Edit the milestone or issues on GitHub and re-sync, do not hand-edit.

> The gem is published to RubyGems.org as **`langdetect-ruby`** (the directory name `lingua-ruby` is preserved for historical reasons).

## v1.0.0 (**open**)

_Production ready: binary profile format, thread-safe initialization, statistical confidence intervals, comprehensive accuracy report, API stability guarantee_

- [ ] #21 Binary profile format for faster loading
- [ ] #22 Thread-safe lazy initialization
- [ ] #23 Statistical confidence intervals
- [ ] #24 Comprehensive accuracy report (precision/recall per language)
- [ ] #25 API stability guarantee

## v0.3.0 (**open**)

_Ecosystem integration: guardrails-ruby language check, pattern-ruby language routing, sastrawi-ruby conditional stemming, rag-ruby language-aware embeddings, Rails integration_

- [ ] #16 guardrails-ruby: LanguageCheck integration
- [ ] #17 pattern-ruby: Language-aware pattern routing
- [ ] #18 sastrawi-ruby: Conditional Indonesian stemming
- [ ] #19 rag-ruby: Language-aware embedding model selection
- [ ] #20 Add Rails integration (Railtie + ActiveRecord scope)

## v0.2.0 (**closed**)

_50+ languages & multi-script: 40 new language profiles, mixed-language detection, profile quality scoring, custom profiles, confidence calibration, profile compression, detection speed optimization_

- [x] #1 Add 25 European language profiles
- [x] #2 Add 10 Asian language profiles
- [x] #3 Add 5 African language profiles
- [x] #4 Profile generation from Wikipedia dumps
- [x] #5 Add mixed-language detection (detect_segments)
- [x] #6 Add profile quality scoring
- [x] #7 Add custom profile loading
- [x] #8 Add confidence calibration with sigmoid function
- [x] #9 Profile compression to reduce size
- [x] #10 Optimize detection speed with caching and lazy loading
- [x] #11 Update gemspec description to match actual language count
- [x] #12 Accuracy benchmark across all 50+ languages
- [x] #13 Profile generation script (reproducible from corpus)
- [x] #14 Test memory usage with all profiles loaded
- [x] #15 Test detection latency (target <1ms for 100-char text)

## v0.1.1 (**closed**)

_Bug fixes & accuracy: Indonesian/Sundanese confusion fix, Malay/Indonesian disambiguation, confidence normalization, empty text handling, configuration validation, short text mode, script detection, batch detection_

_No issues._ (0 open, 0 closed reported)
