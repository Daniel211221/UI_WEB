<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản trị - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* CSS tuỳ chỉnh cho Sidebar cố định bên trái */
        body {
            min-height: 100vh;
            background-color: #f8f9fa;
        }
        .sidebar {
            min-height: 100vh;
            background-color: #212529;
            color: white;
        }
        .sidebar a {
            color: #adb5bd;
            text-decoration: none;
            padding: 12px 20px;
            display: block;
            border-radius: 5px;
            margin-bottom: 5px;
            transition: all 0.3s;
        }
        .sidebar a:hover, .sidebar a.active {
            background-color: #0d6efd;
            color: white;
        }
        .main-content {
            padding: 20px;
        }
        /* Style cho các thẻ thống kê */
        .stat-card {
            border-radius: 10px;
            color: white;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body>

<div class="container-fluid">
    <div class="row">

        <%-- PHẦN 1: SIDEBAR (MENU BÊN TRÁI) --%>
        <div class="col-md-2 sidebar p-3">
            <div class="text-center mb-4">
                <a href="home">
                    <img src="images/logo.png" alt="Logo" style="max-width: 100%; height: auto; padding: 10px;">
                </a>
            </div>
            <hr class="text-secondary">

            <a href="admin" class="active"><i class="bi bi-speedometer2 me-2"></i> Tổng quan</a>
            <a href="admin-orders"><i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng</a>
            <a href="admin-products"><i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm</a>
            <a href="admin-users"><i class="bi bi-people me-2"></i> Khách hàng & Phân quyền</a>
            <a href="admin-slider"><i class="bi bi-images me-2"></i> Quản lý Slider</a>

            <hr class="text-secondary mt-5">
            <a href="home" class="text-warning"><i class="bi bi-house-door me-2"></i> Về trang mua hàng</a>
            <a href="logout" class="text-danger"><i class="bi bi-box-arrow-left me-2"></i> Đăng xuất</a>
        </div>

        <%-- PHẦN 2: NỘI DUNG CHÍNH (BÊN PHẢI) --%>
        <div class="col-md-10 main-content">

            <%-- Header nhỏ của Admin --%>
            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-3 rounded shadow-sm">
                <h4 class="m-0 text-dark">Bảng điều khiển (Dashboard)</h4>
                <div class="user-info">
                    <span class="fw-bold me-2">Xin chào, ${sessionScope.acc.username} (Admin)</span>
                    <img src="https://ui-avatars.com/api/?name=${sessionScope.acc.username}&background=random" alt="Admin" class="rounded-circle" width="40">
                </div>
            </div>

            <%-- Khung Thống kê nhanh (4 thẻ màu) --%>
            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="stat-card bg-primary">
                        <h5>Doanh thu tháng</h5>
                        <h2 class="fw-bold">0đ</h2>
                        <i class="bi bi-currency-dollar fs-1 float-end opacity-50" style="margin-top: -40px;"></i>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card bg-success">
                        <h5>Đơn hàng mới</h5>
                        <h2 class="fw-bold">0</h2>
                        <i class="bi bi-bag-check fs-1 float-end opacity-50" style="margin-top: -40px;"></i>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card bg-warning text-dark">
                        <h5>Tổng sản phẩm</h5>
                        <h2 class="fw-bold">0</h2>
                        <i class="bi bi-box fs-1 float-end opacity-50" style="margin-top: -40px;"></i>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card bg-danger">
                        <h5>Khách hàng</h5>
                        <h2 class="fw-bold">0</h2>
                        <i class="bi bi-person-lines-fill fs-1 float-end opacity-50" style="margin-top: -40px;"></i>
                    </div>
                </div>
            </div>

            <%-- Khu vực để chứa Bảng dữ liệu hoặc Biểu đồ sau này --%>
            <div class="card shadow-sm">
                <div class="card-header bg-white fw-bold">
                    <i class="bi bi-clock-history"></i> Đơn hàng gần đây nhất
                </div>
                <div class="card-body text-center text-muted py-5">
                    <i class="bi bi-inbox fs-1"></i>
                    <p class="mt-2">Chưa có dữ liệu. Chúng ta sẽ đổ dữ liệu vào đây ở bước sau!</p>
                </div>
            </div>

        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>