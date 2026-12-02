# Tài khoản demo R3_FINAL

> Chỉ dùng cho môi trường local/class demo. Không triển khai công khai với các tài khoản và mật khẩu mặc định này. Trước khi đưa hệ thống ra Internet, đổi mật khẩu hoặc vô hiệu hóa toàn bộ tài khoản demo.

## Mật khẩu dùng chung

`DemoOnly@2026`

Đã kiểm chứng offline bằng Argon2id verifier với cấu hình PHC trong SQL installer: cả 15 password hash seed đều xác thực được bằng mật khẩu demo này. SQL chỉ lưu Argon2id PHC hash riêng salt, không lưu mật khẩu dạng plaintext.

## Danh sách tài khoản

| User ID | Username | Role ID | Trạng thái |
|---:|---|---:|---|
| 1 | `demo_admin` | 1 | Active — tài khoản quản trị demo chính |
| 2 | `demo_customer` | 0 | Active — khách hàng demo chính |
| 3 | `demo_staff_03` | 2 | Active |
| 4 | `demo_customer_04` | 0 | Active |
| 5 | `demo_customer_05` | 0 | Active |
| 6 | `demo_customer_06` | 0 | Active |
| 7 | `demo_customer_07` | 0 | Active |
| 8 | `demo_staff_08` | 2 | Active |
| 9 | `demo_customer_09` | 0 | Active |
| 10 | `demo_customer_10` | 0 | Active |
| 11 | `demo_customer_11` | 0 | Active |
| 12 | `demo_customer_12` | 0 | Active |
| 13 | `demo_customer_13` | 0 | Active |
| 14 | `demo_staff_14` | 2 | Active |
| 15 | `demo_customer_15` | 0 | Active |

`role_id` được ghi đúng theo seed SQL; không suy diễn role name ngoài hai tài khoản demo chính. Phân quyền UI/API vẫn do server kiểm tra.

## Mapping role_id

- `role_id = 0`: Customer.
- `role_id = 1`: Admin (chỉ `demo_admin`).
- `role_id = 2`: Quản lý (`demo_staff_03`, `demo_staff_08`, `demo_staff_14`).

Installer có assertion kiểm tra số lượng và vai trò của 15 tài khoản này trước khi commit transaction.

## Lưu ý

- Các tài khoản này chỉ được tạo khi chạy `database/INSTALL_R3_FINAL.sql` trên database fresh mới.
- Chúng không tự động xuất hiện trong database R3 cũ đang dùng trên máy cá nhân.
- Không dùng `DB_USER`/`DB_PASSWORD` SQL Server để đăng nhập website; đây là hai loại tài khoản khác nhau.
- Nếu thay đổi hash seed hoặc đổi mật khẩu chung, phải cập nhật tài liệu này và kiểm tra lại login bằng ứng dụng.
