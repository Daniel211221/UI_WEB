# R3_FINAL — hướng dẫn cài đặt và chạy trên Windows

> **Mục đích:** hướng dẫn thành viên clone branch `R3_FINAL` về máy mới, cài schema, cấu hình môi trường và chạy website/API. Đây là hướng dẫn cho môi trường demo/đồ án, không phải hướng dẫn production.

## 1. Thành phần và yêu cầu

- Windows 11 (PowerShell 5.1 được hỗ trợ).
- JDK 21 (đã kiểm chứng dự án build bằng Eclipse Temurin 21.0.13).
- Apache Tomcat 11.x.
- SQL Server 2017 (14.x) trở lên; SQL Server 2022 cũng phù hợp.
- Python 3.11 cho Sentiment V2 FastAPI.
- Có quyền tạo database trong SQL Server khi cài mới; có SQL Server login được cấp quyền đọc/ghi vào database ứng dụng.

## 2. Lấy source

Clone repository của nhóm rồi checkout branch `R3_FINAL`. Mở thư mục có `pom.xml` làm project root. Không copy `target/`, `.git/`, file backup hoặc database dump từ máy người khác.

Thư mục `src/main/webapp/images/` là bộ ảnh dùng chung của nhóm. Branch nền hiện có 864 ảnh. Hai file cần Tú bổ sung theo kiểm kê là:

- `src/main/webapp/images/Logo -2.png` — **được `layout/header.jsp` tham chiếu trực tiếp**, nên cần có trước khi nghiệm thu giao diện.
- `src/main/webapp/images/sliders/Apple-MacBook-Pro-M4-hero.webp` — file có trong inventory source trước đó nhưng chưa có trong bộ ảnh branch; kiểm tra lại với Tú xem có còn dùng ở slider hay chỉ là asset lịch sử.

Không cần copy cả bộ ảnh lần nữa nếu folder dùng chung đã có sẵn trong clone.

## 3. Cài database bằng một file SQL

Dùng duy nhất file:

`database/INSTALL_R3_FINAL.sql`

1. Mở SSMS và kết nối SQL Server bằng tài khoản có quyền `CREATE DATABASE`.
2. Mở file trên trong một query window mới, để context ở `master`.
3. Chọn toàn bộ file và nhấn F5 một lần. Không bật SQLCMD Mode.
4. Chỉ coi là cài đặt thành công khi Messages không có lỗi và có cả dòng `PASSWORD SECURITY:` lẫn `R3 FINAL FRESH INSTALL PASS:`.
5. Chạy tiếp `database/VERIFY_R3_FINAL_READ_ONLY.sql`; file này chỉ truy vấn schema/seed và không sửa database.

Installer tạo database mới có tên `Technomous_DB_R3_FINAL`. Nó **từ chối chạy nếu database đó đã tồn tại**, không xóa/ghi đè database nào. Nó không tác động `Technomous_DB_R3_INSTALL_TEST`, `Technomous_DB_BEHAVIOR_TEST` hoặc các database cũ khác.

Installer bao gồm schema nền, password reset, FeedbackAnalysis/Sentiment, Behavior K5 sessionization, visitor history, idempotency và seed demo. Để tránh SQL Server Error 1785 (multiple cascade paths), FK `CustomerBehaviorAuxEvent.user_id` dùng `NO ACTION`; FK `related_session_id` dùng `SET NULL`, còn FK `CustomerBehaviorSession.user_id` dùng `SET NULL`. File K5 `_TEST.sql` cũng đã được đồng bộ quy tắc này cho trường hợp tạo bảng AuxEvent mới. Vì vậy thao tác xóa User có AuxEvent còn `user_id` phải xử lý các AuxEvent liên quan trước; luồng admin hiện tại chỉ khóa/mở tài khoản, không hard-delete User. Với database mới tạo từ installer, **không chạy thêm** các file TEST migration rời bên cạnh; các file `_TEST.sql` còn lại chỉ dành cho tình huống nâng cấp database TEST cũ theo đúng guard của chúng. `feedback_sentiment_svm.sql` đã được chuyển vào `docs/history/legacy-sql/` vì nó trỏ tới tên database legacy `Technomous_DB`; không chạy file lịch sử đó.

**Giới hạn xác minh:** script được dựng từ candidate fresh-install v1.4, rà soát và điều chỉnh theo contract K5 hiện tại. Nó chưa được thực thi trên SQL Server trong môi trường tạo gói. Do đó cần kết quả PASS từ SSMS trên máy nhóm trước khi tuyên bố clean-install runtime đã được nghiệm thu.

## 4. SQL login và biến môi trường

Installer tạo database/schema/data demo, **không tạo SQL Server login hoặc mật khẩu SQL**. Người quản trị SQL Server cần cấp cho login ứng dụng quyền tối thiểu phù hợp (thường `db_datareader` và `db_datawriter` trên database `Technomous_DB_R3_FINAL`; quyền tạo database không cần cho ứng dụng lúc chạy).

Từ thư mục project root, trong cửa sổ PowerShell sẽ dùng để khởi động Tomcat, chạy:

```powershell
.\tools\Set-R3-Final-Environment.ps1
```

Script hỏi SQL username và password bằng secure prompt; password chỉ được đặt trong process environment hiện tại, không ghi ra file và không được in ra màn hình. Giá trị mặc định của `DB_URL` trỏ tới `Technomous_DB_R3_FINAL` trên `localhost:1433`. Sửa tham số `-SqlServer` và `-Port` nếu SQL Server đặt ở máy/cổng khác.

Các biến được đặt:

- `DB_URL`, `DB_USER`, `DB_PASSWORD` — JDBC connection.
- `ML_SERVICE_MODE=PRIMARY`, `ML_SERVICE_BASE_URL=http://127.0.0.1:8000`, `ML_SERVICE_TIMEOUT_MS=800`.

Không lưu `DB_PASSWORD`, `MAIL_APP_PASSWORD` hoặc credential khác trong `.ps1`, `.env`, README, ZIP hay Git. Nếu bật gửi email/password reset, cấu hình `MAIL_USERNAME` và `MAIL_APP_PASSWORD` trong môi trường chạy; không có SMTP credential mặc định trong package.

## 5. Cài và chạy Sentiment V2 Python API

Mở PowerShell riêng tại project root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r ml_service\requirements-api.txt
.\run_ml_service.ps1
```

API bind vào `127.0.0.1:8000`. Kiểm tra `http://127.0.0.1:8000/health`. Sentiment V2 Python là đường inference ưu tiên khi `ML_SERVICE_MODE=PRIMARY`; Java có fallback V2/V1 khi API lỗi hoặc contract không hợp lệ. Nếu muốn chạy Java fallback mà không bật API, đặt `ML_SERVICE_MODE=OFF` trong cửa sổ Tomcat.

Behavior SVM K5 RBF chạy trực tiếp trong Java; Python `/api/predict-behavior` trả HTTP 410 có chủ đích. Không cài lại model Behavior Python cũ làm runtime.

## 6. Build và deploy website

Trong PowerShell đã chọn JDK 21, tại project root:

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd package
```

Chỉ deploy nếu cả hai lệnh có `BUILD SUCCESS`. WAR tạo tại:

`target/UI_WEB-1.0-SNAPSHOT.war`

Copy WAR vào `CATALINA_BASE\webapps`. Giữ nguyên tên WAR thì context path mặc định là `/UI_WEB-1.0-SNAPSHOT`; đổi tên thành `ROOT.war` nếu muốn chạy ở `/`. Mở Tomcat sau khi đã đặt các biến môi trường trong **cùng process/cửa sổ** (hoặc cấu hình chúng trong service wrapper/run configuration của Tomcat).

## 7. Kiểm tra sau khi chạy

- Trang login/home tải được.
- Đăng nhập demo Admin và Customer ở tài liệu `DEMO_ACCOUNTS_R3_FINAL_VI.md`.
- `/health` của Python API trả trạng thái healthy.
- Kiểm tra feedback sentiment, Behavior admin dashboard, add-to-cart, checkout và các thao tác admin/cancel theo test plan của nhóm.
- Bổ sung Logo trước visual acceptance. Build Maven không xác nhận ảnh được hiển thị đúng.

## 8. Những script không dùng cho clean install

- `database/behavior_catboost_visitor_history_migration_TEST.sql`, `database/behavior_svm_k5_sessionization_migration_TEST.sql`, `database/sentiment_inference_source_migration_TEST.sql`: migrations TEST có guard database riêng; không chạy sau `INSTALL_R3_FINAL.sql`.
- File sentiment SQL cũ đã đưa vào `docs/history/legacy-sql/` vì nó `USE Technomous_DB`.
- E2E benchmark cũ đã đưa ra khỏi `ml_service/tests/` vì hardcode workspace/JDK/Tomcat/database cũ. Không chạy như acceptance test của R3_FINAL.

## 9. Kiến trúc và giới hạn cần biết

- Sentiment: Python FastAPI V2 là primary, Java V2/V1 là fallback.
- Behavior: Java Behavior SVM K5 RBF với 59 features; `PURCHASE` là outcome, không phải prefix input.
- Cart action idempotency hiện dựa trên `HttpSession`, giới hạn trong một Tomcat/session; không tuyên bố exactly-once bền vững đa node hoặc sau khi mất session/process.
- Aspect Highlights là keyword-based aspect grouping, không phải ABSA model được huấn luyện độc lập.
- Tài liệu model card và research limitations nằm dưới `docs/behavior-svm-k5-rbf/`, `docs/sentiment-v2/` và `docs/behavior-catboost-d5/`.
