<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .back-to-home {
            position: fixed;
            top: 20px;
            left: 20px;
            z-index: 1000;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .back-to-home:hover {
            transform: scale(1.1); /* Hiệu ứng phóng to nhẹ khi di chuột vào */
        }

        .logo-icon {
            width: 50px; /* Độ lớn của Logo */
            height: 50px;
            border-radius: 12px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        }
        body {
            background: url('https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=1500') no-repeat center center fixed;
            background-size: cover;
        }
        .register-container { margin-top: 50px; margin-bottom: 50px; max-width: 450px; background: rgba(255, 255, 255, 0.95); border-radius: 15px; padding: 30px; box-shadow: 0px 0px 20px rgba(0,0,0,0.2); }
    </style>
</head>
<body>
<a href="home" class="back-to-home d-flex align-items-center">
    <img src="images/logo.png" alt="Technomous Logo" style="height: 70px; width: 130px; border-radius: 15px; " class="me-2">
    <span class="fw-bold text-dark d-none d-md-inline">Technomous</span>
</a>
<div class="container d-flex justify-content-center">
    <div class="register-container w-100">
        <h3 class="text-center mb-4 fw-bold">ĐĂNG KÝ TÀI KHOẢN</h3>

        <%-- Khung hiển thị thành công (Màu xanh) --%>
        <c:if test="${not empty message}">
            <div class="alert alert-success text-center py-2">${message}</div>
        </c:if>

        <form action="register" method="post">
            <%-- Họ và tên --%>
            <div class="mb-3">
                <label class="form-label">Họ và tên</label>
                <input type="text" class="form-control" name="fullname" value="${fullname}" placeholder="VD: Nguyễn Văn A" required>
            </div>

                <%-- Email --%>
            <div class="mb-3">
                <label class="form-label">Email (để nhận hóa đơn)</label>
                <input type="email" class="form-control ${not empty errorUser ? 'is-invalid' : ''}" name="email" value="${email}" placeholder="Nhập địa chỉ email..." required>
            </div>

                <%-- SĐT --%>
            <div class="mb-3">
                <label class="form-label">Số điện thoại</label>
                <input type="text"
                       class="form-control ${not empty errorPhone ? 'is-invalid' : ''}"
                       name="phone"
                       value="${phone}"
                       placeholder="Nhập đủ 10 chữ số..."
                       inputmode="numeric"
                       maxlength="10"
                       pattern="\d{10}"
                       title="Số điện thoại phải bao gồm đúng 10 chữ số (VD: 0987654321)"
                       oninput="this.value = this.value.replace(/[^0-9]/g, '');"
                       required>

                    <%-- Hiển thị lỗi từ Servlet nếu có --%>
                <c:if test="${not empty errorPhone}">
                    <div class="invalid-feedback fw-bold">${errorPhone}</div>
                </c:if>
            </div>

                <%-- Địa chỉ --%>
            <div class="mb-3">
                <label class="form-label">Địa chỉ giao hàng</label>
                <input type="text" class="form-control" name="address" value="${address}" placeholder="Nhập địa chỉ của bạn..." required>
            </div>

                <%-- Tên đăng nhập --%>
            <div class="mb-3">
                <label class="form-label">Tên đăng nhập</label>
                <input type="text" class="form-control ${not empty errorUser ? 'is-invalid' : ''}" name="username" value="${username}" placeholder="Nhập username..." required>
                <c:if test="${not empty errorUser}">
                    <div class="invalid-feedback fw-bold">${errorUser}</div>
                </c:if>
            </div>

                <%-- Mật khẩu --%>
                <div class="mb-3">
                    <label class="form-label">Mật khẩu</label>
                    <input type="password"
                           class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                           name="password"
                           placeholder="Ít nhất 8 ký tự, có số và ký tự đặc biệt..."
                           pattern="^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$"
                           title="Mật khẩu phải dài ít nhất 8 ký tự, bao gồm ít nhất 1 chữ số và 1 ký tự đặc biệt (!@#$%^&*)"
                           required>
                </div>

                <%-- Xác nhận lại mật khẩu --%>
                <div class="mb-3">
                    <label class="form-label">Xác nhận mật khẩu</label>
                    <input type="password"
                           class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                           name="confirm_password"
                           placeholder="Nhập lại mật khẩu..."
                           required>
                    <c:if test="${not empty errorPass}">
                        <div class="invalid-feedback fw-bold">${errorPass}</div>
                    </c:if>
                </div>
            <button type="submit" class="btn btn-success w-100 py-2 fw-bold">TẠO TÀI KHOẢN</button>

            <div class="text-center mt-3">
                <span class="small">Đã có tài khoản? </span>
                <a href="login.jsp" class="text-decoration-none small fw-bold text-primary">Đăng nhập ngay</a>
            </div>
        </form>
    </div>
</div>
</body>
</html>