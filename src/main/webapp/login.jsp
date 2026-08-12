<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* Thiết lập Layout tổng thể để đẩy footer lên */
        body {
            background-color: #f8f9fa;
            display: flex;
            flex-direction: column;
            min-height: 100vh; /* Full chiều cao màn hình */
            margin: 0;
        }

        /* Phần nội dung chính sẽ chiếm hết khoảng trống ở giữa */
        .main-content {
            flex: 1 0 auto;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 50px 0; /* Thu nhỏ khoảng cách background/nội dung */
        }

        .login-container {
            width: 100%;
            max-width: 400px;
            background: #ffffff;
            border-radius: 20px;
            padding: 40px 30px;
            box-shadow: 0px 10px 25px rgba(0,0,0,0.08);
        }

        .form-control {
            border-radius: 10px;
            padding: 12px 15px;
            border: 1px solid #ced4da;
        }

        .password-toggle-icon {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            font-size: 1.2rem;
            z-index: 10;
        }

        .btn-primary {
            border-radius: 10px;
            font-weight: bold;
            background-color: #0d6efd;
            border: none;
            transition: all 0.3s ease;
        }

        .btn-primary:hover {
            background-color: #0b5ed7;
            transform: translateY(-1px);
        }

        /* Đảm bảo footer nằm sát dưới cùng nội dung */
        footer {
            flex-shrink: 0;
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<div class="main-content">
    <div class="container d-flex justify-content-center">
        <div class="login-container">
            <h2 class="text-center mb-4 fw-bold">ĐĂNG NHẬP</h2>

            <c:if test="${not empty error}">
                <div class="alert alert-danger text-center py-2">${error}</div>
            </c:if>

            <form action="login" method="post">
                <input type="hidden" name="redirectUrl" value="${not empty param.url ? param.url : requestScope.url}">
                <div class="mb-3">
                    <label class="form-label fw-semibold">Tên đăng nhập</label>
                    <input type="text" class="form-control" name="username" placeholder="Nhập username..." required>
                </div>

                <div class="mb-4">
                    <label class="form-label fw-semibold">Mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="password" name="password"
                               class="form-control"
                               placeholder="Nhập mật khẩu..."
                               required
                               style="padding-right: 45px;">
                        <div class="password-toggle-icon" onclick="togglePassword()">
                            <i class="bi bi-eye-slash" id="toggleIcon"></i>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2">Đăng nhập</button>

                <div class="text-center mt-4">
                    <a href="forgot_password.jsp" class="text-decoration-none small text-primary">Quên mật khẩu?</a>
                    <span class="mx-1 text-muted">|</span>
                    <a href="register.jsp" class="text-decoration-none small text-primary">Tạo tài khoản mới</a>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp" />

<script>
    function togglePassword() {
        const passwordField = document.getElementById("password");
        const toggleIcon = document.getElementById("toggleIcon");

        if (passwordField.type === "password") {
            passwordField.type = "text";
            toggleIcon.classList.replace("bi-eye-slash", "bi-eye");
        } else {
            passwordField.type = "password";
            toggleIcon.classList.replace("bi-eye", "bi-eye-slash");
        }
    }
</script>

</body>
</html>