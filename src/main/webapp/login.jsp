<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - Technomous</title>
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

        .main-content {
            flex: 1 0 auto;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 64px 16px;
        }

        .login-container {
            width: 100%;
            max-width: 440px;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 48px 40px;
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.04);
            animation: fadeUp 0.6s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        @media (max-width: 576px) {
            .login-container {
                padding: 36px 24px;
                border-radius: 20px;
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
            margin-bottom: 16px;
        }

        .login-title {
            font-size: 1.85rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 8px;
        }

        .login-subtitle {
            font-size: 0.92rem;
            color: var(--ink-secondary);
            margin-bottom: 32px;
        }

        .alert-custom {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-input);
            font-size: 0.88rem;
            font-weight: 500;
            padding: 12px 16px;
            margin-bottom: 24px;
        }

        .form-label-custom {
            font-size: 0.8rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 8px;
            display: block;
        }

        .form-control {
            border-radius: var(--radius-input);
            padding: 13px 16px;
            font-size: 0.94rem;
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

        .password-toggle-icon {
            position: absolute;
            right: 16px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: var(--ink-secondary);
            font-size: 1.15rem;
            z-index: 10;
            transition: color 0.2s ease;
        }

        .password-toggle-icon:hover {
            color: var(--ink-primary);
        }

        .btn-login-submit {
            width: 100%;
            height: 48px;
            border-radius: var(--radius-pill);
            font-size: 0.95rem;
            font-weight: 600;
            letter-spacing: 0.01em;
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            transition: all 0.25s ease;
        }

        .btn-login-submit:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .login-links {
            margin-top: 28px;
            padding-top: 24px;
            border-top: 1px solid var(--border-subtle);
            text-align: center;
            font-size: 0.88rem;
        }

        .login-links a {
            color: var(--ink-secondary);
            text-decoration: none;
            font-weight: 500;
            transition: color 0.2s ease;
        }

        .login-links a:hover {
            color: var(--ink-primary);
            text-decoration: underline;
        }

        .login-links .divider {
            color: #d1d1d6;
            margin: 0 10px;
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

<jsp:include page="layout/header.jsp" />

<div class="main-content">
    <div class="container d-flex justify-content-center">
        <div class="login-container">
            <div class="text-center">
                <span class="brand-eyebrow">Technomous</span>
                <h2 class="login-title">ĐĂNG NHẬP</h2>
                <p class="login-subtitle">Chào mừng bạn quay trở lại với hệ thống</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert-custom text-center">
                    <i class="bi bi-exclamation-circle me-1"></i>${error}
                </div>
            </c:if>

            <form action="login" method="post">
                <input type="hidden" name="redirectUrl" value="${not empty param.url ? param.url : requestScope.url}">

                <div class="mb-3">
                    <label class="form-label-custom">Tên đăng nhập</label>
                    <input type="text" class="form-control" name="username" placeholder="Nhập username..." required>
                </div>

                <div class="mb-4">
                    <label class="form-label-custom">Mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" id="password" name="password"
                               class="form-control"
                               placeholder="Nhập mật khẩu..."
                               required
                               style="padding-right: 46px;">
                        <div class="password-toggle-icon" onclick="togglePassword()">
                            <i class="bi bi-eye-slash" id="toggleIcon"></i>
                        </div>
                    </div>
                </div>

                <button type="submit" class="btn-login-submit">Đăng nhập</button>

                <div class="login-links">
                    <a href="forgot_password.jsp">Quên mật khẩu?</a>
                    <span class="divider">|</span>
                    <a href="register.jsp" class="fw-semibold text-dark">Tạo tài khoản mới</a>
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