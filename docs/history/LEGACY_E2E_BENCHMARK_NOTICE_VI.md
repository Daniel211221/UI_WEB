# Ghi chú legacy E2E benchmark (đã ngừng dùng)

`ml_service/tests/verify_e2e_integration.py` từ source R3 cũ là script one-off cho máy phát triển trước đó. Nó hardcode đường dẫn workspace Windows, Java/Tomcat cụ thể, context path và database `Technomous_DB`; nó cũng kiểm tra endpoint Behavior Python cũ đã bị vô hiệu hóa trong R3 hiện tại.

Để tránh teammate vô tình chạy một benchmark nhắm tới database cũ/không đúng môi trường, script được đưa khỏi `ml_service/tests/` trong release branch và chỉ giữ trạng thái lịch sử qua Git history. Không dùng nó làm acceptance test của R3_FINAL.

Bộ test có thể chạy hiện tại:
- Java: `.\mvnw.cmd clean test` (xem `README.md`).
- Python API: cài `ml_service/requirements-api.txt`, chạy API, kiểm tra `/health` và `/api/classify-review` theo `docs/release/SETUP_R3_FINAL_VI.md`.
- Database: `database/INSTALL_R3_FINAL.sql` + read-only verifier.
- Browser/Tomcat E2E: chạy theo test plan môi trường mới; chưa có PASS sau overlay.
