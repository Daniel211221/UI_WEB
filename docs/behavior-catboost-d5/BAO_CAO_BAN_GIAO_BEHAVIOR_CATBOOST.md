# BÀN GIAO NHÓM — BEHAVIOR CATBOOST VISITOR-HISTORY (59 FEATURE)

**Bản tích hợp:** `behavior-catboost-visitor-history-d5-59f-20261119`\
**Source đích dùng để dựng gói:** ZIP `UI_WEB-main_11111111_IMAGES_REMOVED(1).zip` người dùng gửi trong chat.\
**Mục tiêu:** thay luồng Behavior SVM V4D cũ bằng CatBoost Visitor-History chạy trực tiếp bằng Java trong project Maven WAR/Tomcat.

## 1. Quyết định mô hình

Không dùng V4D cho luồng dự đoán đang hoạt động. Model được chọn là CatBoost multiclass D5, 324 oblivious trees, 59 numeric features: 27 feature prefix phiên hiện tại + 32 feature lịch sử visitor. Java đọc file JSON gzip và tính trực tiếp; không cần Python service, native CatBoost hay gọi subprocess.

D5 được chọn thay D6 sau khi so sánh cùng 5 fold `StratifiedGroupKFold` theo `visitorid`, dùng cùng quy trình chọn class offsets trên visitor ở phần fit của fold. Kết quả cross-fit trên validation:

| Model | Macro F1 | BROWSING F1 | CART F1 | PURCHASE F1 |
|---|---:|---:|---:|---:|
| CatBoost D5 | **74,98%** | 94,72% | **69,68%** | 60,53% |
| CatBoost D6 | 74,80% | 94,62% | 68,32% | **61,48%** |

D6 - D5 = -0,17 điểm Macro F1; paired visitor bootstrap 95% CI `[-0,66; +0,34]` điểm. D6 nhỉnh PURCHASE nhưng giảm CART; chưa có chứng cứ D6 tốt hơn tổng thể. D5 nhẹ hơn nên được chọn cho bản tích hợp. Đây là **grouped cross-fit đánh giá policy/offset cho hai model đã fit trên train riêng**, không phải nested retraining CatBoost trong từng fold.

Với offsets cố định trong Java `[0.0, 0.30, 0.325]`, kết quả trên test cân bằng cũ:

- Accuracy: **75,56%**
- Macro F1: **74,96%**
- F1 BROWSING: 94,78%
- F1 CART_NO_PURCHASE: 70,95%
- F1 PURCHASE: 59,15%
- Confusion matrix (hàng thực tế, cột dự đoán; BROWSING/CART/PURCHASE):

```text
[[1944,    6,   55],
 [   0, 1541,  464],
 [ 153,  792, 1060]]
```

Test cân bằng này đã được xem trong các vòng nghiên cứu trước, nên chỉ là benchmark tham khảo; không được xem là kết quả độc lập trên traffic website thật. Dữ liệu train RetailRocket cũng khác domain website laptop.

## 2. Luồng tích hợp

1. `BehaviorVisitorIdentityFilter` cấp cookie UUID `behaviorVisitorKey` ổn định cho browser chưa đăng nhập.
2. `BehaviorTrackingService` ghi event vào `CustomerBehaviorSession` và `CustomerBehaviorEvent`. Các controller hiện có gọi track ở trang chi tiết sản phẩm, thêm/xóa giỏ, cart, checkout và purchase.
3. `BehaviorFeatureDAO` lấy tối đa 5 event view/cart đầu phiên, dừng trước purchase; tạo 27 prefix feature và 32 history feature chỉ từ các session trước.
4. `BehaviorPredictionService` đọc `/models/behavior_catboost_visitor_history_d5.json.gz` và chạy CatBoost trực tiếp trong Java.
5. `BehaviorPredictionDAO` lưu label, ba softmax score, model version và snapshot feature; snapshot không đổi không bị ghi lặp.
6. `/admin/behavior` hiển thị model version và kết quả.

`CART_NO_PURCHASE` có nghĩa là session kết thúc theo quy ước 30 phút mà không có transaction; không hàm ý khách không bao giờ mua.

## 3. File quan trọng

- Model runtime: `src/main/resources/models/behavior_catboost_visitor_history_d5.json.gz`.
- Feature contract: `src/main/java/model/BehaviorFeatures.java` và `VisitorHistoryFeatures.java`.
- Inference: `src/main/java/service/BehaviorPredictionService.java`.
- DAO: `BehaviorFeatureDAO`, `BehaviorTrackingDAO`, `BehaviorPredictionDAO`.
- Visitor cookie: `BehaviorVisitorIdentityFilter.java` + mapping trong `WEB-INF/web.xml`.
- SQL TEST: `database/behavior_catboost_visitor_history_migration_TEST.sql`.
- Contract JSON: `BEHAVIOR_CATBOOST_MODEL_CONTRACT.json`.

Các model SVM Behavior runtime, class loader cũ và script/dataset huấn luyện V4B–V4D cũ đã được loại khỏi gói triển khai để tránh nhầm lẫn. Model Sentiment SVM và script huấn luyện Sentiment vẫn được giữ nguyên.

## 4. Cách chạy TEST trên Windows

Yêu cầu: JDK 21, Maven Wrapper có trong project, Tomcat 11, SQL Server đang chạy.

1. Giải nén `Behavior_CatBoost_UI_MOI_NHAT_Ready_20261119.zip`. Mở thư mục `UI_WEB-main` bằng IntelliJ/Eclipse.
2. Trong SSMS, chọn database `Technomous_DB_BEHAVIOR_TEST`, mở và chạy `database/behavior_catboost_visitor_history_migration_TEST.sql`. Script sẽ THROW nếu database context không đúng.
3. Cấu hình biến môi trường cho Tomcat TEST:

```text
DB_URL=jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB_BEHAVIOR_TEST;encrypt=false;trustServerCertificate=true;
DB_USER=<tài khoản SQL TEST>
DB_PASSWORD=<mật khẩu do người chạy tự nhập, không gửi vào chat>
```

4. Mở PowerShell tại thư mục project:

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd clean package
```

5. Deploy WAR trong `target/` lên Tomcat TEST port `8081` (không dùng Tomcat chính port `8080` ở lượt đầu).
6. Mở website, xem trang chi tiết sản phẩm, thêm giỏ, kiểm tra checkout/purchase trong database TEST; đăng nhập admin và mở `/admin/behavior`.
7. Xác nhận model pill hiển thị `behavior-catboost-visitor-history-d5-59f-20261119`, schema không báo thiếu và có prediction rows.

## 5. Nếu gộp vào UI_MOI_NHAT hiện tại

Dùng ZIP `Behavior_CatBoost_Merge_Patch_20261119.zip`. Giải nén patch, sau đó chạy PowerShell tại thư mục patch:

```powershell
powershell -ExecutionPolicy Bypass -File .\MERGE_BEHAVIOR_CATBOOST.ps1 -ProjectRoot "D:\Nam4\XX\UI_MOI_NHAT\UI_WEB-main"
```

Script tạo backup `.behavior-catboost-backup-<timestamp>` trước khi ghi file, chỉ tác động vào các file có trong patch, xóa các artifact Behavior SVM cũ được liệt kê và không đụng đến thư mục images. Chạy trên **bản copy TEST**, không trực tiếp trên project đang dùng hoặc production. Vì source ZIP gửi trong chat là bản tương tự UI_MOI_NHAT nhưng không xác nhận byte-for-byte giống nhau, cần xem lại hai trang `admin_behavior.jsp` và `admin_layout/sidebar.jsp` sau khi gộp nếu nhóm đã chỉnh chúng riêng.

Sau khi gộp, chạy đúng SQL TEST migration và các lệnh Maven/Tomcat TEST ở mục 4.

## 6. Kiểm tra đã thực hiện và phần còn cần chạy trên máy nhóm

Đã kiểm tra trong gói làm việc:

- CatBoost JSON gzip mở được; có 324 trees và đúng 59 FloatFeatures.
- Hai Java feature-order declarations có 27 + 32 = 59 mục.
- 100 checkpoint được tính lại độc lập từ JSON model: 100/100 nhãn khớp; sai số xác suất tối đa `2.22e-16`. Đây là phép kiểm tra evaluator độc lập, **không phải JUnit đã chạy trên Java**.
- `pom.xml` và `WEB-INF/web.xml` parse XML được.
- Core Java source trước đó đã qua syntax compile với stubs cho thư viện ngoài.

Chưa xác nhận được Maven test/package và end-to-end SQL Server/Tomcat trong container này vì Maven Central không phân giải DNS (`UnknownHostException`). Bạn trong nhóm phải chạy `mvnw.cmd clean test` và deploy lên Tomcat TEST trên máy có kết nối dependency. Không nói đã E2E thành công cho tới khi kiểm tra được các bước này.

## 7. Lưu ý vận hành

- Không chạy migration này trên `Technomous_DB` chính; script chỉ cho phép `Technomous_DB_BEHAVIOR_TEST`.
- Không cần gửi mật khẩu DB cho người hỗ trợ; người chạy tự cấu hình biến môi trường.
- Scores là softmax sau class offsets, chưa hiệu chỉnh theo traffic tự nhiên. Không diễn giải như xác suất mua tuyệt đối.
- Model bắt đầu có visitor-history từ các session thu thập sau khi triển khai; visitor mới vẫn chạy được với history rỗng.
