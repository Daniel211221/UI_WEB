<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng nhập - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: url('https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=1500') no-repeat center center fixed;
            background-size: cover;
        }
        .login-container { margin-top: 100px; max-width: 400px; background: rgba(255, 255, 255, 0.9); border-radius: 15px; padding: 30px; box-shadow: 0px 0px 20px rgba(0,0,0,0.2); }
    </style>
</head>
<body>
<div class="container d-flex justify-content-center">
    <div class="login-container">
        <h3 class="text-center mb-4 fw-bold">ĐĂNG NHẬP</h3>
        <form action="login" method="post">
            <div class="mb-3">
                <label class="form-label">Tên đăng nhập</label>
                <input type="text" class="form-control" name="username" placeholder="Nhập username...">
            </div>
            <div class="mb-3">
                <label class="form-label">Mật khẩu</label>
                <input type="password" class="form-control" name="password" placeholder="Nhập mật khẩu...">
            </div>
            <button type="submit" class="btn btn-primary w-100 py-2">Đăng nhập</button>
            <div class="text-center mt-3">
                <a href="#" class="text-decoration-none small">Quên mật khẩu?</a> |
                <a href="register.jsp" class="text-decoration-none small">Tạo tài khoản mới</a>
            </div>
        </form>
    </div>
</div>
</body>
</html>
