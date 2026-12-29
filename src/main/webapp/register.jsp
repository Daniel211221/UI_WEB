<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng ký - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --radius-card: 24px;
            --radius-input: 14px;
            --radius-pill: 999px;
        }

        body {
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .back-to-home {
            position: fixed;
            top: 20px;
            left: 24px;
            z-index: 1000;
            text-decoration: none;
            transition: transform 0.25s ease, opacity 0.25s ease;
        }

        .back-to-home:hover {
            transform: scale(1.04);
            opacity: 0.9;
        }

        .main-content {
            flex: 1 0 auto;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 72px 16px 64px;
        }

        .register-container {
            width: 100%;
            max-width: 500px;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 44px 40px;
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.04);
            animation: fadeUp 0.6s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        @media (max-width: 576px) {
            .register-container {
                padding: 32px 22px;
                border-radius: 20px;
            }
            .back-to-home {
                position: static;
                display: inline-flex !important;
                margin: 20px 0 0 20px;
            }
            .main-content {
                padding-top: 24px;
            }
        }

        .brand-eyebrow {
            display: inline-block;
            font-size: 0.7rem;
            font-weight: 700;
            letter-spacing: 0.22em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            padding: 5px 14px;
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-pill);
            background: var(--bg-subtle);
            margin-bottom: 14px;
        }

        .register-title {
            font-size: 1.75rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 6px;
        }

        .register-subtitle {
            font-size: 0.9rem;
            color: var(--ink-secondary);
            margin-bottom: 28px;
        }

        .alert-custom-danger {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-input);
            font-size: 0.88rem;
            font-weight: 600;
            padding: 12px 16px;
            margin-bottom: 20px;
        }

        .alert-custom-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            border-radius: var(--radius-input);
            font-size: 0.88rem;
            font-weight: 500;
            padding: 12px 16px;
            margin-bottom: 20px;
        }

        .form-label {
            font-size: 0.78rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 7px;
        }

        .form-control {
            border-radius: var(--radius-input);
            padding: 12px 16px;
            font-size: 0.93rem;
            color: var(--ink-primary);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            transition: all 0.2s ease;
        }

        .form-control::placeholder {
            color: var(--ink-muted);
        }

        .form-control:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
            color: var(--ink-primary);
        }

        /* Icon mắt căn chuẩn với chiều cao ô input */
        .password-toggle-icon {
            position: absolute;
            right: 16px;
            top: 0;
            height: 46px;
            cursor: pointer;
            color: var(--ink-secondary);
            font-size: 1.12rem;
            z-index: 10;
            display: flex;
            align-items: center;
            transition: color 0.2s ease;
        }

        .password-toggle-icon:hover {
            color: var(--ink-primary);
        }

        .invalid-feedback {
            font-size: 0.8rem;
            margin-top: 6px;
        }

        .btn-register-submit {
            width: 100%;
            height: 48px;
            border-radius: var(--radius-pill);
            font-size: 0.94rem;
            font-weight: 700;
            letter-spacing: 0.03em;
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            margin-top: 8px;
            transition: all 0.25s ease;
        }

        .btn-register-submit:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .register-links {
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid var(--border-subtle);
            text-align: center;
            font-size: 0.88rem;
            color: var(--ink-secondary);
        }

        .register-links a {
            color: var(--ink-primary);
            text-decoration: none;
            font-weight: 600;
            transition: opacity 0.2s ease;
        }

        .register-links a:hover {
            text-decoration: underline;
            opacity: 0.8;
        }

        footer {
            flex-shrink: 0;
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(18px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>

<a href="home" class="back-to-home d-flex align-items-center">
    <img src="images/logo-1.png" alt="Technomous Logo" style="height: 56px; width: auto; border-radius: 12px;" class="me-2">
</a>

<div class="main-content">
    <div class="container d-flex justify-content-center">
        <div class="register-container">
            <div class="text-center">
                <span class="brand-eyebrow">Technomous</span>
                <h3 class="register-title">ĐĂNG KÝ TÀI KHOẢN</h3>
                <p class="register-subtitle">Tạo tài khoản mới để mua sắm nhanh chóng hơn</p>
            </div>

            <c:if test="${not empty errorUser}">
                <div class="alert-custom-danger text-center">
                    <i class="bi bi-exclamation-circle me-1"></i>${errorUser}
                </div>
            </c:if>

            <c:if test="${not empty message}">
                <div class="alert-custom-success text-center">
                    <i class="bi bi-check-circle me-1"></i>${message}
                </div>
            </c:if>

            <form action="register" method="post" novalidate class="needs-validation">
                <div class="mb-3">
                    <label class="form-label">Họ và tên</label>
                    <input type="text" class="form-control" name="fullname" value="${fullname}" placeholder="VD: Nguyễn Văn A" required>
                </div>

                <div class="mb-3">
                    <label class="form-label">Email (để nhận hóa đơn)</label>
                    <input type="email" class="form-control"
                           name="email" value="${email}" placeholder="Nhập địa chỉ email..." required>
                    <div class="invalid-feedback fw-bold">
                        Email của bạn chưa đúng định dạng (ví dụ: example@gmail.com)
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Tên đăng nhập</label>
                    <input type="text" class="form-control"
                           name="username"
                           value="${username}"
                           placeholder="Nhập username..."
                           pattern="^[a-zA-Z0-9_]{4,}$"
                           required>
                    <div class="invalid-feedback fw-bold">
                        Username ≥ 4 ký tự, chỉ gồm chữ, số hoặc dấu _
                    </div>
                </div>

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
                           oninput="this.value = this.value.replace(/[^0-9]/g, '');"
                           required>

                    <div class="invalid-feedback fw-bold">
                        ${not empty errorPhone ? errorPhone : 'Số điện thoại phải đủ 10 chữ số'}
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Địa chỉ giao hàng</label>
                    <input type="text" class="form-control" name="address" value="${address}" placeholder="Nhập địa chỉ của bạn..." required>
                </div>

                <%-- Mật khẩu --%>
                <div class="mb-3">
                    <label class="form-label">Mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="password"
                               class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                               name="password"
                               placeholder="MK 8 kí tự phải có kí tự đặc biệt"
                               pattern="^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$"
                               style="padding-right: 46px;"
                               required>

                        <div class="invalid-feedback fw-bold">
                            Mật khẩu phải ≥ 8 ký tự, có ít nhất 1 số và 1 ký tự đặc biệt (!@#$%^&*)
                        </div>
                        <div class="password-toggle-icon" onclick="togglePass('password', 'toggleIcon1')">
                            <i class="bi bi-eye-slash" id="toggleIcon1"></i>
                        </div>
                    </div>
                </div>

                <%-- Xác nhận lại mật khẩu --%>
                <div class="mb-4">
                    <label class="form-label">Xác nhận mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="confirm_password"
                               class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                               name="confirm_password"
                               placeholder="Nhập lại mật khẩu..."
                               style="padding-right: 46px;"
                               required>

                        <c:if test="${not empty errorPass}">
                            <div class="invalid-feedback fw-bold d-block">${errorPass}</div>
                        </c:if>

                        <div class="invalid-feedback fw-bold">
                            Mật khẩu xác nhận không khớp
                        </div>
                        <div class="password-toggle-icon" onclick="togglePass('confirm_password', 'toggleIcon2')">
                            <i class="bi bi-eye-slash" id="toggleIcon2"></i>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn-register-submit">TẠO TÀI KHOẢN</button>

                <div class="register-links">
                    <span>Đã có tài khoản? </span>
                    <a href="login.jsp">Đăng nhập ngay</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // Hàm dùng chung cho cả 2 ô mật khẩu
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
    // Kích hoạt Bootstrap validation UI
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
    // EMAIL
    const emailInput = document.querySelector('input[name="email"]');
    emailInput.addEventListener("invalid", function () {
        this.setCustomValidity("Email của bạn chưa đúng định dạng (ví dụ: example@gmail.com)");
    });
    emailInput.addEventListener("input", function () {
        this.setCustomValidity("");
    });

    // USERNAME
    const usernameInput = document.querySelector('input[name="username"]');
    usernameInput.addEventListener("invalid", function () {
        if (this.value.trim() === "") {
            this.setCustomValidity("Tên đăng nhập không được để trống");
        } else {
            this.setCustomValidity("Username ≥ 4 ký tự, chỉ gồm chữ, số hoặc dấu _");
        }
    });
    usernameInput.addEventListener("input", function () {
        this.setCustomValidity("");
    });

    // PHONE
    const phoneInput = document.querySelector('input[name="phone"]');
    phoneInput.addEventListener("invalid", function () {
        this.setCustomValidity("Số điện thoại phải đủ 10 chữ số");
    });
    phoneInput.addEventListener("input", function () {
        this.setCustomValidity("");
    });

    // PASSWORD
    const passwordInput = document.getElementById("password");
    passwordInput.addEventListener("invalid", function () {
        this.setCustomValidity("Mật khẩu phải ≥ 8 ký tự, có ít nhất 1 số và 1 ký tự đặc biệt");
    });
    passwordInput.addEventListener("input", function () {
        this.setCustomValidity("");
        confirmPasswordInput.dispatchEvent(new Event('input'));
    });

    // CONFIRM PASSWORD
    const confirmPasswordInput = document.getElementById("confirm_password");
    confirmPasswordInput.addEventListener("invalid", function () {
        if (this.value === "") {
            this.setCustomValidity("Vui lòng nhập lại mật khẩu");
        } else if (this.value !== passwordInput.value) {
            this.setCustomValidity("Mật khẩu xác nhận không khớp");
        }
    });
    confirmPasswordInput.addEventListener("input", function () {
        if (this.value !== passwordInput.value) {
            this.setCustomValidity("Mật khẩu xác nhận không khớp");
        } else {
            this.setCustomValidity("");
        }
    });

    document.querySelector("form").addEventListener("submit", function () {
        document.querySelectorAll("input").forEach(input => {
            if (input.type === "text" || input.type === "email") {
                input.value = input.value.trim();
            }
        });
    });
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>