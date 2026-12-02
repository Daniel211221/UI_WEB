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
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --brand-color: #111111;
            --bg-body: #f5f5f7;
            --border-color: #e5e5e5;
            --text-muted: #6e6e73;
        }

        body {
            background-color: var(--bg-body);
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            color: var(--brand-color);
        }

        /* --- CARDS & ALERTS --- */
        .edit-card {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-color);
            padding: 40px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.02);
        }

        .alert-custom {
            border-radius: 12px;
            font-size: 15px;
            font-weight: 500;
            border: none;
        }
        .alert-success-custom { background-color: #f0fdf4; border: 1px solid #bbf7d0; color: #166534; }
        .alert-danger-custom { background-color: #fff4f4; border: 1px solid #ffcdcd; color: #d10000; }

        /* --- FORMS (FLOATING LABELS) --- */
        .form-floating { margin-bottom: 16px; }
        .form-control {
            border-radius: 8px;
            border: 1px solid var(--border-color);
            height: 58px;
            box-shadow: none !important;
            font-size: 15px;
            transition: all 0.2s;
        }
        .form-control:focus { border-color: var(--brand-color); }
        .form-floating label { color: var(--text-muted); padding-left: 16px; }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--brand-color);
            color: #fff;
            border: none;
            border-radius: 30px;
            padding: 14px 24px;
            font-weight: 600;
            transition: all 0.2s;
        }
        .btn-brand:hover { background-color: #333; color: #fff; transform: translateY(-1px); }
        .btn-brand:active { transform: scale(0.98); }

        .btn-outline-custom {
            border: 1px solid var(--border-color);
            background-color: #fff;
            border-radius: 30px;
            color: var(--brand-color);
            padding: 14px 24px;
            font-weight: 500;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .btn-outline-custom:hover { background-color: #fafafa; border-color: #ccc; color: var(--brand-color); }

        .btn-change-pass {
            border: 1px solid var(--border-color);
            border-radius: 20px;
            background: transparent;
            color: var(--brand-color);
            font-weight: 500;
            font-size: 13px;
            padding: 6px 16px;
            transition: all 0.2s;
        }
        .btn-change-pass:hover { background-color: #fafafa; border-color: #ccc; }

        /* --- MODAL & PASSWORD TOGGLE --- */
        .modal-content { border-radius: 16px; border: none; }
        .modal-header { border-bottom: 1px solid var(--border-color); padding: 20px 24px; }
        .modal-body { padding: 24px; }
        .modal-footer { border-top: 1px solid var(--border-color); padding: 16px 24px; }

        .password-toggle {
            position: absolute;
            top: 50%;
            right: 16px;
            transform: translateY(-50%);
            cursor: pointer;
            color: var(--text-muted);
            z-index: 10;
            font-size: 1.2rem;
            transition: color 0.2s;
        }
        .password-toggle:hover { color: var(--brand-color); }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <div class="container mt-5 mb-5">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-7">

                <c:if test="${not empty message}">
                    <div class="alert alert-custom ${status == 'success' ? 'alert-success-custom' : 'alert-danger-custom'} alert-dismissible fade show shadow-sm mb-4" role="alert">
                        <i class="bi ${status == 'success' ? 'bi-check-circle-fill' : 'bi-exclamation-triangle-fill'} me-2"></i>
                        ${message}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <div class="edit-card">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h3 class="fw-bold mb-0" style="font-size: 24px; letter-spacing: -0.5px;">Hồ sơ của bạn</h3>
                        <button type="button" class="btn-change-pass" data-bs-toggle="modal" data-bs-target="#changePasswordModal">
                            <i class="bi bi-shield-lock me-1"></i> Đổi mật khẩu
                        </button>
                    </div>

                    <form action="edit-profile" method="post">

                        <div class="form-floating">
                            <input type="text" name="fullname" id="fullname" class="form-control"
                                   value="${sessionScope.acc.fullname}" placeholder="Họ và tên" required>
                            <label for="fullname">Họ và tên</label>
                        </div>

                        <div class="form-floating">
                            <input type="email" name="email" id="email" class="form-control"
                                   value="${sessionScope.acc.email}" placeholder="Email" required>
                            <label for="email">Địa chỉ Email</label>
                        </div>

                        <div class="row g-3 mb-2">
                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="text" name="phone" id="phone" class="form-control"
                                           value="${sessionScope.acc.phone}" placeholder="Số điện thoại">
                                    <label for="phone">Số điện thoại</label>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="form-floating">
                                    <input type="text" name="address" id="address" class="form-control"
                                           value="${sessionScope.acc.address}" placeholder="Địa chỉ">
                                    <label for="address">Địa chỉ giao hàng</label>
                                </div>
                            </div>
                        </div>

                        <div class="d-flex gap-3 mt-4">
                            <a href="account" class="btn-outline-custom flex-grow-1">Hủy bỏ</a>
                            <button type="submit" class="btn-brand flex-grow-1">
                                <i class="bi bi-save me-1"></i> Lưu thay đổi
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL ĐỔI MẬT KHẨU -->
    <div class="modal fade" id="changePasswordModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content shadow-lg">
                <div class="modal-header bg-white">
                    <h5 class="modal-title fw-bold text-center w-100" style="font-size: 18px; letter-spacing: -0.5px;">Đổi mật khẩu</h5>
                    <button type="button" class="btn-close position-absolute end-0 me-3" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="changePasswordProfile" method="post" onsubmit="return validatePassword()">
                    <div class="modal-body">
                        <p class="text-muted text-center mb-4" style="font-size: 14px;">Vui lòng nhập mật khẩu cũ để xác nhận thay đổi bảo mật.</p>

                        <div class="form-floating position-relative">
                            <input type="password" name="oldPass" id="oldPass" class="form-control" placeholder="Mật khẩu hiện tại" style="padding-right: 48px;" required>
                            <label for="oldPass">Mật khẩu hiện tại</label>
                            <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('oldPass', this)"></i>
                        </div>

                        <div class="form-floating position-relative">
                            <input type="password" name="newPass" id="newPass" class="form-control" placeholder="Mật khẩu mới" style="padding-right: 48px;" required>
                            <label for="newPass">Mật khẩu mới (Tối thiểu 8 ký tự)</label>
                            <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('newPass', this)"></i>
                        </div>

                        <div class="form-floating position-relative mb-1">
                            <input type="password" name="confirmPass" id="confirmPass" class="form-control" placeholder="Xác nhận mật khẩu" style="padding-right: 48px;" required>
                            <label for="confirmPass">Xác nhận mật khẩu mới</label>
                            <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('confirmPass', this)"></i>
                        </div>

                        <div id="js-error-msg" class="text-danger mt-2" style="display:none; font-size: 13px; font-weight: 500; text-align: center;"></div>
                    </div>
                    <div class="modal-footer bg-light d-flex gap-2 border-0" style="border-bottom-left-radius: 16px; border-bottom-right-radius: 16px;">
                        <button type="button" class="btn-outline-custom flex-grow-1 py-2 m-0" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn-brand flex-grow-1 py-2 m-0">Xác nhận đổi</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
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

        function validatePassword() {
            const oldPass = document.getElementById('oldPass').value;
            const newPass = document.getElementById('newPass').value;
            const confirmPass = document.getElementById('confirmPass').value;
            const errorDiv = document.getElementById('js-error-msg');

            if (newPass === oldPass) {
                errorDiv.innerText = "Mật khẩu mới không được trùng với mật khẩu cũ!";
                errorDiv.style.display = "block";
                return false;
            }

            if (newPass !== confirmPass) {
                errorDiv.innerText = "Xác nhận mật khẩu không khớp!";
                errorDiv.style.display = "block";
                return false;
            }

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