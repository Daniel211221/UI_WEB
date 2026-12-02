# HƯỚNG DẪN GỘP VÀ CHẠY — CATBOOST VISITOR-HISTORY

## Cách dễ nhất
Dùng ZIP `Behavior_CatBoost_UI_MOI_NHAT_Ready_20261119.zip`: giải nén, mở folder `UI_WEB-main`, cấu hình DB TEST, chạy SQL migration TEST, rồi `mvnw.cmd clean test` và `mvnw.cmd clean package`. Deploy WAR lên Tomcat TEST port 8081.

## Nếu phải gộp vào UI_MOI_NHAT đang có
1. Copy toàn bộ project UI_MOI_NHAT thành một bản TEST riêng.
2. Giải nén ZIP patch vào một folder riêng.
3. PowerShell tại folder patch:

```powershell
powershell -ExecutionPolicy Bypass -File .\MERGE_BEHAVIOR_CATBOOST.ps1 -ProjectRoot "D:\path\to\UI_MOI_NHAT\UI_WEB-main"
```

4. Script sao lưu file bị thay thế vào `.behavior-catboost-backup-<timestamp>`, chép code/model/test, xóa các model Behavior SVM cũ, không đụng thư mục images.
5. Review `admin_behavior.jsp` và `admin_layout/sidebar.jsp` nếu nhóm có tùy biến riêng.
6. Trong SSMS chọn `Technomous_DB_BEHAVIOR_TEST`, chạy `database/behavior_catboost_visitor_history_migration_TEST.sql`. Không chạy trên DB chính.
7. JDK 21, Tomcat 11, set `DB_URL`, `DB_USER`, `DB_PASSWORD` ở Tomcat TEST, chạy:

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd clean package
```

8. Deploy WAR lên Tomcat TEST 8081; mở `/admin/behavior`, xác nhận model version `behavior-catboost-visitor-history-d5-59f-20261119`, thử xem sản phẩm và thêm giỏ.

## Ghi chú xác minh
Maven/JUnit và SQL Server/Tomcat E2E chưa chạy được trong container vì Maven Central DNS không truy cập. Không chuyển sang DB chính/port 8080 trước khi test các bước trên thành công.
