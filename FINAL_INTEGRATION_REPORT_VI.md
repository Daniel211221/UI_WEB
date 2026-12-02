# BÁO CÁO TÍCH HỢP VÀ RÀ SOÁT R3 — UI_WEB / SENTIMENT V2 / BEHAVIOR SVM K5 / PYTHON API

**Trạng thái:** R3 fixed TEST candidate; chưa đủ bằng chứng để push vào `main` hoặc nghiệm thu hệ thống.\
**Nền tảng:** ZIP PreGit 160 file do người dùng cung cấp.\
**Phạm vi giao diện:** khóa thiết kế PreGit; không sửa CSS/layout/inline styling. Các JSP chỉ thay logic request/tracking/action ID và nhãn kỹ thuật Behavior cần phản ánh model SVM K5.

## 1. Kiến trúc cuối trong candidate

| Chức năng | Runtime chính | Dự phòng / ghi chú |
|---|---|---|
| Sentiment | Python FastAPI, Sentiment V2 Binary exp1 | Java Sentiment V2; V1 fallback nếu V2 Java không khả dụng |
| Behavior | Java Behavior SVM K5 RBF, 59 features | Không dùng Python V4D cũ; endpoint legacy trả HTTP 410 |
| Website | Java Web PreGit | Thiết kế giao diện được giữ nguyên |
| Database | SQL Server qua Java DAO | TEST-only migrations, chưa được chạy trên SQL Server thật |

Python API và Java fallback sử dụng cùng artifact Sentiment V2. Java xác minh label/code/margin/model version/SHA-256 trước khi nhận kết quả API. HTTP 422 do review không có feature trong vocabulary được coi là fallback hợp lệ, không tính là lỗi availability. Circuit breaker mở sau ba lỗi liên tiếp; cho một half-open probe sau 30 giây. `ML_SERVICE_MODE=PRIMARY` mặc định, `OFF` ép chạy Java.

Behavior K5 inference chạy trực tiếp Java. Không có Shadow mode trong candidate; `MlServiceShadowProbe` không tồn tại. Python Behavior V4D cũ không thuộc inference path.

## 2. Hai model và artifact

### Sentiment

- Version: `svm-vietnamese-binary-word-tfidf-exp1-20261119`.
- Artifact: `src/main/resources/models/sentiment_svm_v2_candidate.json.gz`.
- SHA-256: `8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312`.
- Java giữ V2-first/V1 fallback; Python FastAPI tải cùng artifact V2 JSON.
- Không thay model bằng Round70/NBSVM. Trainer V2 Binary exp1 chính xác chưa có trong project handoff; `ml/train_sentiment_svm.py` là trainer V1 lịch sử.
- UIT-ViSFD là smartphone ABSA, nhãn `GENERAL`; không được mô tả như laptop overall-sentiment gold.

### Behavior

- Version: `behavior-svm-k5-rbf-59f-20261123`.
- Artifact: `src/main/resources/models/behavior_svm_k5_rbf_59.bin.gz`.
- 59 features (27 prefix + 32 strictly-prior visitor-history); class order `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE`.
- K5 dùng tối đa năm `PRODUCT_VIEW`/`ADD_TO_CART` event đầu. `PURCHASE` là outcome, không phải input prefix.
- CatBoost D5 artifacts/docs được giữ làm baseline lịch sử, không phải runtime Behavior hiện hành.
- Không có final K5 Python feature builder/trainer và full 59-dimensional matrices; inference parity không chứng minh raw-event-to-feature reproducibility.

## 3. Rà soát và sửa reliability R1–R3

### R1 — Product view / event identity

- `DetailServlet` phát UUID cho từng GET trang chi tiết và gọi tracking service trước khi forward JSP.
- Canonical `PRODUCT_VIEW` event được lưu đồng bộ trước khi browser có thể thao tác thêm giỏ trên trang đó; inference chạy nền, không chặn render.
- Prediction nền có tối đa ba lần thử ngắn. Nếu queue reject hoặc hết retry, event vẫn được giữ; một canonical event sau có thể yêu cầu tính lại prediction.
- Không còn browser async page-view script trùng với server-side page view.

### R2 — Retry prediction và không ghi snapshot cũ

- Event canonical có idempotency key từ UUID + event identity; purchase dùng order ID.
- Duplicate event với payload identity không khớp bị từ chối; `cart_value` không thuộc identity vì là snapshot giỏ có thể đổi giữa retry.
- Duplicate canonical prefix event vẫn kích hoạt prediction retry.
- `prediction_revision` tăng khi prefix K5 thay đổi. Feature snapshot lưu revision; `BehaviorPredictionDAO` so revision hiện tại trước khi insert và từ chối snapshot cũ.
- Prediction persistence có lock theo session và idempotent theo revision/snapshot.

### R3 — Cart mutation retry

- Add, quantity update và delete dùng action UUID.
- `CartActionRegistry` khóa check/mutate/persist/publish/mark trong cùng HttpSession; retry cùng key trong cùng session không lặp mutation.
- Authenticated cart chỉ được publish vào HttpSession sau khi CartDAO báo DB commit thành công.
- Browser AJAX/fallback tái sử dụng cùng action ID; telemetry payload cũng được replay để retry K5 tracking mà không mutate cart lần hai.

**Giới hạn chưa đóng:** `CartActionRegistry` là ledger trong HttpSession, tối đa 1.024 action/24h. Nó không bền vững sau khi session mất/restart và không chia sẻ giữa nhiều Tomcat. Candidate này chỉ bảo vệ retry cùng session trong mô hình single-Tomcat; multi-node hoặc yêu cầu exactly-once sau crash cần SQL ledger được commit nguyên tử với cart mutation.

## 4. Sessionization / visitor history

- Persistent visitor cookie độc lập với login HttpSession; filter bỏ qua CSS/JS/image/font requests.
- Behavior session mới khi inactivity gap `>30 phút`; đúng 30 phút vẫn cùng session. Logout không đóng session.
- Canonical K5 events: `PRODUCT_VIEW`, `ADD_TO_CART`, `PURCHASE`.
- `REMOVE_FROM_CART`, `CART_VIEW`, `CHECKOUT_START` được lưu auxiliary, không đổi K5 session clock/features.
- SQL Server transaction-scoped visitor application lock tuần tự hóa writes theo visitor; unique filtered index chống hai K5 open sessions cùng visitor.
- Visitor history chỉ nhận K5 sessions hoàn tất trước current session, `last_model_event_at < current_start - 30 minutes`. Overlap hoặc SQL history failure làm skip prediction, không giả cold-start.
- Event lịch sử không bị deduplicate theo visitor/time/product/event.

## 5. API / Circuit Breaker

- Giữ FastAPI structure và Java HTTP adapter từ phần tích hợp Phước, điều chỉnh predictor Sentiment cho V2 Binary exp1.
- `ML_SERVICE_MODE=PRIMARY` mặc định; `OFF` ép Java-only.
- API kiểm tra artifact hash khi load. Java kiểm tra response version/hash/label/code/margin.
- Timeout mặc định 800 ms; API lỗi hoặc response contract sai sẽ fallback Java.
- 422 do no-vocabulary fallback bình thường, reset trạng thái lỗi và không mở circuit.
- Ba lỗi transport/service/contract liên tiếp mở circuit 30 giây; một half-open request được phép.
- `/api/predict-behavior` trả HTTP 410; Behavior K5 chạy Java.
- Legacy `.pkl` giữ provenance, không active inference.

## 6. Kiểm tra giao diện

Đối chiếu byte-level với PreGit:
- Không có file `.css` nào trong source tree bị thay đổi.
- Inline `<style>` block trong 5 JSP bị sửa (`admin_behavior.jsp`, `cart.jsp`, `detail.jsp`, `layout/footer.jsp`, `layout/header.jsp`) giữ nguyên byte-for-byte.
- Các thay đổi JSP chủ yếu là hidden action IDs, event retry và JavaScript request wiring.
- `admin_behavior.jsp` cập nhật title/description kỹ thuật từ CatBoost sang SVM K5 và đọc `probabilities` (vẫn hỗ trợ `softmax_scores` để đọc snapshot cũ); đây là thay đổi copy/dữ liệu kỹ thuật, không thay layout/style.
- Không có `images/` trong ZIP nguồn ban đầu; người dùng khôi phục thư mục gốc trước visual/browser E2E.
- Không có browser visual E2E, vì vậy không tuyên bố đã chứng minh pixel-perfect sau render.

## 7. Đối chiếu file source

So với PreGit source ZIP 160 file, candidate sạch (không cache) có 218 file:

| Trạng thái | Số file |
|---|---:|
| Giữ nguyên byte-for-byte | 124 |
| Sửa có chủ đích | 31 |
| Chuyển 3 tài liệu cũ vào `docs/history/` | 3 |
| Bổ sung | 60 |
| Metadata local lược bỏ | 2 |
| Thiếu file ứng dụng | 0 |

Hai metadata bị bỏ: `.ai/mcp/mcp.json` rỗng và `.idea/workspace.xml` chứa path máy cũ. Ba tài liệu CatBoost/merge cũ đã được chuyển vào `docs/history/` để tránh nhầm với runtime hiện tại; không bị xóa. Chi tiết KEEP/MODIFY/MOVED_TO_HISTORY/ADD/OMIT và SHA-256 nằm trong `FINAL_SOURCE_DIFF_MANIFEST.json`.

## 8. Bằng chứng kiểm thử trong container

| Kiểm tra | Kết quả | Giới hạn |
|---|---|---|
| Python API pytest | 10 passed, 4 deprecation warnings | Python 3.13.5; Windows runbook khuyến nghị Python 3.11 |
| Real Uvicorn HTTP smoke | PASS | Health 200; 3 synthetic requests return valid HTTP-200 contracts (labels are diagnostic outputs, not accuracy evidence); OOV 422; legacy Behavior 410 |
| Sentiment V2 differential | 200/200 | Harness Python vs Java reference; không thay full Maven/JUnit production class |
| K5 Java parity | 200/200 | Actual Java inference; max probability error `2.36070767101193e-10`; bắt đầu từ feature vector 59 chiều |
| Targeted Java compile | PASS | JDK 21, compile các lớp backend thay đổi bằng Servlet/Gson compile-time stubs; không phải full Maven build |
| API Circuit regression | PASS | Production client control flow, local HttpServer + Gson stubs |
| Cart action/session smoke | PASS | 32 concurrent same-ID tasks trong in-process/session-lock harness; không phải Tomcat/SQL concurrency |
| JSP JavaScript syntax | 5/5 | Node `--check` sau normalize JSP EL/JSTL |
| UI style lock | PASS | Không đổi CSS; 5/5 inline style blocks giữ nguyên |
| `pom.xml`, `web.xml` XML parse | PASS | Static XML parse |
| Maven full test/package | Chưa xác nhận | Wrapper không tải Maven: `UnknownHostException repo.maven.apache.org` |
| SQL Server TEST migrations/concurrency | Chưa chạy | Không có SQL Server trong môi trường kiểm toán |
| Tomcat/browser E2E | Chưa chạy | Cần Windows/Tomcat và images |

Logs nằm trong `test-evidence/`. Không chuyển các hàng chưa xác nhận thành PASS.

## 9. Rủi ro / giới hạn còn lại

1. Full Maven/JUnit, WAR, SQL Server TEST migrations/concurrency, Tomcat và browser E2E chưa chạy.
2. CartActionRegistry không phải durable/shared SQL ledger; xem giới hạn tại mục 3.
3. Behavior K5 không có final Python 59-feature builder/trainer/matrices; chưa chứng minh end-to-end raw events → 59 features.
4. Sentiment V2 Binary exp1 thiếu exact trainer; laptop gold set/independent human annotation chưa có.
5. `images/` không được đóng gói, visual E2E chưa chạy.
6. DBContext fallback URL là `Technomous_DB_BEHAVIOR_TEST`, nhưng biến `DB_URL` explicit có thể override; phải xác minh environment trước khi start Tomcat.

## 10. Quyết định phát hành

Bản này là **R3 fixed TEST candidate**, chưa phải bản sẵn sàng push vào `main`. Chỉ sau khi người dùng chạy `mvnw.cmd clean test`, `mvnw.cmd clean package`, hai TEST migrations, Tomcat TEST và browser E2E thành công mới có thể lập release/acceptance report và push nhánh đã kiểm thử.


## 11. Pre-Git audit patch follow-up (2026-11-29)

A follow-up patch was prepared against the R3 fixed TEST candidate to address the three accepted audit items:

### 11.1 SQL connection lifecycle

- Added HikariCP 5.1.0 with pool name `TechnomousHikariPool`, maximum size 10, minimum idle 2, 3-second connection timeout, 60-second idle timeout, and 30-minute maximum lifetime.
- `DBContext` now supplies a close-shielded, thread-scoped connection so DAO instances within one synchronous request reuse one pooled connection. The physical connection is returned by `DatabaseConnectionFilter` in `finally` after the complete servlet/JSP chain.
- The async Behavior K5 prediction worker releases its own thread-scoped connection in `finally`. A web application listener drains/shuts down the K5 executor and closes HikariCP on undeploy.
- Added safe proxy tests for DAO close shielding and for preventing `unwrap()` from exposing the physical pooled connection.
- Updated legacy JDBC resource scopes in `UserDAO`, `CartDAO`, `SliderDAO`, `OrderDAO`, and `ProductDAO`; transaction methods in Order/Product/Feedback now restore the prior `autoCommit` state.

### 11.2 Admin analytics charts

- Restored `/api/admin/behavior-chart` using the current K5 `BehaviorAnalyticsDAO` summary. It is scoped to sessionization version 2 and the DAO's eligible prediction revision; stale revisions and post-purchase predictions are excluded.
- Restored `/api/admin/sentiment-chart` using current `FeedbackAnalysis` effective labels grouped by laptop brand. `final_label` overrides `predicted_label`; only the three valid labels are counted.
- Added refresh/pause and page-visibility-aware five-second refresh behavior to the Behavior and Sentiment admin pages. These charts do not reuse the old Python V4D Behavior prediction output.

### 11.3 Aspect Highlights

- Restored the five keyword-based aspect groups from Phuoc's project on the current `detail.jsp` flow.
- Aspect polarity uses the effective current Sentiment SVM/admin label. Rating is only a fallback when no effective label exists. Neutral reviews are not counted as positive or negative, and each aspect is counted no more than once per review.
- The UI explicitly states that aspect recognition is keyword-based; this is not a trained ABSA model.

### 11.4 Scope and verification boundary

- This patch changes 15 existing project files and adds 8 files; it deletes no source files and does not include/overwrite `src/main/webapp/images/`.
- Static XML parsing passed for `pom.xml` and `WEB-INF/web.xml`. New inline JavaScript in both admin JSP pages passed Node syntax checks. The additional unit tests cover the DB connection close-shield proxy (3 tests) and Aspect Highlights (4 tests).
- **Full Maven/JUnit build, SQL Server TEST migration/integration, Tomcat runtime, load/concurrency testing, and browser E2E have not been run for this follow-up patch.** The Maven Wrapper could not download Maven in the isolated environment due DNS/network failure (`UnknownHostException repo.maven.apache.org`). The earlier 28/28 Maven test result applies to the unpatched R3 baseline only, not this follow-up patch.
- Do not overwrite the active IntelliJ project or push this patch directly. Apply it to a separate backup/worktree, run the local Maven and TEST-system checks, then reconcile the resulting evidence before Git acceptance.
