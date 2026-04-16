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
        .register-container {
            margin-top: 50px;
            margin-bottom: 50px;
            max-width: 450px;
            background: rgba(255, 255, 255, 0.95);
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0px 0px 20px rgba(0,0,0,0.2);
        }
        /* CSS cho icon mắt */
        .password-toggle-icon {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #6c757d;
            font-size: 1.1rem;
            z-index: 10;
            display: flex;
            align-items: center;
        }
        .form-control { border-radius: 8px; }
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

        <c:if test="${not empty message}">
            <div class="alert alert-success text-center py-2">${message}</div>
        </c:if>

        <form action="register" method="post">
            <div class="mb-3">
                <label class="form-label">Họ và tên</label>
                <input type="text" class="form-control" name="fullname" value="${fullname}" placeholder="VD: Nguyễn Văn A" required>
            </div>

            <div class="mb-3">
                <label class="form-label">Email (để nhận hóa đơn)</label>
                <input type="email" class="form-control ${not empty errorUser ? 'is-invalid' : ''}" name="email" value="${email}" placeholder="Nhập địa chỉ email..." required>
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
                <c:if test="${not empty errorPhone}">
                    <div class="invalid-feedback fw-bold">${errorPhone}</div>
                </c:if>
            </div>

            <div class="mb-3">
                <label class="form-label">Địa chỉ giao hàng</label>
                <input type="text" class="form-control" name="address" value="${address}" placeholder="Nhập địa chỉ của bạn..." required>
            </div>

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
                <div class="position-relative">
                    <input type="password" id="password"
                           class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                           name="password"
                           placeholder="Nhập mật khẩu..."
                           pattern="^(?=.*[0-9])(?=.*[!@#$%^&*])[a-zA-Z0-9!@#$%^&*]{8,}$"
                           style="padding-right: 45px;"
                           required>
                    <div class="password-toggle-icon" onclick="togglePass('password', 'toggleIcon1')">
                        <i class="bi bi-eye-slash" id="toggleIcon1"></i>
                    </div>
                </div>
            </div>

            <%-- Xác nhận lại mật khẩu --%>
            <div class="mb-3">
                <label class="form-label">Xác nhận mật khẩu</label>
                <div class="position-relative">
                    <input type="password" id="confirm_password"
                           class="form-control ${not empty errorPass ? 'is-invalid' : ''}"
                           name="confirm_password"
                           placeholder="Nhập lại mật khẩu..."
                           style="padding-right: 45px;"
                           required>
                    <div class="password-toggle-icon" onclick="togglePass('confirm_password', 'toggleIcon2')">
                        <i class="bi bi-eye-slash" id="toggleIcon2"></i>
                    </div>
                    <c:if test="${not empty errorPass}">
                        <div class="invalid-feedback fw-bold d-block">${errorPass}</div>
                    </c:if>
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
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>