<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chỉnh sửa thông tin - Technomous</title>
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
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .edit-profile-wrapper {
            flex: 1 0 auto;
            padding: 56px 16px 72px;
        }

        .profile-edit-card {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 40px 36px;
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.04);
            animation: fadeUp 0.55s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        @media (max-width: 576px) {
            .profile-edit-card {
                padding: 28px 22px;
                border-radius: 20px;
            }
        }

        .brand-eyebrow {
            display: inline-block;
            font-size: 0.68rem;
            font-weight: 700;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            padding: 4px 12px;
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-pill);
            background: var(--bg-subtle);
            margin-bottom: 10px;
        }

        .page-title {
            font-size: 1.7rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin: 0;
        }

        .alert-custom-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            border-radius: var(--radius-input);
            font-size: 0.9rem;
            font-weight: 500;
            padding: 14px 18px;
        }

        .alert-custom-danger {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-input);
            font-size: 0.9rem;
            font-weight: 500;
            padding: 14px 18px;
        }

        .form-label-custom {
            font-size: 0.78rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 8px;
            display: block;
        }

        .form-control {
            border-radius: var(--radius-input);
            padding: 12px 16px;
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

        .btn-brand {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 12px 24px;
            font-size: 0.93rem;
            font-weight: 600;
            letter-spacing: 0.01em;
            transition: all 0.25s ease;
        }

        .btn-brand:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .btn-outline-dark-pill {
            background-color: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 12px 24px;
            font-size: 0.93rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }

        .btn-outline-dark-pill:hover {
            background-color: var(--bg-subtle);
            border-color: var(--ink-primary);
            color: var(--ink-primary);
        }

        .btn-change-pass {
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 7px 16px;
            font-size: 0.82rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
            transition: all 0.2s ease;
        }

        .btn-change-pass:hover {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        /* Icon ẩn hiện mật khẩu */
        .password-toggle {
            position: absolute;
            top: 50%;
            right: 16px;
            transform: translateY(-50%);
            cursor: pointer;
            color: var(--ink-secondary);
            font-size: 1.1rem;
            z-index: 10;
            transition: color 0.2s ease;
        }

        .password-toggle:hover {
            color: var(--ink-primary);
        }

        /* --- MODAL --- */
        .modal-content {
            border-radius: var(--radius-card) !important;
            border: 1px solid var(--border-subtle) !important;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.14) !important;
        }

        .modal-header {
            padding: 28px 28px 8px;
        }

        .modal-title {
            font-size: 1.35rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
        }

        .modal-body {
            padding: 12px 28px 16px;
        }

        .modal-footer {
            padding: 12px 28px 28px;
            gap: 10px;
        }

        footer {
            flex-shrink: 0;
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(16px);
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

    <div class="container edit-profile-wrapper">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6">

                <c:if test="${not empty message}">
                    <div class="alert ${status == 'success' ? 'alert-custom-success' : 'alert-custom-danger'} alert-dismissible fade show mb-4" role="alert">
                        <i class="bi ${status == 'success' ? 'bi-check-circle-fill' : 'bi-exclamation-triangle-fill'} me-2"></i>
                        ${message}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <div class="profile-edit-card">
                    <div class="d-flex justify-content-between align-items-start flex-wrap gap-3 mb-4 pb-3 border-bottom">
                        <div>
                            <span class="brand-eyebrow">Technomous</span>
                            <h3 class="page-title">Chỉnh sửa thông tin</h3>
                        </div>
                        <button type="button" class="btn-change-pass" data-bs-toggle="modal" data-bs-target="#changePasswordModal">
                            <i class="bi bi-shield-lock"></i> Đổi mật khẩu
                        </button>
                    </div>

                    <form action="edit-profile" method="post">
                        <div class="mb-3">
                            <label class="form-label-custom">Họ và tên</label>
                            <input type="text" name="fullname" class="form-control"
                                   value="${sessionScope.acc.fullname}" placeholder="Nhập họ tên..." required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label-custom">Email</label>
                            <input type="email" name="email" class="form-control"
                                   value="${sessionScope.acc.email}" placeholder="example@gmail.com" required>
                        </div>

                        <div class="row g-3">
                            <div class="col-md-6 mb-2">
                                <label class="form-label-custom">Số điện thoại</label>
                                <input type="text" name="phone" class="form-control"
                                       value="${sessionScope.acc.phone}" placeholder="0123...">
                            </div>
                            <div class="col-md-6 mb-2">
                                <label class="form-label-custom">Địa chỉ</label>
                                <input type="text" name="address" class="form-control"
                                       value="${sessionScope.acc.address}" placeholder="Tỉnh/Thành phố...">
                            </div>
                        </div>

                        <div class="d-flex gap-3 mt-4 pt-2">
                            <button type="submit" class="btn-brand flex-grow-1">
                                <i class="bi bi-save me-1"></i> Lưu thay đổi
                            </button>
                            <a href="account" class="btn-outline-dark-pill px-4">Hủy</a>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="changePasswordModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title w-100 text-center">ĐỔI MẬT KHẨU</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="changePasswordProfile" method="post" onsubmit="return validatePassword()">
                    <div class="modal-body">
                        <p class="text-muted text-center small mb-4">Vui lòng nhập mật khẩu cũ để xác nhận thay đổi.</p>

                        <div class="mb-3">
                            <label class="form-label-custom">Mật khẩu hiện tại</label>
                            <div class="position-relative">
                                <input type="password" name="oldPass" id="oldPass" class="form-control rounded-pill px-3"
                                       style="padding-right: 44px;" placeholder="Nhập mật khẩu cũ" required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('oldPass', this)"></i>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label-custom">Mật khẩu mới</label>
                            <div class="position-relative">
                                <input type="password" name="newPass" id="newPass" class="form-control rounded-pill px-3"
                                       style="padding-right: 44px;" placeholder="Tối thiểu 8 ký tự" required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('newPass', this)"></i>
                            </div>
                        </div>

                        <div class="mb-2">
                            <label class="form-label-custom">Xác nhận mật khẩu mới</label>
                            <div class="position-relative">
                                <input type="password" name="confirmPass" id="confirmPass" class="form-control rounded-pill px-3"
                                       style="padding-right: 44px;" placeholder="Nhập lại mật khẩu mới..." required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('confirmPass', this)"></i>
                            </div>
                        </div>
                        <div id="js-error-msg" class="text-danger small text-center mt-2 fw-medium" style="display:none;"></div>
                    </div>
                    <div class="modal-footer border-0">
                        <button type="button" class="btn-outline-dark-pill flex-grow-1" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-brand flex-grow-1">Xác nhận đổi</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // Hàm ẩn hiện mật khẩu
        function togglePassword(inputId, icon) {
            const passwordInput = document.getElementById(inputId);
            if (passwordInput.type === "password") {
                passwordInput.type = "text";
                icon.classList.remove("bi-eye-slash");
                icon.classList.add("bi-eye");
            } else {
                passwordInput.type = "password";
                icon.classList.remove("bi-eye");
                icon.classList.add("bi-eye-slash");
            }
        }

        // Hàm kiểm tra logic mật khẩu trước khi gửi form
        function validatePassword() {
            const oldPass = document.getElementById('oldPass').value;
            const newPass = document.getElementById('newPass').value;
            const confirmPass = document.getElementById('confirmPass').value;
            const errorDiv = document.getElementById('js-error-msg');

            // 1. Kiểm tra mật khẩu mới trùng mật khẩu cũ
            if (newPass === oldPass) {
                errorDiv.innerText = "Mật khẩu mới không được trùng với mật khẩu cũ!";
                errorDiv.style.display = "block";
                return false;
            }

            // 2. Kiểm tra mật khẩu mới và xác nhận khớp nhau
            if (newPass !== confirmPass) {
                errorDiv.innerText = "Xác nhận mật khẩu không khớp!";
                errorDiv.style.display = "block";
                return false;
            }

            // 3. Kiểm tra độ dài
            if (newPass.length < 8) {
                errorDiv.innerText = "Mật khẩu mới phải có ít nhất 8 ký tự!";
                errorDiv.style.display = "block";
                return false;
            }

            errorDiv.style.display = "none";
            return true;
        }
    </script>

    <jsp:include page="layout/footer.jsp" />

</body>
</html>