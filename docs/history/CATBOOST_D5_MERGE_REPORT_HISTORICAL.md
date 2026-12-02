> **HISTORICAL BASELINE REPORT — CATBOOST D5.** CatBoost D5 is retained as a research/baseline artifact and is not the active Behavior runtime in this candidate. The active runtime is Java Behavior SVM K5 RBF. See `README.md` and `FINAL_INTEGRATION_REPORT_VI.md`.

> **ARCHIVE / TÀI LIỆU LỊCH SỬ:** Báo cáo này mô tả một bản hợp nhất CatBoost D5 trước đây, không phải trạng thái runtime hiện tại của gói bàn giao. Trong bản hiện tại, Behavior active là Java SVM K5 RBF; CatBoost D5 chỉ được giữ làm legacy/reference. Xem `MERGE_REPORT_BEHAVIOR_SVM_K5_API_V1_VI.md` và `README.md` để biết trạng thái hiện tại.

# Báo cáo gộp UI_WEB-main với Behavior CatBoost D5

## Kết quả

- Đã lấy project `UI_WEB-main.zip` làm nền. ZIP gốc có cấu trúc hai tầng `UI_WEB-main/UI_WEB-main`; bản bàn giao chuẩn hóa thành một thư mục `UI_WEB-main/` chứa trực tiếp `pom.xml`, `src/`, `database/`, `ml/`.
- Đã thay runtime Behavior SVM V4D bằng CatBoost Visitor-History D5 (`behavior-catboost-visitor-history-d5-59f-20261119`).
- Giữ nguyên mô-đun Sentiment SVM, gồm model runtime, service, script huấn luyện và migration riêng.
- Giữ các servlet/controllers đang gọi `BehaviorTrackingService`; API công khai được patch giữ tương thích. `BehaviorPredictionDAO.findLatestLabelBySessionKey` vẫn tồn tại cho `BehaviorPersonalizationService`.
- Giữ `BehaviorAnalyticsDAO` và dashboard admin hiện có. `admin_behavior.jsp` chỉ nhận các thay đổi nội dung liên quan CatBoost; sidebar giữ CSS/layout gốc, chỉ đổi nhãn menu.
- `web.xml` được merge thêm filter visitor identity, không thay bằng file rút gọn của patch.
- `pom.xml` giữ version dependency của project gốc (không downgrade mssql-jdbc 13.2.1.jre11 hoặc Angus 2.0.4), đồng thời bổ sung Maven Compiler Plugin 3.13.0 và Surefire 3.2.5.
- Migration mới được đặt ở `database/behavior_catboost_visitor_history_migration_TEST.sql`; script chỉ chạy khi database hiện tại đúng tên `Technomous_DB_BEHAVIOR_TEST`.
- Cấu hình SmartTomcat đi kèm được chuyển sang HTTP 8081 và shutdown 8006 để dùng TEST.
- Loại khỏi source đang hoạt động các model/runtime/training artifacts Behavior SVM cũ; các file bị thay thế hoặc loại bỏ được đặt trong gói backup riêng.
- Bỏ `target/` và `out/` khỏi project đầu ra vì đó là build artifacts cũ, có thể chứa class/WAR V4D.

## Chưa xác nhận

Chưa chạy Maven/JUnit, SQL Server migration hoặc Tomcat E2E trong môi trường này. Cần người chạy kiểm tra trên Windows/JDK 21/SQL Server/Tomcat 11; dùng DB TEST và port 8081. Không deploy production trước khi các bước này pass.

## Lưu ý ảnh

Bản source đã upload không chứa thư mục ảnh website trong `src/main/webapp`; ảnh không được tự tạo hoặc lấy từ bản khác. Cần khôi phục thư mục ảnh từ source gốc/repository trước khi demo giao diện.
