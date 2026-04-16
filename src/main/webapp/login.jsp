<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        .back-to-home {
            position: fixed;
            top: 20px;
            left: 20px;
            z-index: 1000;
            text-decoration: none;
            transition: transform 0.3s ease;
        }
        .back-to-home:hover { transform: scale(1.1); }
        body {
            background: url('https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=1500') no-repeat center center fixed;
            background-size: cover;
        }
        .login-container {
            margin-top: 100px;
            max-width: 400px;
            background: rgba(240, 242, 245, 0.95);
            border-radius: 20px;
            padding: 40px 30px;
            box-shadow: 0px 10px 30px rgba(0,0,0,0.2);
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
            display: flex;
            align-items: center;
            z-index: 10;
        }
        .btn-primary {
            border-radius: 10px;
            font-weight: bold;
            background-color: #0d6efd;
        }
    </style>
</head>
<body>
<a href="home" class="back-to-home d-flex align-items-center">
    <img src="images/logo.png" alt="Technomous Logo" style="height: 70px; width: 130px; border-radius: 15px; " class="me-2">
    <span class="fw-bold text-dark d-none d-md-inline">Technomous</span>
</a>

<div class="container d-flex justify-content-center align-items-center" style="min-height: 100vh;">
    <div class="login-container">
        <h2 class="text-center mb-4 fw-bold">ĐĂNG NHẬP</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-danger text-center py-2">${error}</div>
        </c:if>

        <form action="login" method="post">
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

<jsp:include page="layout/footer.jsp" />

</body>
</html>