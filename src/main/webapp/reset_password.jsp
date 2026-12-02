<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="referrer" content="no-referrer">
    <title>Đặt lại mật khẩu - Technomous</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0; min-height: 100vh; display: flex; align-items: center;
            justify-content: center; padding: 24px; background: #f4f6f9;
            font-family: Arial, Helvetica, sans-serif; color: #263238;
        }
        .card {
            width: 100%; max-width: 440px; padding: 32px; background: #fff;
            border-radius: 18px; box-shadow: 0 12px 36px rgba(20, 35, 60, .10);
        }
        h1 { margin: 0 0 10px; text-align: center; font-size: 24px; }
        .sub { margin: 0 0 24px; color: #667085; text-align: center; line-height: 1.5; }
        label { display: block; margin: 16px 0 7px; font-weight: 700; font-size: 14px; }
        input[type=password] {
            display: block; width: 100%; padding: 13px 14px; border: 1px solid #ccd3dc;
            border-radius: 10px; font-size: 15px;
        }
        input:focus { outline: 2px solid #9ec5fe; border-color: #0d6efd; }
        button, .login-link {
            display: block; width: 100%; margin-top: 22px; padding: 13px 16px;
            border: 0; border-radius: 10px; background: #0d6efd; color: #fff;
            text-align: center; text-decoration: none; font-size: 15px; font-weight: 700; cursor: pointer;
        }
        .alert { padding: 12px 14px; border-radius: 10px; line-height: 1.45; margin: 16px 0; }
        .alert-error { background: #fff1f0; border: 1px solid #ffccc7; color: #a8071a; }
        .alert-success { background: #f6ffed; border: 1px solid #b7eb8f; color: #237804; }
        .hint { color: #667085; font-size: 12px; line-height: 1.5; margin-top: 9px; }
        .back { display: block; margin-top: 18px; text-align: center; color: #475467; font-size: 13px; }
    </style>
</head>
<body>
<div class="card">
    <h1>ĐẶT LẠI MẬT KHẨU</h1>
    <p class="sub">Tạo mật khẩu mới cho tài khoản Technomous của bạn.</p>

    <c:if test="${not empty message}">
        <div class="alert ${status == 'success' ? 'alert-success' : 'alert-error'}">${message}</div>
    </c:if>

    <c:choose>
        <c:when test="${resetDone}">
            <a class="login-link" href="login.jsp">ĐẾN TRANG ĐĂNG NHẬP</a>
        </c:when>
        <c:otherwise>
            <form id="resetForm" action="resetPassword" method="post" onsubmit="return validateResetForm()" autocomplete="off">
                <input type="hidden" name="token" id="resetToken">

                <label for="password">Mật khẩu mới</label>
                <input type="password" id="password" name="password" minlength="8" maxlength="128"
                       autocomplete="new-password" required>

                <label for="confirmPassword">Xác nhận mật khẩu mới</label>
                <input type="password" id="confirmPassword" name="confirmPassword" minlength="8" maxlength="128"
                       autocomplete="new-password" required>

                <p class="hint">Mật khẩu dài 8–128 ký tự; chỉ dùng chữ cái ASCII, chữ số và ký tự đặc biệt (!@#$%^&*), có ít nhất một số và một ký tự đặc biệt.</p>
                <div id="clientError" class="alert alert-error" hidden></div>
                <button type="submit">LƯU MẬT KHẨU MỚI</button>
            </form>
        </c:otherwise>
    </c:choose>
    <a class="back" href="login.jsp">Quay lại đăng nhập</a>
</div>

<script>
    (function () {
        const tokenInput = document.getElementById('resetToken');
        if (!tokenInput) return;
        const token = window.location.hash.length > 1 ? window.location.hash.substring(1) : '';
        tokenInput.value = token;
        // The fragment is not sent to the server; remove it from the address bar after capture.
        if (token) window.history.replaceState(null, '', window.location.pathname);
    })();

    function validateResetForm() {
        const token = document.getElementById('resetToken').value;
        const password = document.getElementById('password').value;
        const confirmation = document.getElementById('confirmPassword').value;
        const error = document.getElementById('clientError');
        let message = '';
        if (!/^[A-Za-z0-9_-]{43}$/.test(token)) {
            message = 'Liên kết đặt lại mật khẩu không hợp lệ hoặc thiếu mã xác thực.';
        } else if (password.length < 8 || password.length > 128 ||
                   !/[0-9]/.test(password) || !/[!@#$%^&*]/.test(password) ||
                   !/^[A-Za-z0-9!@#$%^&*]+$/.test(password)) {
            message = 'Mật khẩu chưa đáp ứng yêu cầu: dài 8–128 ký tự, có số và ký tự đặc biệt hợp lệ.';
        } else if (password !== confirmation) {
            message = 'Xác nhận mật khẩu không khớp.';
        }
        if (message) {
            error.textContent = message;
            error.hidden = false;
            return false;
        }
        error.hidden = true;
        return true;
    }
</script>
</body>
</html>
