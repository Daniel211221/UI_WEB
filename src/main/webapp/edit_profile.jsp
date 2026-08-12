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

    <style>
        body { background-color: #f4f7f6; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        .card { border-radius: 20px; border: none; }
        .form-control { border-radius: 10px; padding: 12px 15px; }
        .rounded-pill-custom { border-radius: 50px !important; }
        .btn-primary { background-color: #0d6efd; border: none; }
        .btn-primary:hover { background-color: #0b5ed7; }
        .alert { border-radius: 12px; }

        /* CSS cho icon ẩn hiện mật khẩu */
        .password-toggle {
            position: absolute;
            top: 50%;
            right: 15px;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            z-index: 10;
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <div class="container mt-5 mb-5">
        <div class="row justify-content-center">
            <div class="col-md-7 col-lg-6">

                <c:if test="${not empty message}">
                    <div class="alert ${status == 'success' ? 'alert-success' : 'alert-danger'} alert-dismissible fade show shadow-sm mb-4" role="alert">
                        <i class="bi ${status == 'success' ? 'bi-check-circle-fill' : 'bi-exclamation-triangle-fill'} me-2"></i>
                        ${message}
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <div class="card p-4 shadow-sm">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h3 class="fw-bold mb-0">Chỉnh sửa thông tin</h3>
                        <button type="button" class="btn btn-outline-danger btn-sm rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#changePasswordModal">
                            <i class="bi bi-shield-lock"></i> Đổi mật khẩu
                        </button>
                    </div>

                    <form action="edit-profile" method="post">
                        <div class="mb-3">
                            <label class="form-label fw-bold text-secondary">Họ và tên</label>
                            <input type="text" name="fullname" class="form-control"
                                   value="${sessionScope.acc.fullname}" placeholder="Nhập họ tên..." required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-bold text-secondary">Email</label>
                            <input type="email" name="email" class="form-control"
                                   value="${sessionScope.acc.email}" placeholder="example@gmail.com" required>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label fw-bold text-secondary">Số điện thoại</label>
                                <input type="text" name="phone" class="form-control"
                                       value="${sessionScope.acc.phone}" placeholder="0123...">
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label fw-bold text-secondary">Địa chỉ</label>
                                <input type="text" name="address" class="form-control"
                                       value="${sessionScope.acc.address}" placeholder="Tỉnh/Thành phố...">
                            </div>
                        </div>

                        <div class="d-flex gap-2 mt-4">
                            <button type="submit" class="btn btn-primary flex-grow-1 py-2 fw-bold rounded-pill-custom">
                                <i class="bi bi-save me-1"></i> Lưu thay đổi
                            </button>
                            <a href="account" class="btn btn-light py-2 px-4 rounded-pill-custom border">Hủy</a>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="changePasswordModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content shadow" style="border-radius: 20px;">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold w-100 text-center mt-2">ĐỔI MẬT KHẨU</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="changePasswordProfile" method="post" onsubmit="return validatePassword()">
                    <div class="modal-body px-4">
                        <p class="text-muted text-center small mb-4">Vui lòng nhập mật khẩu cũ để xác nhận thay đổi.</p>

                        <div class="mb-3">
                            <label class="form-label small fw-bold text-secondary">Mật khẩu hiện tại</label>
                            <div class="position-relative">
                                <input type="password" name="oldPass" id="oldPass" class="form-control rounded-pill px-3"
                                    placeholder="Nhập mật khẩu cũ" required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('oldPass', this)"></i>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label small fw-bold text-secondary">Mật khẩu mới</label>
                            <div class="position-relative">
                                <input type="password" name="newPass" id="newPass" class="form-control rounded-pill px-3"
                                       placeholder="Tối thiểu 8 ký tự" required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('newPass', this)"></i>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label small fw-bold text-secondary">Xác nhận mật khẩu mới</label>
                            <div class="position-relative">
                                <input type="password" name="confirmPass" id="confirmPass" class="form-control rounded-pill px-3"
                                    placeholder="Nhập lại mật khẩu mới..." required>
                                <i class="bi bi-eye-slash password-toggle" onclick="togglePassword('confirmPass', this)"></i>
                            </div>
                        </div>
                        <div id="js-error-msg" class="text-danger small text-center mt-2" style="display:none;"></div>
                    </div>
                    <div class="modal-footer border-0 px-4 pb-4">
                        <button type="button" class="btn btn-light rounded-pill flex-grow-1 border" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn btn-primary rounded-pill flex-grow-1 fw-bold">Xác nhận đổi</button>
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

        // CẬP NHẬT: Hàm kiểm tra logic mật khẩu trước khi gửi form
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

            // 3. Kiểm tra độ dài (Tùy chọn thêm)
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