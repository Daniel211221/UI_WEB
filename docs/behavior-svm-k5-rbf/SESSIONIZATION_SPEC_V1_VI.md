# Behavior SVM K5 — Sessionization & Visitor-History Specification V1

## 1. Phạm vi

Tài liệu mô tả cách website tạo event và Behavior Session version 2 cho runtime `behavior-svm-k5-rbf-59f-20261123`. Sentiment không thuộc phạm vi. Các session cũ `sessionization_version=1` được giữ nguyên, không trộn vào visitor history K5 và không bị xóa.

## 2. Visitor identity

- `BehaviorVisitorIdentityFilter` gán cookie first-party `behaviorVisitorKey` dạng UUID, `HttpOnly`, `SameSite=Lax`, thời hạn 365 ngày.
- Cookie là khóa nhận dạng visitor/browser độc lập với `HttpSession` đăng nhập. Filter bỏ qua request tài nguyên tĩnh (ảnh, CSS, JS, font) để chỉ request ứng dụng động tạo/đọc visitor identity; tránh các response tài nguyên tải song song ghi đè cookie ở lần truy cập đầu.
- Login/logout chỉ thay đổi identity tài khoản; không đóng Behavior Session.
- `user_id` được gắn bổ sung khi visitor đã đăng nhập; visitor identity vẫn là cookie.
- Cookie thiếu/hỏng/không phải UUID: filter cấp UUID mới. Không fallback sang HttpSession cho K5.

## 3. Nhóm event

### Canonical K5 events

| Event | Chức năng |
|---|---|
| `PRODUCT_VIEW` | Mở chi tiết sản phẩm hợp lệ |
| `ADD_TO_CART` | Thêm sản phẩm thành công vào giỏ |
| `PURCHASE` | Đơn hàng đã commit thành công; chỉ là outcome |

Chỉ ba event này được ghi vào `CustomerBehaviorEvent` và tham gia clock/session assignment. `PRODUCT_VIEW` và `ADD_TO_CART` mới kích hoạt prediction. `PURCHASE` không kích hoạt inference và không được đưa vào vector feature.

### Auxiliary website telemetry

`REMOVE_FROM_CART`, `CART_VIEW`, `CHECKOUT_START` được ghi ở `CustomerBehaviorAuxEvent` để hiển thị timeline/quan sát website. Chúng không tạo session, không refresh `last_model_event_at`, không kéo dài session và không đi vào 59 feature. Quyết định này phản ánh giới hạn event trong RetailRocket training source (view/add-to-cart/transaction); nếu có training contract khác được chứng minh sau này thì mới xem xét lại.

## 4. Ranh giới Behavior Session

- Thời điểm event được đóng dấu bằng SQL Server UTC sau khi đã lấy khóa theo visitor.
- Một visitor chỉ có tối đa một K5 version-2 session đang mở; transaction lock `sp_getapplock` theo `visitor_key` tuần tự hóa thao tác across request threads/JVMs.
- Gap `current_event_at - last_model_event_at <= 30 phút`: tiếp tục cùng session.
- Gap `> 30 phút`: đóng session trước và tạo session mới.
- Đúng 30 phút vẫn là cùng session.
- Logout/invalidate `HttpSession` không đóng Behavior Session.
- Khi database đang có session K5 mở quá 30 phút, nó vẫn được đánh dấu closed khi canonical event tiếp theo đến; dashboard có thể coi nó đã finalized sau mốc timeout. Không cần background timer để thay đổi model features.
- `PURCHASE` là canonical event. Nếu nó đến sau gap >30 phút, nó có thể mở session mới chỉ có outcome và không tạo prediction prefix; hành vi này phải được xem trong E2E/report, không giả tạo prefix.

## 5. Event idempotency

- Các thao tác phát sinh từ UI gửi UUID `behavior_event_id` hoặc header `X-Behavior-Event-Id`.
- Cùng một HTTP action retry phải giữ nguyên ID; thao tác người dùng mới phải có ID mới.
- Server tạo key namespace `MODEL:`/`AUX:` và thêm sequence/type/product để hỗ trợ request ghi nhiều item.
- `PURCHASE` sử dụng order ID đã commit làm idempotency identity.
- SQL unique filtered index ngăn ghi trùng cùng idempotency key.
- Nếu key tồn tại với visitor/payload không khớp, request telemetry bị từ chối/ghi log, không âm thầm nhận payload khác.
- Không deduplicate dữ liệu lịch sử hoặc event mới chỉ dựa trên visitor + timestamp + product + type. Hai hành động giống nhau vẫn có thể là hai hành động thật.

## 6. Feature prefix K5

- Query canonical events của session theo `event_time, event_id`.
- Prefix gồm tối đa 5 event `PRODUCT_VIEW`/`ADD_TO_CART` đầu tiên.
- Dừng trước event `PURCHASE`; purchase là nhãn/outcome.
- Auxiliary events không được query cho feature construction.
- Java tạo 27 prefix feature và ghép 32 visitor-history feature theo đúng `BehaviorFeatures.FEATURE_ORDER`.

## 7. Visitor-history isolation

Một prior session chỉ hợp lệ với current session khi:

1. Cùng `visitor_key`.
2. `sessionization_version=2`.
3. Khác current `session_id`.
4. `first_model_event_at < current_first_event_at`.
5. `last_model_event_at < current_first_event_at - 30 phút` (strictly greater-than-30-minute separation).
6. Không phát hiện một session khác của visitor chồng lấn hoặc cách current start không quá 30 phút nhưng đã bị tách riêng.

Legacy v1 session không được dùng làm K5 history vì boundary/identity semantics cũ khác nhau.

### Cold-start vs failure

- Query thành công và trả 0 prior sessions: cold-start hợp lệ.
- SQL exception, missing/malformed schema, thiếu visitor identity, history overlap hoặc continuity violation: skip prediction. Không thay lỗi bằng `VisitorHistoryFeatures.empty()`.

## 8. Database concurrency / invariants

- `sp_getapplock` với `LockOwner='Transaction'` khóa theo visitor cho canonical event/session writes.
- `UPDLOCK, HOLDLOCK` bảo vệ việc đọc open session trong transaction.
- Filtered unique index `UX_CustomerBehaviorSession_OneOpenK5PerVisitor` là backstop cho invariant một K5 open session/visitor.
- `UX_CustomerBehaviorEvent_IdempotencyKey` và `UX_CustomerBehaviorAuxEvent_IdempotencyKey` chống duplicate retry.
- Prediction insert có application lock theo session và tránh insert lặp khi feature snapshot giống lần trước.
- Auxiliary telemetry không thay đổi `last_model_event_at`.

## 9. Migration

Migration `database/behavior_svm_k5_sessionization_migration_TEST.sql` chỉ chạy khi `DB_NAME()` đúng `Technomous_DB_BEHAVIOR_TEST`. Existing behavior rows giữ nguyên và mặc định `sessionization_version=1`; K5 mới ghi `sessionization_version=2`. Không sửa/xóa/di chuyển dữ liệu lịch sử trong migration. Không chạy trên database chính.

## 10. Test cases tối thiểu

- Gap 29:59.999 / 30:00.000 / 30:00.001.
- Logout-login ở 5 phút không split session.
- Auxiliary event ở giữa hai canonical event không refresh model clock.
- Retry cùng action ID không thêm event; key reuse với payload khác fail.
- Hai request đồng thời cùng visitor không tạo hai open K5 sessions.
- Hai visitor khác nhau không khóa lẫn nhau.
- Prior session gap >30 phút được dùng; gap ≤30 phút hoặc overlap bị từ chối.
- Query history SQL lỗi không tạo cold-start prediction.
- Purchase không nằm trong prefix features.
- Legacy version 1 không trộn vào version 2 visitor history/dashboard K5.

## 11. Giới hạn bằng chứng

K5 patch cung cấp 200 vector parity cases xác minh Java inference so với Python inference. Hồ sơ A–Z chưa chứa final Python 59-feature builder, final trainer/export script và 59-feature train/validation/test matrices. Vì vậy specification này mô tả implementation website, nhưng full raw-event-to-feature parity với training matrix vẫn chưa được chứng minh. Cần bổ sung tài liệu nghiên cứu đó trước khi tuyên bố tái lập nghiên cứu hoàn toàn.
