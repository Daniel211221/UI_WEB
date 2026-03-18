<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng ký - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: url('https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=1500') no-repeat center center fixed;
            background-size: cover;
        }
        .register-container { margin-top: 50px; margin-bottom: 50px; max-width: 450px; background: rgba(255, 255, 255, 0.95); border-radius: 15px; padding: 30px; box-shadow: 0px 0px 20px rgba(0,0,0,0.2); }
    </style>
</head>
<body>
<div class="container d-flex justify-content-center">
    <div class="register-container w-100">
        <h3 class="text-center mb-4 fw-bold">ĐĂNG KÝ TÀI KHOẢN</h3>

        <form action="register" method="post">
            <div class="mb-3">
                <label class="form-label">Họ và tên</label>
                <input type="text" class="form-control" name="fullname" placeholder="VD: Nguyễn Văn A" required>
            </div>
            <div class="mb-3">
                <label class="form-label">Email (để nhận hóa đơn)</label>
                <input type="email" class="form-control" name="email" placeholder="Nhập địa chỉ email..." required>
            </div>
            <div class="mb-3">
                <label class="form-label">Tên đăng nhập</label>
                <input type="text" class="form-control" name="username" placeholder="Nhập username..." required>
            </div>
            <div class="mb-3">
                <label class="form-label">Mật khẩu</label>
                <input type="password" class="form-control" name="password" placeholder="Nhập mật khẩu..." required>
            </div>
            <div class="mb-3">
                <label class="form-label">Xác nhận mật khẩu</label>
                <input type="password" class="form-control" name="confirm_password" placeholder="Nhập lại mật khẩu..." required>
            </div>
            <button type="submit" class="btn btn-success w-100 py-2 fw-bold">TẠO TÀI KHOẢN</button>

            <div class="text-center mt-3">
                <span class="small">Đã có tài khoản? </span>
                <a href="login.jsp" class="text-decoration-none small fw-bold text-primary">Đăng nhập ngay</a>
            </div>
        </form>
    </div>
</div>
</body>
</html>