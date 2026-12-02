# R1–R3 RELIABILITY AUDIT — CURRENT R3 STATE

This file supersedes the historical R1/R2/R3 implementation notes from earlier intermediate candidates. The current source of truth is `FINAL_INTEGRATION_REPORT_VI.md` plus this audit.

## Current R1 — product view ordering

- Current active browser path does not send a duplicate asynchronous PRODUCT_VIEW from `detail.jsp`.
- `DetailServlet` assigns one UUID and persists PRODUCT_VIEW before forwarding the detail page.
- Prediction runs asynchronously in a background executor with up to three short retries; page rendering does not wait for the inference/store task.
- `BehaviorEventServlet` remains a narrow POST endpoint for explicit/compatible PRODUCT_VIEW telemetry, but the current detail page uses server-side tracking.

## Current R2 — canonical event and prediction retry

- Canonical model event keys are idempotent and validated against visitor/event/product/order/quantity/event-data identity. `cart_value` is excluded from identity because it is mutable cart state.
- An already existing canonical prefix event may cause the current prediction revision to be recomputed.
- `prediction_revision` changes when one of the first five view/cart events changes.
- Feature extraction captures a revision; prediction persistence checks the current revision under a session lock and refuses stale snapshots.
- SQL history errors and detected overlap skip prediction rather than fabricate an empty visitor history.

## Current R3 — cart operation retry

- `AddToCartServlet` and `ProcessCartServlet` require an action UUID and synchronize the full inspect/mutate/persist/publish/mark sequence on the user's HttpSession.
- A same-ID retry with the same operation fingerprint does not repeat cart mutation; using the same ID for a different action returns HTTP 409.
- Authenticated cart state is published to session only after CartDAO persistence reports success.
- Telemetry action metadata can be replayed for a retry without repeating the cart mutation.

## API Circuit Breaker fix

- HTTP 200 is not counted as success until the Sentiment V2 response label/code/margin/version/SHA contract is validated.
- HTTP 422 for a review with no V2 vocabulary features triggers Java fallback but does not increment availability failures.
- Repeated service/transport/contract errors open the circuit after three consecutive failures for 30 seconds; one half-open request is allowed.

## UI lock

- No CSS source file was changed.
- Inline style blocks in the five modified JSP files are byte-identical to PreGit.
- `admin_behavior.jsp` updates only technical model text/data mapping to represent SVM K5; it does not change the layout/style.
- Other JSP changes are hidden fields/JavaScript request tracking and idempotency wiring.
- Browser visual E2E remains untested until the original `images/` directory is restored.

## Verified in this environment

- Python API tests: 10 passed, 4 deprecation warnings.
- Uvicorn HTTP smoke: `/health` 200, 3 synthetic class examples, OOV 422, legacy Behavior 410.
- Behavior K5 Java parity: 200/200; max probability error `2.36070767101193e-10`.
- Sentiment V2 differential reference: 200/200; max margin error 0.
- Targeted JDK 21 compile: PASS using compile-time Servlet/Gson stubs.
- Cart action/session smoke: 32 same-ID tasks -> one mutation in the harness.
- API circuit smoke: valid response, bad version, 422, 503 paths PASS in an isolated JDK 21 HttpServer harness using Gson stubs.
- JSP JavaScript syntax: 5/5 normalized inline blocks pass Node `--check`.

## Not verified

- Full Maven/JUnit build, WAR package.
- Actual SQL Server TEST migration, locking, transaction and concurrency.
- Tomcat/browser E2E.
- Multi-node or process-crash durable cart idempotency. `CartActionRegistry` is HttpSession-scoped (1,024 entries/24h).
- Full Behavior raw-event-to-59-feature reproducibility; final training builder/trainer/matrices were not supplied.

## Release decision

Keep as an R3 fixed TEST candidate. Do not push to `main` or call accepted until Windows Maven, SQL Server TEST, Tomcat and browser E2E pass with saved logs.
