# ML API Integration Handoff — final unified candidate

## Current runtime contract

- **Sentiment primary:** Python FastAPI using the approved V2 Binary Word TF-IDF JSON artifact.
- **Sentiment fallback:** Java `SentimentService` (V2 first, original V1 fallback).
- **Behavior:** Java `BehaviorPredictionService` using Behavior SVM K5 RBF and the 59-feature contract.
- **Legacy Python Behavior:** the old Phuoc V4D endpoint is disabled (HTTP 410) and must not be used as a K5 fallback.
- **No Shadow mode:** the probe class introduced in an intermediate assistant-created candidate was removed. Do not refer to Shadow as a Phuoc-authored feature.

## API configuration

- `ML_SERVICE_MODE=PRIMARY` by default.
- `ML_SERVICE_MODE=OFF` bypasses Python and uses Java Sentiment V2/V1.
- `ML_SERVICE_BASE_URL=http://127.0.0.1:8000`.
- `ML_SERVICE_TIMEOUT_MS=800`.

The Java client validates the response label, numeric code, finite non-negative decision margin and exact approved model version. A timeout, connection error, non-200 response or contract mismatch falls back to Java. The circuit breaker opens after three consecutive failures for 30 seconds and permits one half-open request.

## Active Python model

The API reads the same artifact as Java:

`src/main/resources/models/sentiment_svm_v2_candidate.json.gz`

SHA-256:

`8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312`

The old Phuoc `.pkl` models remain in the project for provenance but are not loaded by the current API.

## Windows setup

From the project root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt
.\run_ml_service.ps1
```

Start Tomcat TEST with the `DB_*` environment variables and `ML_SERVICE_MODE=PRIMARY`. Set `ML_SERVICE_MODE=OFF` to test Java-only Sentiment fallback.

## Database TEST

1. Restore a disposable clone named exactly `Technomous_DB_BEHAVIOR_TEST`.
2. Back it up before applying scripts.
3. Run `database/behavior_svm_k5_sessionization_migration_TEST.sql`.
4. Run `database/sentiment_inference_source_migration_TEST.sql`.
5. Never run TEST migrations against `Technomous_DB` or production.

The Sentiment migration adds/creates `FeedbackAnalysis.inference_source`, allowing `PYTHON_API` or `IN_JVM`. Historical rows are labelled `IN_JVM` because their original inference source cannot be reconstructed reliably.

## Boundaries and research gaps

- Behavior K5 remains Java-only; do not enable the old Python V4D predictor as a replacement.
- Do not replace Sentiment V2 Binary exp1 with Round70/NBSVM without a separately reviewed artifact, matching preprocessing and parity evidence.
- `ml/train_sentiment_svm.py` is the historical V1 trainer, not the exact Binary exp1 trainer.
- The final K5 Python 59-feature builder/trainer and full 59-feature matrices are not present in the supplied A–Z package.
- Maven, SQL Server TEST migration, Tomcat and browser E2E must be verified on the user's Windows environment before acceptance.
