# Model card — Sentiment SVM Binary Word TF-IDF exp1

## Mục đích

Candidate phân loại cảm xúc review tiếng Việt thành `NEGATIVE`, `NEUTRAL`, `POSITIVE` cho luồng Sentiment SVM của website. Đây là candidate nghiên cứu/tích hợp thử, không phải bằng chứng đã nghiệm thu production.

## Artifact

- Version: `svm-vietnamese-binary-word-tfidf-exp1-20261119`
- Algorithm: LinearSVC one-vs-rest
- Train: 4.853 review UIT-ViSFD strict direct `GENERAL`
- Features: binary Word TF-IDF unigram–trigram; `min_df=3`; `max_df=0.98`; max 60.000 features
- `C=0.25`
- Neutral class-weight multiplier: 2.0
- Neutral decision offset: 0
- No char / accent-fold feature channels in this specific candidate.
- The V2 feature-mode identifier remains `word_char_accentfold_v2` for compatibility with the shared V2 Java/Python inference schema; the vocabulary itself contains word features (`w:`) only.

## Điểm phát triển (không phải Test)

- Repeated 5-fold CV, 5 seeds, Train-only: Binary exp1 Macro-F1 75,82% vs 74,90% V2.4.2; Neutral F1 45,05% vs 42,46%.
- Dev confirmation (n=687): Accuracy 94,18%; Macro-F1 82,45%; Negative F1 90,91%; Neutral F1 59,65%; Positive F1 96,80%.
- Java/Python prediction parity on Dev: 687/687 with a test-only Gson replacement.

UIT Test was intentionally not loaded for selecting this candidate. It must not be described as having passed final test or as proven superior to production V1.

## Production fallback

The integration service loads the exact original V1 website model alongside V2. V2 is tried first by default. If V2 cannot be loaded or throws at inference, the service uses V1. Set `sentiment.model.v2.enabled=false` (or `SENTIMENT_MODEL_V2_ENABLED=false`) to force V1.

## Known limitations

- No human-verified laptop gold benchmark yet.
- No independent new holdout for this Binary exp1 candidate; the previously used UIT Test is not reused for candidate selection.
- The current Dev Neutral support is only 34 examples; Neutral F1 has substantial uncertainty.
- FPTShop data rights require confirmation before redistribution/production deployment.
- Production Gson parsing, full Maven WAR build and Tomcat/SQL Server integration must be validated in `UI_MOI_NHAT`.
