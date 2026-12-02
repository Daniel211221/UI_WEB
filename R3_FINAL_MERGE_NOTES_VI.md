# R3_FINAL — ghi chú hợp nhất ban đầu

## Nguồn và nguyên tắc

- Branch đích: `R3_FINAL`.
- Commit nền đã kiểm kê: `67371752a0dbe835ce567b7ae801f6d56afec489` (`origin/support/phuoc` tại thời điểm Fetch).
- Source R3 được người dùng xuất từ `UI_WEB_Final_SVM_Integrated_TEST_Candidate`.
- Các file source R3 đã kiểm thử được dùng làm nền cho lần hợp nhất này; các file Phước-only không nằm trong danh sách loại bỏ được giữ nguyên để không làm mất dữ liệu nghiên cứu/phụ trợ.
- `admin_feedback.jsp` là ngoại lệ được ghép: giữ các form POST/CSRF và chức năng nghiệp vụ từ R3, nhận bố cục DataTables toolbar/viewport của commit Phước.

## Những nội dung không đưa vào branch

- Không chép thư mục `src/main/webapp/images/`; bộ ảnh là tài nguyên dùng chung của nhóm.
- Không đưa `technomous_db.sql` (database dump) vào Git.
- Không đưa các file cấu hình IDE/local `.ai`, `.classpath`, `.project`, `.settings`.
- Không giữ `run_web.bat` và `run_web.ps1` của nhánh Phước vì các script đó có đường dẫn JDK/Tomcat cá nhân và đặt DB URL về `Technomous_DB`, không phù hợp cấu hình R3 TEST.
- Hai ZIP review nội bộ lồng trong source R3 (`R3_PASSWORD_CLI_SOURCE_REVIEW.zip`, `R3_PASSWORD_SECURITY_SOURCE.zip`) không được commit như source dự án.

## Shared images — cần xác nhận trước nghiệm thu giao diện

Báo cáo so sánh ảnh ghi nhận 864 ảnh có ở cả hai cây có SHA-256 giống nhau. Source R3 có thêm hai đường dẫn chưa có trong worktree nền:

- `src/main/webapp/images/Logo -2.png`
- `src/main/webapp/images/sliders/Apple-MacBook-Pro-M4-hero.webp`

`src/main/webapp/layout/header.jsp` có tham chiếu trực tiếp tới `images/Logo -2.png`. Vì vậy, thư mục ảnh dùng chung mà nhóm cung cấp phải có file này (hoặc cần thống nhất một đường dẫn logo khác trước khi nghiệm thu). Ảnh slider MacBook cũng cần được đối chiếu với dữ liệu slider nếu dùng.

## Trạng thái

Đây là bước overlay source để chuẩn bị build/regression. Chưa phải xác nhận Maven/Tomcat/browser E2E mới nhất, chưa bao gồm SQL installer A–Z cuối cùng và chưa phải bản được push lên GitHub. Không đưa thông tin DB_PASSWORD, API key hoặc tài khoản cá nhân vào tài liệu này.
