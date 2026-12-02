<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quên mật khẩu - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        body {
            background-color: #f8f9fa;
            min-height: 100vh;
        }
        .forgot-card {
            width: 100%;
            max-width: 420px;
            border-radius: 15px;
            border: none;
        }
        .btn-primary {
            background-color: #0d6efd;
            border: none;
            padding: 12px;
        }
    </style>
</head>
<body class="d-flex flex-column justify-content-between">

<!-- Cấu trúc dàn trang chính (Header nếu có) -->
<div class="container d-flex justify-content-center align-items-center flex-grow-1 my-5">
    <div class="card forgot-card shadow p-4">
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
            <button type="submit" class="btn btn-primary w-100 fw-bold">GỬI LIÊN KẾT ĐẶT LẠI</button>
            <div class="text-center mt-3">
                <a href="login.jsp" class="text-decoration-none small">Quay lại Đăng nhập</a>
            </div>
        </form>
    </div>
</div>

<jsp:include page="layout/footer.jsp" />

</body>
</html>