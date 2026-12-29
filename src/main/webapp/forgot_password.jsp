<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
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

        .forgot-card {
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
            .forgot-card {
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

        .forgot-title {
            font-size: 1.8rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 8px;
        }

        .forgot-subtitle {
            font-size: 0.9rem;
            color: var(--ink-secondary);
            line-height: 1.55;
            margin-bottom: 30px;
        }

        .alert-custom-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            border-radius: var(--radius-input);
            font-size: 0.88rem;
            font-weight: 500;
            padding: 12px 16px;
            margin-bottom: 24px;
        }

        .alert-custom-danger {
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

        .btn-forgot-submit {
            width: 100%;
            height: 48px;
            border-radius: var(--radius-pill);
            font-size: 0.94rem;
            font-weight: 700;
            letter-spacing: 0.02em;
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            margin-top: 8px;
            transition: all 0.25s ease;
        }

        .btn-forgot-submit:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .forgot-links {
            margin-top: 26px;
            padding-top: 22px;
            border-top: 1px solid var(--border-subtle);
            text-align: center;
            font-size: 0.88rem;
        }

        .forgot-links a {
            color: var(--ink-secondary);
            text-decoration: none;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: color 0.2s ease;
        }

        .forgot-links a:hover {
            color: var(--ink-primary);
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
<body class="d-flex flex-column justify-content-between">

<div class="main-content">
    <div class="container d-flex justify-content-center">
        <div class="forgot-card">
            <div class="text-center">
                <span class="brand-eyebrow">Technomous</span>
                <h2 class="forgot-title">QUÊN MẬT KHẨU</h2>
                <p class="forgot-subtitle">Nhập địa chỉ email đã đăng ký để nhận mật khẩu mới qua hộp thư của bạn.</p>
            </div>

            <c:if test="${not empty message}">
                <div class="${status == 'success' ? 'alert-custom-success' : 'alert-custom-danger'} text-center">
                    <i class="bi ${status == 'success' ? 'bi-check-circle' : 'bi-exclamation-circle'} me-1"></i>${message}
                </div>
            </c:if>

            <form action="forgotPassword" method="post">
                <div class="mb-3">
                    <label class="form-label-custom">Email</label>
                    <input type="email" name="email" class="form-control"
                           placeholder="Nhập email của bạn..." required>
                </div>
                <button type="submit" class="btn-forgot-submit">GỬI MẬT KHẨU MỚI</button>
                <div class="forgot-links">
                    <a href="login.jsp">
                        <i class="bi bi-arrow-left"></i> Quay lại Đăng nhập
                    </a>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp" />

</body>
</html>