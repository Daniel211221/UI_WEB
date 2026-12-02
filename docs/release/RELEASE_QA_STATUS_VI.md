# R3_FINAL — trạng thái kiểm thử và giới hạn phát hành

Ngày kiểm tra trên máy Windows của người dùng: 02-12-2026 (GMT+7).

## Đã được người dùng chạy trên worktree `R3_FINAL`

| Kiểm tra | Kết quả | Bằng chứng/giới hạn |
|---|---|---|
| `mvnw.cmd clean test` | PASS | 49 tests; 0 failures; 0 errors; 0 skipped; BUILD SUCCESS. |
| `mvnw.cmd package` | PASS | BUILD SUCCESS. |
| WAR size | 489,502,202 bytes (466.83 MiB) | File `target/UI_WEB-1.0-SNAPSHOT.war`; ignored by Git. |
| WAR SHA-256 | `429EA0B9522F9A95D81A4CEBEC98A7A728D91BB033D64AC7021BD7EBD8DFEC59` | Hash tại thời điểm package ngày 02-12-2026 05:12 +07. |
| WAR required entries | PASS | 1,095 ZIP entries; 0 required class/model entries missing. |
| WAR filename scan | No match | Không phát hiện `.env`, `technomous_db.sql`, `.pfx/.p12/.jks/.pem` theo pattern filename; không phải kiểm toán binary toàn diện. |
| Source size | 447.64 MiB | Đo trong working tree, loại `.git` và `target`, bao gồm 864 ảnh; không đại diện full remote clone/history. |
| Git ignore | PASS | `target/UI_WEB-1.0-SNAPSHOT.war` bị `.gitignore` bỏ qua; file docs sample không bị ignore. |

## Secret scan

Bộ quét heuristic đọc 235 file text và nêu 18 kết quả. Đối chiếu source cho thấy các kết quả là:
- biến mật khẩu nhận từ HTTP request (`password`, `oldPass`, `newPass`, `confirmPass`);
- biến `DB_PASSWORD`/`MAIL_APP_PASSWORD` lấy từ environment;
- field/class variable nhận giá trị ở runtime;
- password fixture trong `PasswordHasherTest`.

Không có giá trị bí mật được in ra trong báo cáo. Đây là rà soát theo pattern, không thay thế secret scanner toàn diện hoặc review từng file binary.

## Còn phải xác minh trên SQL Server/Tomcat

| Kiểm tra | Trạng thái |
|---|---|
| Chạy `database/INSTALL_R3_FINAL.sql` trên một SQL Server fresh database | NOT RUN — phải chạy SSMS; installer mới được static-reviewed. |
| `database/VERIFY_R3_FINAL_READ_ONLY.sql` sau cài đặt | Chờ fresh-install SQL PASS. |
| Login website với 15 demo users sau khi seed | Chưa chạy trong database fresh; các PHC seed đã được xác minh offline với Argon2id verifier. |
| Kết nối Tomcat 11 tới database `Technomous_DB_R3_FINAL` | Chưa chạy sau overlay branch. |
| Python API V2 trong môi trường Python 3.11 của teammate | Chưa chạy sau clone sạch. |
| Browser visual E2E | Chưa PASS; thiếu `images/Logo -2.png` và asset slider cần Tú xác nhận. |
| Checkout/cart/admin/cancel flows sau overlay trên Tomcat | Maven tests PASS nhưng chưa chạy browser E2E trên clean install. |

## Không được phóng đại

- Maven unit/integration tests pass không đồng nghĩa SQL Server hoặc Tomcat/browser E2E pass.
- Kiểm tra WAR entries không xác minh hành vi runtime.
- Không tuyên bố K5 raw-event-to-vector training pipeline tái lập đầy đủ; handoff ghi nhận parity từ vector 59 chiều trở đi.
- Không tuyên bố Sentiment V2 có gold evaluation trên domain laptop chỉ từ UIT-ViSFD smartphone GENERAL labels.
- CartActionRegistry là HttpSession-scoped; không có đảm bảo exactly-once bền vững trên nhiều node hoặc sau mất session/process crash.
