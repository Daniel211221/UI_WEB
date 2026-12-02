# R3 Behavior AppLock Fix Patch v3 — Prediction DAO

## Why this patch exists

The v2 patch fixed the transaction bootstrap in `BehaviorTrackingDAO.recordModelEvent()` (visitor/event lock). The live v2 runtime log then showed that `BehaviorPredictionDAO.insertPrediction()` still failed independently:

`Không lấy được prediction lock ... (sp_getapplock=-999)`

`BehaviorPredictionDAO` has its own transaction-owned application lock (`BehaviorK5Prediction:<sessionId>`). It used `Connection.setAutoCommit(false)` and immediately executed `sp_getapplock`, without calling the v2 `SqlServerTransactionBootstrap` helper. The same SQL Server/JDBC behavior therefore remains on this second path.

## Change

This patch changes only:

`src/main/java/dal/BehaviorPredictionDAO.java`

It invokes the already-installed v2 helper immediately after `connection.setAutoCommit(false)` and before `acquirePredictionLock(sessionId)`:

`SqlServerTransactionBootstrap.beginExplicitTransactionForApplicationLock(connection);`

The helper normalizes `IMPLICIT_TRANSACTIONS` and creates/verifies exactly one explicit T-SQL transaction. The existing prediction lock resource, lock mode, lock owner, timeout, revision checks, duplicate protection, feature snapshot, INSERT, commit, rollback, and auto-commit restoration are otherwise unchanged.

## Preconditions

Apply this patch on top of R3 with AppLock Fix Patch v2 already applied. The following file must already exist:

`src/main/java/dal/SqlServerTransactionBootstrap.java`

Do not apply this patch to the pre-v2 source by itself.

## Deliberately unchanged

- Strict session timeout / inactivity policy (30 minutes).
- Visitor identity and event sessionization.
- Behavior SVM K5 RBF and its 59 features/artifact.
- Prediction revision checks and stale-prediction protection.
- Prediction idempotency/duplicate snapshot handling.
- Lock resource format `BehaviorK5Prediction:<sessionId>`.
- `Exclusive` / `Transaction` / 10-second lock timeout.
- Sentiment SVM, UI, images, database schema, and migrations.

## Apply

1. Back up the current R3 project folder.
2. Confirm v2 is present (`SqlServerTransactionBootstrap.java` exists in the R3 source).
3. Extract this ZIP to a temporary folder.
4. Copy the contents of the extracted patch folder into the R3 project root (the folder containing `pom.xml`).
5. Merge `src` and replace `src/main/java/dal/BehaviorPredictionDAO.java` when prompted.
6. Run `./mvnw clean test` (Windows PowerShell: `./mvnw.cmd clean test`). The existing suite should remain at 38 tests unless the project has acquired additional tests.
7. Run `./mvnw.cmd clean package`.
8. Inspect the WAR, then deploy to TEST with a rollback backup.
9. Verify both the canonical `PRODUCT_VIEW` event and its prediction row in the TEST database. Confirm no prediction-lock `sp_getapplock=-999`, and verify transaction/connection cleanup.

## Verification status

This patch is a narrowly scoped source change derived from the observed runtime failure and the already demonstrated v2 transaction-bootstrap behavior. It has not yet been compiled or run through the user's local Maven suite or Tomcat end-to-end flow. Do not claim runtime success until the user completes those checks.
