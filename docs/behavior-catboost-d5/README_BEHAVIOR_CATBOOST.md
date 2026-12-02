# Behavior CatBoost Visitor-History — bản tích hợp Java

## Mô hình đang được website sử dụng

- Model ID: `behavior-catboost-visitor-history-d5-59f-20261119`
- Thuật toán: CatBoost multiclass, depth 5, 324 oblivious trees.
- Đầu vào: 59 feature numeric theo đúng thứ tự trong `model.BehaviorFeatures.FEATURE_ORDER`.
- 27 feature đầu: thông tin prefix hành vi hiện tại.
- 32 feature tiếp theo: lịch sử của cùng visitor, chỉ lấy các session xảy ra trước session hiện tại.
- Thứ tự class: `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE`.
- Runtime: Java thuần + Gson đã có trong `pom.xml`; không cần Python, CatBoost native runtime hay dịch vụ ngoài.
- Model resource: `src/main/resources/models/behavior_catboost_visitor_history_d5.json.gz`.

`CART_NO_PURCHASE` nghĩa là có add-to-cart nhưng không có purchase trong session 30 phút được định nghĩa; không có nghĩa khách chắc chắn bỏ mua vĩnh viễn.

## Luồng dự đoán

1. `BehaviorVisitorIdentityFilter` cấp cookie UUID first-party `behaviorVisitorKey` cho browser. Cookie giữ vai trò visitor ID ổn định qua nhiều `HttpSession`.
2. `BehaviorTrackingService` ghi event `PRODUCT_VIEW`, `ADD_TO_CART`, các event phụ và `PURCHASE`.
3. Sau view/add-to-cart/purchase, `BehaviorSessionPredictionCoordinator` yêu cầu tạo feature và dự đoán.
4. `BehaviorFeatureDAO` lấy tối đa 5 event view/cart đầu tiên, dừng trước purchase; lịch sử visitor được truy vấn từ các session trước theo `visitor_key` (fallback `user_id` chỉ khi không có visitor key).
5. `BehaviorPredictionService` đọc model JSON gzip và chạy CatBoost oblivious trees trực tiếp bằng Java.
6. `BehaviorPredictionDAO` lưu label, ba softmax scores, model version và snapshot feature. Snapshot giống hệt đã tồn tại sẽ không bị ghi lặp.

Các event `REMOVE_FROM_CART`, `CART_VIEW`, `CHECKOUT_START` vẫn có thể được lưu để phân tích timeline, nhưng không đưa vào 59 feature vì không có nhóm sự kiện tương ứng trong RetailRocket.

## Cấu hình chạy TEST

1. Dùng JDK 21 và Tomcat 11.
2. Chọn database TEST `Technomous_DB_BEHAVIOR_TEST` trong SQL Server Management Studio.
3. Chạy `database/behavior_catboost_visitor_history_migration_TEST.sql`. Script kiểm tra tên database và từ chối chạy nếu không phải database TEST.
4. Cấu hình biến môi trường trong Run Configuration của Tomcat TEST:
   - `DB_URL=jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB_BEHAVIOR_TEST;encrypt=false;`
   - `DB_USER=<tài khoản SQL Server của bạn>`
   - `DB_PASSWORD=<mật khẩu do bạn tự nhập>`
5. Build: `mvnw.cmd clean test` rồi `mvnw.cmd clean package`.
6. Deploy WAR lên Tomcat TEST port `8081`.
7. Mở website, xem sản phẩm, thêm giỏ, thử checkout/mua thử nếu có dữ liệu TEST. Đăng nhập admin và mở `/admin/behavior`.

Không chạy migration TEST trên `Technomous_DB` chính. Không deploy vào Tomcat 8080 trong lượt kiểm tra đầu.

## Kiểm thử đi kèm

- `BehaviorFeaturesTest`: kiểm tra kích thước vector 59, cold-start rates và công thức visitor-history.
- `BehaviorPredictionServiceTest`: kiểm tra model resource/feature order và so sánh 100 vector xác suất Java với checkpoint Python/CatBoost được lưu trong `src/test/resources/behavior_catboost_visitor_history_d5_parity_cases.json`.
- `pom.xml` pin Maven Compiler Plugin có hỗ trợ Java 21 và Surefire chạy JUnit 5.

## Kết quả nghiên cứu, chọn D5 và giới hạn

Model được huấn luyện trên RetailRocket, không phải traffic thật của website laptop. D5 được so sánh với D6 trên cùng 5 fold `StratifiedGroupKFold` tách theo `visitorid`; trong từng fold, class offsets chỉ được chọn trên phần visitor dùng để fit chính sách, sau đó chấm trên visitor được giữ lại. Đây là **grouped cross-fit để đánh giá/chọn decision offsets cho hai model đã huấn luyện**, không phải full nested retraining của CatBoost bên trong từng fold.

| Model | Grouped validation cross-fit Macro F1 | F1 BROWSING | F1 CART | F1 PURCHASE |
|---|---:|---:|---:|---:|
| CatBoost D5 (324 cây, depth 5) | **74,98%** | 94,72% | **69,68%** | 60,53% |
| CatBoost D6 (450 cây, depth 6) | 74,80% | 94,62% | 68,32% | **61,48%** |

Chênh lệch D6 trừ D5 là -0,17 điểm Macro F1, CI bootstrap ghép cặp theo visitor 95% `[-0,66; +0,34]` điểm. D6 nhỉnh PURCHASE nhưng giảm CART; CI không cho thấy D6 hơn tổng thể. D5 được chọn cho tích hợp vì nhẹ hơn và cân bằng hơn.

Với class offsets đang đóng băng trong Java (`BROWSING=0`, `CART_NO_PURCHASE=+0.30`, `PURCHASE=+0.325`), D5 đạt trên **test cân bằng cũ**: Accuracy 75,56%; Macro F1 74,96%; F1 lần lượt BROWSING 94,78%, CART 70,95%, PURCHASE 59,15%. Confusion matrix (thực tế theo hàng, dự đoán theo cột; thứ tự BROWSING/CART/PURCHASE):

```text
[[1944,    6,   55],
 [   0, 1541,  464],
 [ 153,  792, 1060]]
```

Tập test này đã được xem trong các vòng nghiên cứu trước, nên chỉ là benchmark tham khảo, không phải xác nhận độc lập cho traffic production. Dataset train được cân bằng 9.000 session mỗi lớp; traffic tự nhiên RetailRocket rất lệch về BROWSING. Không dùng kết quả test cân bằng để khẳng định precision trên website thật.

Ba softmax scores được điều chỉnh bằng class offsets đã chọn từ validation. Chúng **không được hiệu chỉnh theo prevalence tự nhiên** của website; không trình bày chúng như xác suất chắc chắn khách sẽ mua.

Visitor-history hoạt động từ dữ liệu website tích lũy sau khi triển khai. Visitor mới nhận history rỗng với smoothing; mô hình vẫn dự đoán được theo prefix hiện tại. Hiệu quả thực tế cần được theo dõi trên dữ liệu TEST mới trước khi đưa lên production.

## Trạng thái xác minh build

Các class model Java và nhóm class inference/DAO/filter đã qua kiểm tra cú pháp `javac` trên môi trường làm việc. 100 checkpoint xác suất khớp chính xác với phép tính độc lập từ JSON export và CatBoost. Tuy nhiên, Maven test/build chưa chạy được trong container này vì không phân giải DNS tới `repo.maven.apache.org`; cần chạy `mvnw.cmd clean test` trên máy Windows có kết nối Maven Central trước khi deploy.
