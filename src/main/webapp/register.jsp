<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body {
            background-color: #f8f9fa;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
        }
        .main-content {
            flex: 1 0 auto;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 0;
        }
        .register-container {
            width: 100%;
            max-width: 500px;
            background: #ffffff;
            border-radius: 15px;
            padding: 35px 30px;
            box-shadow: 0px 10px 25px rgba(0,0,0,0.08);
        }
        .password-toggle-icon {
            position: absolute;
            right: 30px;
            top: 10px; /* Căn chỉnh lại để không đè lên icon validation của Bootstrap */
            cursor: pointer;
            color: #6c757d;
            font-size: 1.1rem;
            z-index: 10;
        }
        .form-control { border-radius: 8px; }
        .invalid-feedback { font-weight: bold; }
        footer { flex-shrink: 0; }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<div class="main-content">
    <div class="container d-flex justify-content-center">
        <div class="register-container">
            <h3 class="text-center mb-4 fw-bold">ĐĂNG KÝ TÀI KHOẢN</h3>

            <c:if test="${not empty errorUser}">
                <div class="alert alert-danger text-center py-2 fw-bold">${errorUser}</div>
            </c:if>
            <c:if test="${not empty message}">
                <div class="alert alert-success text-center py-2">${message}</div>
            </c:if>

            <form action="register" method="post" novalidate class="needs-validation">
                <div class="mb-3">
                    <label class="form-label fw-semibold">Họ và tên</label>
                    <input type="text" class="form-control" name="fullname" value="${fullname}" placeholder="VD: Nguyễn Văn A" required>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Email (để nhận hóa đơn)</label>
                    <input type="email" class="form-control" name="email" value="${email}" placeholder="Nhập địa chỉ email..." required>
                    <div class="invalid-feedback">Email của bạn chưa đúng định dạng (ví dụ: example@gmail.com)</div>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Tên đăng nhập</label>
                    <input type="text"
                           class="form-control"
                           name="username"
                           value="${username}"
                           placeholder="Nhập username (từ 8 ký tự)..."
                           pattern="^[a-zA-Z0-9_]{8,}$"
                           minlength="8"
                           required>
                    <div class="invalid-feedback">Username ≥ 8 ký tự, chỉ gồm chữ, số hoặc dấu _</div>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Số điện thoại</label>
                    <input type="text" class="form-control ${not empty errorPhone ? 'is-invalid' : ''}" name="phone" value="${phone}" placeholder="Nhập đủ 10 chữ số..." maxlength="10" pattern="\d{10}" oninput="this.value = this.value.replace(/[^0-9]/g, '');" required>
                    <div class="invalid-feedback">${not empty errorPhone ? errorPhone : 'Số điện thoại phải đủ 10 chữ số'}</div>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Địa chỉ giao hàng</label>
                    <input type="text" class="form-control" name="address" value="${address}" placeholder="Nhập địa chỉ của bạn..." required>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="password" class="form-control ${not empty errorPass ? 'is-invalid' : ''}" name="password" placeholder="MK 8 kí tự phải có kí tự đặc biệt" pattern="^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$" style="padding-right: 45px;" required>
                        <div class="invalid-feedback">Mật khẩu phải ≥ 8 ký tự, có ít nhất 1 số và 1 ký tự đặc biệt (!@#$%^&*)</div>
                        <div class="password-toggle-icon" onclick="togglePass('password', 'toggleIcon1')">
                            <i class="bi bi-eye-slash" id="toggleIcon1"></i>
                        </div>
                    </div>
                </div>

                <div class="mb-4">
                    <label class="form-label fw-semibold">Xác nhận mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="confirm_password" class="form-control ${not empty errorPass ? 'is-invalid' : ''}" name="confirm_password" placeholder="Nhập lại mật khẩu..." style="padding-right: 45px;" required>
                        <div class="invalid-feedback">Mật khẩu xác nhận không khớp</div>
                        <div class="password-toggle-icon" onclick="togglePass('confirm_password', 'toggleIcon2')">
                            <i class="bi bi-eye-slash" id="toggleIcon2"></i>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn btn-success w-100 py-2 fw-bold">TẠO TÀI KHOẢN</button>

                <div class="text-center mt-3">
                    <span class="small">Đã có tài khoản? </span>
                    <a href="login.jsp" class="text-decoration-none small fw-bold text-primary">Đăng nhập ngay</a>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp" />

<script>
    function togglePass(fieldId, iconId) {
        const passwordField = document.getElementById(fieldId);
        const toggleIcon = document.getElementById(iconId);
        if (passwordField.type === "password") {
            passwordField.type = "text";
            toggleIcon.classList.replace("bi-eye-slash", "bi-eye");
        } else {
            passwordField.type = "password";
            toggleIcon.classList.replace("bi-eye", "bi-eye-slash");
        }
    }

    (() => {
        'use strict';
        const forms = document.querySelectorAll('.needs-validation');
        Array.from(forms).forEach(form => {
            form.addEventListener('submit', event => {
                if (!form.checkValidity()) {
                    event.preventDefault();
                    event.stopPropagation();
                }
                form.classList.add('was-validated');
            }, false);
        });
    })();

    // PHỤC HỒI CÁC THÔNG BÁO LỖI TÙY CHỈNH
    const emailInput = document.querySelector('input[name="email"]');
    emailInput.addEventListener("invalid", function () { this.setCustomValidity("Email của bạn chưa đúng định dạng (ví dụ: example@gmail.com)"); });
    emailInput.addEventListener("input", function () { this.setCustomValidity(""); });

    const usernameInput = document.querySelector('input[name="username"]');
    usernameInput.addEventListener("invalid", function () {
        if (this.value.trim() === "") this.setCustomValidity("Tên đăng nhập không được để trống");
        else this.setCustomValidity("Username ≥ 4 ký tự, chỉ gồm chữ, số hoặc dấu _");
    });
    usernameInput.addEventListener("input", function () { this.setCustomValidity(""); });

    const phoneInput = document.querySelector('input[name="phone"]');
    phoneInput.addEventListener("invalid", function () { this.setCustomValidity("Số điện thoại phải đủ 10 chữ số"); });
    phoneInput.addEventListener("input", function () { this.setCustomValidity(""); });

    const passwordInput = document.getElementById("password");
    passwordInput.addEventListener("invalid", function () { this.setCustomValidity("Mật khẩu phải ≥ 8 ký tự, có ít nhất 1 số và 1 ký tự đặc biệt"); });
    passwordInput.addEventListener("input", function () {
        this.setCustomValidity("");
        confirmPasswordInput.dispatchEvent(new Event('input'));
    });

    const confirmPasswordInput = document.getElementById("confirm_password");
    confirmPasswordInput.addEventListener("input", function () {
        if (this.value !== passwordInput.value) this.setCustomValidity("Mật khẩu xác nhận không khớp");
        else this.setCustomValidity("");
    });
</script>
</body>
</html>