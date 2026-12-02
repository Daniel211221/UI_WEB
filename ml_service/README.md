# Technomous ML Service — final integrated contract

## Runtime ownership

- **Sentiment:** Python FastAPI loads the exact `sentiment_svm_v2_candidate.json.gz` artifact also used by Java `SentimentService`.
- **Java fallback:** if the API is unavailable, times out, returns an invalid contract, has no usable vocabulary feature, or reports a different model version, Java runs its own V2-first/V1-fallback path.
- **Behavior:** Behavior SVM K5 RBF runs directly in Java. The old Phuoc Python V4D endpoint is disabled (HTTP 410). The old `.pkl` predictors and files are retained only as historical source material and are not loaded by the active FastAPI application.
- **No Shadow mode:** Shadow/probe code was assistant-added in an intermediate candidate and has been removed. The supported modes are `PRIMARY` and `OFF`.

## Start on Windows

Run from the directory containing `pom.xml`:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt
.\run_ml_service.ps1
```

The service binds only to `127.0.0.1:8000`.

Check:

- `GET http://127.0.0.1:8000/health`
- `POST http://127.0.0.1:8000/api/classify-review` with `{"text":"Máy dùng ổn, pin tốt"}`
- `POST http://127.0.0.1:8000/api/predict-behavior` returns HTTP 410 by design; Behavior K5 is Java-only.

## Java configuration

- `ML_SERVICE_MODE=PRIMARY` (default): Python Sentiment V2 is primary; Java Sentiment V2/V1 is the fallback.
- `ML_SERVICE_MODE=OFF`: bypass Python and use Java Sentiment V2/V1 directly.
- `ML_SERVICE_BASE_URL=http://127.0.0.1:8000`
- `ML_SERVICE_TIMEOUT_MS=800`

Java accepts only the approved Sentiment V2 model version and validates label/code/margin. The circuit breaker opens after three consecutive API failures for 30 seconds, then allows one half-open request.

## Shared model artifact

The active API loads the same file used by Java:

`src/main/resources/models/sentiment_svm_v2_candidate.json.gz`

Expected SHA-256:

`8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312`

The old Phuoc `sentiment-v1.pkl` and `behavior-v4d.pkl` are not active runtime artifacts.

## Tests

Install test dependencies:

```powershell
.\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-test.txt
.\.venv\Scripts\python.exe -m pytest ml_service\tests -q
.\.venv\Scripts\python.exe tools\sentiment-v2-parity\verify_parity.py
```

The parity script compares the Python implementation with a temporary Java reference harness on synthetic text cases. It is not a replacement for Maven/JUnit tests or Tomcat/SQL Server E2E.

## Important limitations

- `ml/train_sentiment_svm.py` is the old V1 trainer, not the exact trainer that created Binary exp1 V2.
- The final K5 Python feature builder/trainer and complete 59-dimensional train/validation/test matrices were not included in the research handoff.
- Do not claim complete model-training reproducibility based only on the model artifacts and parity fixtures.
