# R3 fixed TEST candidate — acceptance checklist

## 0. Preserve source and interface
- [ ] Keep original PreGit, Phuoc ZIPs and current candidate as separate backups.
- [ ] Extract candidate to a new directory; do not overwrite the originals.
- [ ] Preserve the `src/main/webapp/images/` folder that the user restored from Tú’s `UI_WEB-main` before browser testing; do not overwrite it from Phước/PreGit.
- [ ] Confirm CSS files/inline styles remain unchanged; check `test-evidence/UI_DESIGN_LOCK_R3_FINAL.json`.
- [ ] No visual/browser acceptance claim until real browser testing is complete.

## 1. Java / Maven
- [ ] Open the folder containing `pom.xml` in IntelliJ IDEA.
- [ ] Select JDK 21.
- [ ] Run `mvnw.cmd clean test`; save full log and confirm `BUILD SUCCESS`.
- [ ] Run `mvnw.cmd clean package`; save full log and WAR path/hash.
- [ ] Do not rely on targeted javac-with-stubs as a substitute for Maven/JUnit.

## 2. Database TEST
- [ ] Restore a disposable backup clone named exactly `Technomous_DB_BEHAVIOR_TEST`.
- [ ] Confirm Tomcat `DB_URL`, `DB_USER`, `DB_PASSWORD` point only to TEST.
- [ ] Run `database/behavior_svm_k5_sessionization_migration_TEST.sql` in that database.
- [ ] Run `database/sentiment_inference_source_migration_TEST.sql` in that database.
- [ ] Verify created columns/tables/indexes and run SQL concurrency tests.
- [ ] Do not run either TEST migration against `Technomous_DB`/production.
- [ ] Do not run legacy `database/feedback_sentiment_svm.sql` for TEST setup; it contains `USE [Technomous_DB]`.
- [ ] Preserve all historical behavior rows; verify old rows are excluded from K5 history/dashboard where required.

## 2A. SQL connection pool and request lifecycle
- [ ] Confirm the application logs `TechnomousHikariPool` initialization once.
- [ ] Verify Tomcat environment variables point only to `Technomous_DB_BEHAVIOR_TEST` and include `DB_USER` / `DB_PASSWORD`.
- [ ] Run multiple normal requests and confirm no `Connection is closed` / `connection not available` errors.
- [ ] Verify DAO `PreparedStatement` and `ResultSet` scopes close correctly on success and exceptions.
- [ ] Verify transaction methods restore the original `autoCommit` value after both commit and rollback.
- [ ] Verify the async Behavior K5 worker releases its thread-scoped connection after success, retry exhaustion, and interruption.
- [ ] Verify Tomcat undeploy stops the K5 executor and closes the Hikari pool without a lingering worker thread.
- [ ] Perform a moderate request burst and inspect Hikari active/idle/pending metrics or logs; no SQL Server load test has been performed in the patch environment.

## 3. Python Sentiment API
- [ ] Use Python 3.11 virtual environment.
- [ ] Install `ml_service/requirements-api.txt`.
- [ ] Start `run_ml_service.ps1`; verify `/health` shows approved Sentiment V2 version and SHA.
- [ ] Verify Sentiment endpoint returns HTTP 200 and valid label/code/margin/version/hash.
- [ ] Verify OOV request returns 422 and Java fallback works without opening circuit.
- [ ] Verify old Python Behavior V4D endpoint returns HTTP 410.
- [ ] Stop API and verify Java V2/V1 fallback; set `ML_SERVICE_MODE=OFF` and verify Java-only route.

## 4. Behavior SVM K5
- [ ] Verify model `behavior-svm-k5-rbf-59f-20261123` loads from classpath.
- [ ] Verify 59 feature order and class order.
- [ ] Test gap 29:59.999, 30:00.000 and 30:00.001.
- [ ] Verify logout/login within 30 minutes does not close Behavior session.
- [ ] Verify only canonical model events affect K5 session clock/features.
- [ ] Verify visitor history has no overlap/future event and SQL failure does not become fake cold-start.
- [ ] Verify two concurrent events for one visitor do not create multiple open K5 sessions.
- [ ] Verify prediction revision prevents stale snapshot from being latest.
- [ ] Verify duplicate event action can retry prediction without duplicate event.

## 5. Cart and browser flows
- [ ] Add to cart via detail page; verify one cart mutation.
- [ ] Simulate lost AJAX response then navigation fallback using the same action ID; verify no second increment.
- [ ] Test header add-to-cart.
- [ ] Test `process-cart` plus/minus/delete with repeated same action ID.
- [ ] Test guest and authenticated carts.
- [ ] Test checkout/order creation/stock update.
- [ ] Record the known limitation: CartActionRegistry is one-HttpSession/one-Tomcat, not durable or multi-node.

## 6. Sentiment regression and dashboard
- [ ] Verify `/api/admin/behavior-chart` uses current K5 sessionization-v2 data and excludes stale revisions/post-purchase predictions.
- [ ] Verify `/api/admin/sentiment-chart` groups valid current Sentiment SVM effective labels by laptop brand; admin final labels take precedence.
- [ ] Verify both chart endpoints reject non-admin roles and return a controlled unavailable response when required schema is missing.
- [ ] Verify each dashboard chart refreshes, pauses, and resumes when page visibility changes.
- [ ] Verify product Detail shows the five keyword-based Aspect Highlights using effective Sentiment SVM/admin labels; test rating fallback only when no effective label exists.
- [ ] Verify the Aspect Highlights copy clearly says keyword-based and is not represented as a trained ABSA model.
- [ ] Submit synthetic POSITIVE/NEGATIVE/NEUTRAL review examples.
- [ ] Verify `inference_source` stores `PYTHON_API` or `IN_JVM` after TEST migration.
- [ ] Verify API timeout/contract mismatch falls back to Java.
- [ ] Verify model version and decision margin are stored correctly.
- [ ] Verify admin Sentiment and Behavior screens load with original images restored.

## 7. Final release gate
- [ ] Maven test/package PASS logs saved.
- [ ] SQL Server migration/concurrency PASS logs saved.
- [ ] Tomcat startup and browser E2E logs/screenshots saved.
- [ ] Verify no credentials, `.env`, database dumps, `target`, `.venv`, `__pycache__`, or `.pytest_cache` in release ZIP.
- [ ] Recompute source manifest and ZIP SHA-256.
- [ ] Only then create Git branch/commit and consider push.
