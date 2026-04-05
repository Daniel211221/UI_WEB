<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>Quên mật khẩu</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }
        .forgot-card { width: 400px; border-radius: 15px; border: none; }
        .btn-primary { background-color: #0d6efd; border: none; padding: 10px; }
    </style>
</head>
<body class="d-flex justify-content-center align-items-center vh-100">
    <div class="card forgot-card shadow-sm p-4">
        <h2 class="text-center fw-bold mb-4">QUÊN MẬT KHẨU</h2>

        <c:if test="${not empty message}">
            <div class="alert ${status == 'success' ? 'alert-success' : 'alert-danger'} text-center">
                ${message}
            </div>
        </c:if>

        <form action="forgotPassword" method="post">
            <div class="mb-3">
                <label class="form-label text-secondary">Email</label>
                <input type="email" name="email" class="form-control form-control-lg"
                       placeholder="Nhập email của bạn..." required>
            </div>
            <button type="submit" class="btn btn-primary w-100 fw-bold">GỬI MẬT KHẨU MỚI</button>
            <div class="text-center mt-3">
                <a href="login.jsp" class="text-decoration-none small">Quay lại Đăng nhập</a>
            </div>
        </form>
    </div>
</body>
</html>