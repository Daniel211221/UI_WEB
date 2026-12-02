# Tài nguyên ảnh dùng chung — R3_FINAL

Project dùng thư mục ảnh chung tại:

`src/main/webapp/images/`

Kiểm kê branch nền khi hợp nhất cho thấy 864 file ảnh giống SHA-256 với source R3, tổng khoảng 433.08 MiB. Không đưa lại cả thư mục ảnh vào overlay vì folder này đã được dùng chung trong repository.

## Còn thiếu so với source inventory

1. `src/main/webapp/images/Logo -2.png`
   - `src/main/webapp/layout/header.jsp` tham chiếu trực tiếp đường dẫn này.
   - Cần Tú bổ sung đúng tên file và đúng thư mục trước khi nghiệm thu giao diện header.
2. `src/main/webapp/images/sliders/Apple-MacBook-Pro-M4-hero.webp`
   - Có trong inventory source R3 nhưng không có ở branch nền.
   - Kiểm tra với Tú xem còn dùng trong slider hay chỉ là asset cũ trước khi thêm.

Không đổi tên file tùy tiện vì JSP/SQL seed có thể tham chiếu đường dẫn tương đối. Sau khi bổ sung, kiểm tra file tồn tại và mở trang home/header trên Tomcat.
