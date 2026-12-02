> **HISTORICAL MILESTONE REPORT — PRE-SENTIMENT-V2 API INTEGRATION.** This document records an earlier Behavior K5 + API candidate. For the current unified Sentiment V2 + Behavior K5 + Python API candidate, read `FINAL_INTEGRATION_REPORT_VI.md` and `README.md`.

# Báo cáo hợp nhất — UI_WEB PreGit + Behavior SVM K5 + Python API Phase 1

## 1. Mục tiêu và nguồn

- Nền tảng duy nhất: `UI_WEB-main_Integrated_PreGit`.
- Thành phần API bổ sung: `UI_WEB-support-phuoc` (nhánh `support/phuoc`), áp dụng có chọn lọc.
- Runtime Behavior mục tiêu: `behavior-svm-k5-rbf-59f-20261123` từ Integration Files Only V2.
- Sentiment: giữ nguyên mô-đun/model hiện có trong PreGit; không tích hợp mô hình Sentiment mới trong lượt này.
- `src/main/webapp/images/` không có trong gói nguồn; người dùng khôi phục nguyên thư mục từ PreGit gốc.

## 2. Thay đổi chính

### Behavior runtime

- `BehaviorPredictionService.java` chạy Java OVO RBF SVM, Platt scaling và Wu–Lin–Weng coupling.
- Thêm `behavior_svm_k5_rbf_59.bin.gz` và 200 parity fixtures.
- `BehaviorSessionPredictionCoordinator` chạy Java K5, không gửi Behavior tới Python V4D cũ.
- Prediction snapshot lưu `probabilities`, feature order/vector và model version.
- Dashboard K5 đọc `probabilities`, vẫn nhận snapshot CatBoost lịch sử qua `softmax_scores` và chỉ tổng hợp K5 session version 2.
- CatBoost D5 resources/docs được giữ làm legacy/rollback reference; không còn là Behavior inference active.

### Tracking/session/history

- Behavior Session độc lập HttpSession, dùng persistent `behaviorVisitorKey`; identity filter bỏ qua CSS/JS/ảnh/font để các request tài nguyên song song không tạo/ghi đè nhiều cookie ở lần truy cập đầu.
- Session mới chỉ khi gap `> 30 phút`; logout không đóng Behavior Session.
- Canonical events: `PRODUCT_VIEW`, `ADD_TO_CART`, `PURCHASE`.
- Auxiliary telemetry: `REMOVE_FROM_CART`, `CART_VIEW`, `CHECKOUT_START`, được lưu riêng và không ảnh hưởng K5 session/features.
- Thêm idempotency key cho event mới; dữ liệu lịch sử không bị deduplicate.
- Thêm transaction-scoped SQL Server `sp_getapplock` theo visitor và filtered unique index chống hai K5 open sessions cùng visitor.
- Visitor history chỉ lấy session version 2 kết thúc cách current start hơn 30 phút; overlap/SQL failure thì skip prediction thay vì giả cold-start.
- Logout không còn gọi close behavior session.
- DBContext triển khai `AutoCloseable`; các Behavior DAO sử dụng trong tracking, prediction và dashboard được đóng connection bằng try-with-resources.

### Python API Phước

- Giữ `ml_service/`, FastAPI, hai legacy `.pkl`, requirements, run scripts, Java HTTP client, circuit breaker và asynchronous shadow probe.
- Default API mode `OFF`; `SHADOW` chỉ gửi Sentiment probe bất đồng bộ và bỏ qua response.
- Python V4D Behavior endpoint còn trong source để bảo toàn gói Phước, nhưng không được gọi bởi luồng Behavior K5.
- Không copy UI, DAO, DBContext HikariCP hoặc model Behavior cũ của Phước.

### Database

- Thêm migration TEST-only `database/behavior_svm_k5_sessionization_migration_TEST.sql`.
- Script chỉ cho phép database có tên chính xác `Technomous_DB_BEHAVIOR_TEST`.
- Existing rows giữ nguyên và được đánh dấu version 1; K5 tạo rows version 2.
- Thêm auxiliary telemetry table, event idempotency columns/indexes và one-open-K5-per-visitor index.
- Không chạy migration trên database chính.

## 3. Các file trọng yếu được sửa

- `README.md`, `.gitignore`, `ML_API_PHASE1_HANDOFF.md`, `PRE_GIT_CHECKLIST.md`.
- `src/main/java/dal/DBContext.java` (thêm đóng connection qua AutoCloseable).
- `src/main/java/controller/LogoutServlet.java`.
- `src/main/java/dal/BehaviorAnalyticsDAO.java`.
- `src/main/java/dal/BehaviorFeatureDAO.java`.
- `src/main/java/dal/BehaviorPredictionDAO.java`.
- `src/main/java/dal/BehaviorTrackingDAO.java`.
- `src/main/java/model/BehaviorFeatures.java`, `BehaviorPrediction.java` (chủ yếu JavaDoc/compatibility updates nếu có).
- `src/main/java/service/BehaviorPersonalizationService.java` (JavaDoc).
- `src/main/java/service/BehaviorPredictionService.java`.
- `src/main/java/service/BehaviorSessionPolicy.java` (mới).
- `src/main/java/service/BehaviorSessionPredictionCoordinator.java`.
- `src/main/java/service/BehaviorTrackingService.java`.
- `src/main/java/service/FeedbackSentimentCoordinator.java` (Sentiment shadow hook tùy chọn; Sentiment Java vẫn authoritative).
- `src/main/java/service/MlServiceClient.java`, `MlServiceShadowProbe.java` (API Phase 1).
- `src/main/webapp/admin_behavior.jsp`, `cart.jsp`, `detail.jsp`, `layout/header.jsp`, `layout/footer.jsp`.
- Test additions/updates: Behavior SVM parity, session boundary, Python client contract.

## 3A. Kiểm kê source so với PreGit gốc

- PreGit gốc có 160 file.
- Bản đóng gói giữ 158 file PreGit; không thiếu file Java/JSP/CSS/JS/config/database của ứng dụng.
- Có 27 file nền được sửa có chủ đích; xem `PHASE1_FILE_AUDIT.json` để biết danh sách.
- Hai mục metadata cục bộ không mang theo: `.ai/mcp/mcp.json` rỗng và `.idea/workspace.xml` chứa đường dẫn workspace trên máy cũ. Các cấu hình IntelliJ portable (JDK 21, Maven project, encoding, repositories) được giữ.
- Có 32 file mới bổ sung (K5 runtime/model/tests, API Phước, migration TEST và tài liệu).
- Các cấu hình IntelliJ portable được giữ; `.ai`, `target`, `out`, `.pytest_cache`, `__pycache__`, `.venv` và `images/` không được đóng gói.

## 4. Kiểm thử đã chạy trong môi trường đóng gói

| Kiểm tra | Kết quả |
|---|---|
| ZIP V2 SHA-256 | PASS |
| K5 model resource load + 59 feature order | PASS |
| Java K5 parity fixture | 200/200 label; max probability abs error `2.36070767101193e-10` |
| Java session policy smoke | 4/4 PASS |
| Java compile Behavior model/DAOs/coordinator với stub Gson compile-time | PASS |
| Java compile BehaviorTrackingService với servlet/model stubs | PASS |
| Java compile AdminBehaviorServlet/LogoutServlet với servlet/model stubs | PASS |
| Inline JS blocks đã chỉnh | PASS (Node syntax check) |
| Python API tests | 10 passed, 0 skipped |
| Maven/JUnit toàn project | CHƯA CHẠY |
| WAR package | CHƯA CHẠY |
| SQL Server TEST migration | CHƯA CHẠY |
| Tomcat/Browser E2E | CHƯA CHẠY |

Python test environment used scikit-learn 1.8.0, while the supplied API requirements pin 1.7.2; tests emitted estimator-version/feature-name warnings. Run tests in a clean pinned environment on Windows before acceptance. Java stub compilation is syntax verification only, not a full Maven compile.

## 5. Những giới hạn không được che giấu

1. Chưa có Maven `BUILD SUCCESS`, WAR, SQL Server migration hoặc Tomcat E2E trên máy Windows.
2. Chưa khôi phục `images/` (khoảng 440 MB theo người dùng) nên chưa nghiệm thu hiển thị ảnh.
3. Chưa có Python K5/59 feature builder cuối, trainer/export script cuối và ma trận 59 chiều train/validation/test. 200 parity cases chỉ chứng minh inference từ feature vector trở đi.
4. Event timestamps được gán bằng SQL Server UTC sau khi lấy khóa visitor; khóa đảm bảo tuần tự hóa ghi trong DB nhưng thứ tự đến khi xử lý có thể khác thứ tự click ban đầu nếu network đảo request. E2E concurrency nên ghi nhận giới hạn này.
5. Xác suất K5 từ benchmark cân bằng chưa hiệu chỉnh theo traffic prevalence thực tế.
6. API Phước hiện chứa legacy Python model artifacts; không dùng chúng làm Behavior K5 hoặc Sentiment cuối.

## 6. Thứ tự kiểm thử trên Windows

1. Giải nén project vào thư mục riêng, mở thư mục `pom.xml` bằng IntelliJ/JDK 21.
2. Khôi phục `src/main/webapp/images/` từ PreGit gốc.
3. Tạo bản sao DB TEST tên `Technomous_DB_BEHAVIOR_TEST`, chạy migration TEST-only sau backup.
4. Cấu hình DB variables cho Tomcat TEST.
5. Chạy `mvnw.cmd clean test` rồi `mvnw.cmd clean package`.
6. Deploy WAR lên Tomcat TEST port 8081.
7. Chạy checklist visitor mới/quay lại, gap 30 phút, logout, auxiliary events, retries, concurrency, SQL failure, prediction, dashboard, checkout và Sentiment regression.
8. Chỉ sau khi có logs và bằng chứng PASS mới lập biên bản nghiệm thu.


## 7. R2/R3 audit follow-up patch (2026-11-24)

- Added `BehaviorEventServlet` for PRODUCT_VIEW telemetry. `DetailServlet` no longer writes a page-view event synchronously; the browser posts one UUID per page load and reuses that UUID on bounded retry.
- `BehaviorTrackingService` now requires a valid idempotency key for canonical model events (PURCHASE keeps order-ID identity), derives a deterministic key without a request-local sequence, and retries K5 inference even when the canonical event insert is a duplicate.
- `BehaviorSessionPredictionCoordinator.predictAndStore` now returns the persistence result, allowing the tracking endpoint to signal retryable failure.
- Duplicate event payload checks no longer compare `cart_value`, because it is a mutable whole-cart snapshot and may legitimately differ during a delayed retry; identity fields remain checked.
- Added `CartActionRegistry`, stored in `HttpSession`, to serialize check/mutate/mark for add-to-cart and prevent the AJAX/navigation fallback with the same UUID from incrementing quantity twice within this single-Tomcat deployment. Reusing one action ID for another product returns HTTP 409.
- `AddToCartServlet` now requires a UUID action ID, builds a cart copy, persists the copy for authenticated users before publishing it into the session, and calls behavior tracking even on duplicate requests so prediction can be retried.
- `CartDAO.saveCartToDatabase` now uses a transaction, closes its statement, and returns success/failure. Existing callers may ignore the returned boolean; AddToCartServlet uses it to avoid publishing an unpersisted authenticated cart.
- Header add-to-cart now shows success only after the server response; its fallback reuses the same URL/action ID.
- Added unit tests for cart-action idempotency registry.

Limitations: the cart-action registry is scoped to one `HttpSession` and one application instance. A multi-node/cluster deployment must move this ledger into a shared SQL table/transaction. SQL Server behavior, actual servlet container retries, browser AJAX fallback, and Maven full-project test/package still require TEST environment verification.


## 8. R1/R2/R3 reliability patch (2026-11-24)

### Implemented changes

1. **R1 — Product-view idempotency**
   - Removed synchronous `trackProductView()` from `DetailServlet`.
   - Added `BehaviorEventServlet` (`POST /behavior-event`), accepting only `PRODUCT_VIEW`, positive `product_id`, and a UUID action ID.
   - `detail.jsp` emits one UUID for each successful page load and posts the event asynchronously. It retries up to two times with the same UUID. This keeps product rendering independent of the telemetry request and makes repeated submission idempotent.

2. **R2 — Prediction recovery on duplicate canonical events**
   - `BehaviorTrackingService` now requires a valid action ID for canonical `PRODUCT_VIEW` and `ADD_TO_CART`; `PURCHASE` uses the committed order ID.
   - Event idempotency keys are deterministic from action UUID + event type + product/order. Repeated submission generates exactly the same key.
   - When `recordModelEvent()` reports an already-existing event, the service still runs `predictAndStore()` for prefix events. `BehaviorPredictionDAO.insertPrediction()` treats an identical snapshot as success, so an already stored snapshot is not duplicated.
   - `BehaviorSessionPredictionCoordinator.predictAndStore()` now returns a boolean result. `trackAddToCart()` performs one bounded same-key retry, then the AJAX path may fall back/retry with the same action UUID.
   - Event duplicate validation still checks visitor, event type, product/order, quantity and event data. It no longer compares `cart_value`, because this is a mutable whole-cart snapshot and can differ on a delayed retry; the first committed snapshot remains stored.

3. **R3 — Add-to-cart AJAX/fallback idempotency**
   - Added serializable, bounded `CartActionRegistry` (1024 most-recent action IDs, 24-hour expiry) in `HttpSession`. `AddToCartServlet` synchronizes on the session across inspect → copy cart → persist → publish session cart → mark action. A repeated same action/product skips the quantity increment; reusing the same action ID for another product returns HTTP 409.
   - `AddToCartServlet` requires a valid UUID `behavior_event_id`. Detail-page add, buy-now, and header add use the same UUID when falling back.
   - `CartDAO.saveCartToDatabase()` now executes its upserts in one JDBC transaction, returns success/failure, and closes its prepared statement. For authenticated users, the copied cart is placed in `HttpSession` only after the DB commit succeeds.
   - Header UI displays success only after a successful server response. If the AJAX response is lost or retryable, navigation fallback reuses the exact same UUID.

### Files changed by this follow-up

- Added: `src/main/java/controller/BehaviorEventServlet.java`
- Added: `src/main/java/service/CartActionRegistry.java`
- Added: `src/test/java/service/CartActionRegistryTest.java`
- Updated: `src/main/java/controller/AddToCartServlet.java`
- Updated: `src/main/java/controller/DetailServlet.java` (removes synchronous product-view tracking)
- Updated: `src/main/java/dal/BehaviorTrackingDAO.java`
- Updated: `src/main/java/dal/CartDAO.java`
- Updated: `src/main/java/service/BehaviorSessionPredictionCoordinator.java`
- Updated: `src/main/java/service/BehaviorTrackingService.java`
- Updated: `src/main/webapp/detail.jsp`
- Updated: `src/main/webapp/layout/header.jsp`
- Updated: `README.md`, `PRE_GIT_CHECKLIST.md`

### Verification performed for this follow-up

| Check | Result | Notes |
|---|---|---|
| Changed Java classes compile with JDK 21 and compile-time Servlet/DAO stubs | PASS | Syntax/linkage check for modified classes; not a full Maven build. |
| CartActionRegistry smoke | PASS, 5 assertions | Includes 32 concurrent same-action submissions protected by the same session lock pattern. |
| CartActionRegistry JUnit test source | Added, 4 tests | Maven/JUnit engine not run in this container. |
| Modified JSP JavaScript fragments | PASS, 3 blocks | Checked with Node.js 22.16.0. |
| Python FastAPI regression | 10 passed | 169 warnings; container scikit-learn 1.8.0 vs required 1.7.2 and feature-name/deprecation warnings. |
| K5 Java/Python parity | 200/200 | Recompiled current K5 model service from this working copy; max probability abs error `2.36070767101193e-10`. |
| Maven full-project test/package | NOT RUN | Maven distribution/dependencies unavailable in this container. |
| SQL Server/Tomcat/browser E2E | NOT RUN | Requires the user's Windows TEST environment. |

### Explicit limitation

`CartActionRegistry` is an in-session ledger and protects retries sharing the same `HttpSession` in the current single-Tomcat deployment. It is not a durable, cross-node idempotency ledger. A future multi-node deployment must move cart-action idempotency into a shared SQL table and commit the ledger with the database cart mutation.
