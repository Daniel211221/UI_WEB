# UI_WEB — R3_FINAL

**Baseline:** `UI_WEB-main_Integrated_PreGit`\
**Runtime target:** Sentiment SVM V2 + Behavior SVM K5 RBF + Python Sentiment API\
**Release branch:** `R3_FINAL` (based on `support/phuoc` commit `67371752a0dbe835ce567b7ae801f6d56afec489`).

**Verification on Windows 11 / JDK 21:** Maven tests PASS (49/49), WAR package PASS, required WAR entries PASS. Fresh SQL installation and post-overlay Tomcat/browser E2E still require verification as documented below. This is a class/demo release, not production approval.

This project preserves the supplied PreGit web application and combines its current Sentiment V2 Java model, the Behavior SVM K5 Java runtime, and the adapted FastAPI Sentiment V2 service. Do not treat ZIP creation or unit/smoke tests as full system acceptance.

## Quick start for teammates

1. Clone the group repository and checkout branch `R3_FINAL`.
2. Check shared assets in `src/main/webapp/images/`; see `docs/release/SHARED_IMAGES_REQUIREMENT_VI.md` for the missing logo/slider asset.
3. Run `database/INSTALL_R3_FINAL.sql` once in SSMS to create a new `Technomous_DB_R3_FINAL` database.
4. Run `database/VERIFY_R3_FINAL_READ_ONLY.sql` and inspect all table/hash/seed/FK outputs.
5. Read `docs/release/DEMO_ACCOUNTS_R3_FINAL_VI.md` for website demo accounts.
6. Configure SQL credentials using `tools/Set-R3-Final-Environment.ps1`, start Python Sentiment API, build and deploy the WAR as described in `docs/release/SETUP_R3_FINAL_VI.md`.

The fresh installer intentionally refuses to overwrite an existing `Technomous_DB_R3_FINAL` database. It does not alter any existing local TEST database.

## 1. Runtime ownership

| Function | Primary | Fallback / boundary |
|---|---|---|
| Sentiment | Python FastAPI using the shared V2 Binary Word TF-IDF artifact | Java Sentiment V2; Java V1 if V2 cannot load/infer |
| Behavior | Java Behavior SVM K5 RBF, 59 features | No Python Behavior predictor; the old Phuoc V4D endpoint returns HTTP 410 |
| Web/business logic | Existing Java Web application | PreGit visual design retained |
| Database | SQL Server through Java DAOs | TEST-only migrations below |

`ML_SERVICE_MODE=PRIMARY` is the default. `ML_SERVICE_MODE=OFF` bypasses Python and uses Java Sentiment V2/V1. There is no Shadow mode in this candidate. The old Python `.pkl` predictors remain as provenance only; they are not loaded in the active API path.

The Java API client accepts a Sentiment response only after validating label, numeric code, finite non-negative margin, exact model version, and the pinned artifact SHA-256. HTTP 422 for an input with no terms in the V2 vocabulary is an expected Java-fallback case and does not count as an API availability failure. Transport, non-200 service errors, malformed response, or contract mismatch fall back to Java. The circuit breaker opens after three consecutive failures for 30 seconds, then permits one half-open probe.

## 2. Sentiment SVM

- Runtime model: `svm-vietnamese-binary-word-tfidf-exp1-20261119`.
- Algorithm: LinearSVC One-vs-Rest.
- Features: binary word TF-IDF unigram–trigram.
- Shared artifact: `src/main/resources/models/sentiment_svm_v2_candidate.json.gz`.
- Artifact SHA-256: `8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312`.
- Java fallback: original V2 Java inference, then V1 `svm-uit-visfd-1.0.0` if V2 is unavailable or cannot infer.
- Python inference: `ml_service/app/sentiment_v2_json.py`, loading the same artifact and returning version/hash in its response.
- `FeedbackAnalysis.inference_source` records `PYTHON_API` or `IN_JVM` after the TEST migration.

Research limitation: the exact dedicated trainer for Binary exp1 is not in this handoff. `ml/train_sentiment_svm.py` remains the historical V1 trainer and must not be used to claim exact V2 reproduction. UIT-ViSFD is smartphone ABSA with a `GENERAL` aspect label, not a laptop overall-sentiment gold set.

## 3. Behavior SVM K5 RBF

- Model version: `behavior-svm-k5-rbf-59f-20261123`.
- Java runtime: `src/main/java/service/BehaviorPredictionService.java`.
- Resource: `src/main/resources/models/behavior_svm_k5_rbf_59.bin.gz`.
- Contract: 59 ordered features (27 current-prefix + 32 strictly-prior visitor-history); class order `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE`.
- K5 uses up to five `PRODUCT_VIEW` / `ADD_TO_CART` prefix events. `PURCHASE` is a target/outcome, not a prefix feature.
- New Behavior session begins only when inactivity gap is **greater than 30 minutes**; exactly 30 minutes remains the same session. Logout does not close a Behavior session.
- Persistent visitor identity is independent of login `HttpSession`; static resources are excluded from visitor-cookie initialization.
- `REMOVE_FROM_CART`, `CART_VIEW`, `CHECKOUT_START` are auxiliary telemetry and do not change the K5 session clock or feature vector.
- Prior history only includes completed K5 sessions strictly before the current session and separated by more than 30 minutes. Overlap or SQL history failure skips prediction; it is not converted into a fake cold-start.
- Existing historical behavior rows are preserved as legacy; no heuristic deduplication of historical events is performed.
- The old Phuoc Python V4D Behavior endpoint is disabled with HTTP 410. Do not re-enable it as a K5 fallback.

Research limitation: 200 Java/Python parity vectors validate inference from a supplied 59-dimensional vector onward. The final K5 Python feature builder/trainer and complete 59-dimensional train/validation/test matrices were not supplied, so raw-event-to-vector reproducibility is not established.

## 4. Reliability changes in this candidate

- Product detail view is persisted server-side in `DetailServlet` before the detail JSP is returned; K5 prediction is submitted asynchronously to a bounded-purpose executor with up to three short retries. This prevents a browser page-view request from racing a later add-to-cart action on the same page.
- Canonical event writes use UUID-derived idempotency keys; `PURCHASE` uses the committed order ID.
- Re-submitting an already accepted canonical prefix event can retry K5 prediction. Prediction persistence is guarded by session revision and a per-session SQL application lock; an older feature snapshot cannot overwrite a newer revision.
- Cart add, quantity update, and delete use action IDs and session-scoped serialization. Authenticated cart state is published to `HttpSession` only after the database operation reports success. Same-action AJAX/navigation retries do not mutate the cart twice within the same `HttpSession`.
- API circuit success is recorded only after the complete Sentiment V2 response contract is validated. Repeated HTTP 200 responses with the wrong model version/hash count as failures; expected no-vocabulary HTTP 422 falls back without opening the circuit.

Known cart idempotency limit: `CartActionRegistry` is stored in one `HttpSession` (up to 1,024 recent actions, 24-hour expiry). It is not a durable shared SQL ledger. The tested design is scoped to the current single-Tomcat deployment and same-session browser retries; multi-node deployment, lost-session recovery, or process-crash exactly-once semantics require a shared SQL idempotency ledger in the same transaction as cart mutation.

## 5. Python API setup (Windows)

Use Python 3.11 as the documented runtime. From the project root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt
.\run_ml_service.ps1
```

The service binds to `127.0.0.1:8000` by default. Verify:

- `GET http://127.0.0.1:8000/health`
- `POST /api/classify-review` with JSON body `{"text":"Sản phẩm rất tốt, pin trâu"}`.
- `POST /api/predict-behavior` intentionally returns HTTP 410; Behavior K5 runs in Java.

`ml_service/requirements-api.txt` is the active runtime dependency file. Legacy predictor source, `.pkl` artifacts, and legacy benchmark files are retained for provenance, not active inference.

## 6. Java / database configuration for R3_FINAL

For a new teammate database, use `database/INSTALL_R3_FINAL.sql` and `database/VERIFY_R3_FINAL_READ_ONLY.sql`. The installer creates `Technomous_DB_R3_FINAL` and includes the base schema, `PasswordResetTokens`, `FeedbackAnalysis.inference_source`, K5 visitor/sessionization tables, idempotency fields/indexes, and demo seed. Run it once in SSMS against `master`; do not run the older TEST migrations as additional steps after the fresh installer. Read `docs/release/SETUP_R3_FINAL_VI.md` for complete instructions.

Configure Tomcat with `DB_URL`, `DB_USER`, and `DB_PASSWORD` in its process environment. The helper `tools/Set-R3-Final-Environment.ps1` prompts for SQL login/password without writing secrets to a file. The expected new-install URL is:

```text
DB_URL=jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB_R3_FINAL;encrypt=false;trustServerCertificate=true;
DB_USER=<SQL application login>
DB_PASSWORD=<entered locally; never commit>
ML_SERVICE_MODE=PRIMARY
ML_SERVICE_BASE_URL=http://127.0.0.1:8000
ML_SERVICE_TIMEOUT_MS=800
```

The SQL installer does not create a SQL Server login. A database administrator must grant the chosen application login read/write access to `Technomous_DB_R3_FINAL`. Do not store SQL or SMTP credentials in source, ZIP, README, or Git. To avoid SQL Server error 1785 from multiple cascade paths, `CustomerBehaviorAuxEvent.user_id` uses `NO ACTION`; handle auxiliary rows before any future hard-delete of a User.

The previous standalone files ending in `_TEST.sql` are for older disposable TEST database migrations and have explicit database guards; they are not part of the new teammate fresh-install sequence. The historical `feedback_sentiment_svm.sql` script targeting `Technomous_DB` is archived under `docs/history/legacy-sql/` and must not be run.

`DBContext` uses HikariCP 5.1.0. It leases one physical pooled connection per servlet request thread; `DatabaseConnectionFilter` releases it after the request, and the behavior worker releases its own thread-scoped connection. `DB_USER` and `DB_PASSWORD` are required.


## 7. Restored admin analytics and product aspect highlights

- `GET /api/admin/behavior-chart` now reports current K5/sessionization-v2 analytics through `BehaviorAnalyticsDAO`; stale prediction revisions and post-purchase predictions are excluded by the DAO's existing eligibility query. The chart is not a replay of Phuoc's legacy Python V4D outputs.
- `GET /api/admin/sentiment-chart` reports laptop-brand distribution from `FeedbackAnalysis`, using `final_label` (administrator override) first and otherwise the current Sentiment SVM `predicted_label`. Only valid POSITIVE/NEUTRAL/NEGATIVE rows are counted.
- `detail.jsp` shows the five Aspect Highlights categories previously present in Phuoc's project. Aspect detection remains keyword-based, not an ABSA model. Sentiment comes from the effective Sentiment SVM/admin label; only when no effective label exists does the code fall back to rating (4–5 positive, 1–2 negative, 3 neutral). Neutral mentions are not added to positive/negative counts. Each aspect is counted at most once per review.
- Both admin charts poll every five seconds while the page is visible and allow manual refresh/pause. Chart.js is loaded from a CDN; if unavailable, the page displays a status warning rather than silently claiming the chart rendered.

These additions require the existing R3 K5 and Sentiment TEST schemas/migrations. No additional SQL migration is introduced by this patch. Validate the exact database schema and all three UI features on the disposable TEST database before accepting the patch.

## 8. Build and run

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd package
```

Only deploy the generated WAR to Tomcat 11 after both commands report `BUILD SUCCESS`. WAR output: `target/UI_WEB-1.0-SNAPSHOT.war`. Keep `target/` and WAR artifacts out of Git; `.gitignore` already excludes both. Start Tomcat from the PowerShell process that contains the `DB_*` environment variables or define the same variables in the Tomcat service/run configuration.

Sentiment V2 API uses Python 3.11 and `ml_service/requirements-api.txt`; start it with `run_ml_service.ps1`. Behavior SVM K5 RBF runs in Java, not in Python. See `docs/release/SETUP_R3_FINAL_VI.md`.

## 9. Verification status for R3_FINAL

| Check | Result | Scope / limitation |
|---|---|---|
| Full Maven `clean test` on user Windows/JDK 21 | PASS | 49 tests; 0 failures; 0 errors; 0 skipped; BUILD SUCCESS (2026-12-02). |
| Maven `package` | PASS | BUILD SUCCESS; WAR 489,502,202 bytes (466.83 MiB). |
| WAR required class/model entries | PASS | 1,095 archive entries; all 10 required class/model paths found. |
| WAR filename scan | No suspicious filename match | Heuristic filename scan only; not a full binary secret audit. |
| Git ignore | PASS | `target/UI_WEB-1.0-SNAPSHOT.war` and `/target/` are ignored. |
| Source working-tree size | 447.64 MiB | Excludes `.git` and `target`; includes 864 existing images (~433.08 MiB); not a remote clone/history size. |
| SQL Server fresh installer | NOT RUN | `database/INSTALL_R3_FINAL.sql` was statically reviewed and aligned with active K5 FK delete actions; run it on a fresh SQL Server before claiming PASS. |
| Read-only database verifier | NOT RUN | Run after installer and review all rows. |
| Tomcat/browser E2E after overlay | NOT RUN | Missing `src/main/webapp/images/Logo -2.png`; obtain shared image from Tú first. |
| Python API on teammate Python 3.11 | NOT RUN | Setup steps are documented; API fallback exists when `ML_SERVICE_MODE=OFF`. |

The Maven test logs included expected negative-contract API warnings (`legacy-v1`, HTTP 503, circuit breaker) within `MlServiceClientTest`; the suite still passed all 49 tests. This does not prove that a standalone Python API is currently running.

Do not claim SQL Server, Tomcat, browser E2E, or new-clone acceptance until those checks have actually been run. Research limitations remain as documented in the model cards and section 11.

## 10. Source preservation and release scope

The file-level manifest is `FINAL_SOURCE_DIFF_MANIFEST.json`. It compares the 218-file clean candidate tree against the supplied 160-file PreGit source ZIP, records 124 byte-identical files, 31 modified baseline paths, 3 historical reports moved into `docs/history/`, 60 candidate additions, 2 omitted local IDE metadata files, and zero missing application files. It records KEEP/MODIFY/ADD/OMIT status and SHA-256 for every baseline/candidate file. The visual lock evidence is `test-evidence/UI_DESIGN_LOCK_R3_FINAL.json`.

The five changed JSP files retain their inline style blocks byte-for-byte; the project contains no standalone CSS file changes. `admin_behavior.jsp` updates the visible model title/description text from CatBoost to SVM and reads the K5 `probabilities` field; this is a content/technical label correction, not a layout/style change. Other JSP changes in this scope wire request IDs, tracking, or cart retry behavior. Browser visual verification still awaits the restored image folder.

## 11. Do not claim yet

- Do not claim Maven `BUILD SUCCESS`, WAR generated, SQL Server migration PASS, Tomcat PASS, or browser E2E PASS.
- Do not claim full K5 raw-event-to-59-feature reproducibility.
- Do not claim full Binary exp1 training reproducibility from `ml/train_sentiment_svm.py`.
- Do not claim laptop-domain gold validation for Sentiment V2 based on UIT-ViSFD smartphone `GENERAL` labels.
- Do not claim durable multi-node exactly-once cart semantics from the current HttpSession registry.
