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
        body { background-color: #f8f9fa; margin: 0; }

        /* Đảm bảo nội dung chính luôn cách lề trái một khoảng bằng Sidebar */
        .main-content {
            margin-left: 250px; /* Phải khớp với width trong sidebar.jsp */
            padding: 30px;
            min-height: 100vh;
        }

        .stat-card {
            border-radius: 10px;
            color: white;
            padding: 25px;
            position: relative;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
            border: none;
        }

        .stat-card i {
            position: absolute;
            right: 15px;
            bottom: 10px;
            font-size: 3rem;
            opacity: 0.2;
        }

        .user-header {
            background: white;
            padding: 15px 30px;
            margin: -30px -30px 30px -30px; /* Tràn viền header */
            border-bottom: 1px solid #dee2e6;
        }
    </style>
</head>
<body>

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-content">

        <div class="user-header d-flex justify-content-between align-items-center shadow-sm">
            <h4 class="m-0 fw-bold text-secondary">Bảng điều khiển (Dashboard)</h4>
            <div class="d-flex align-items-center">
                <span class="me-3 fw-semibold">Xin chào, admin (Admin)</span>
                <div class="bg-primary text-white rounded-circle d-flex align-items-center justify-content-center shadow-sm" style="width: 40px; height: 40px;">AD</div>
            </div>
        </div>

        <div class="row g-4 mb-4">
            <div class="col-md-3">
                <div class="stat-card bg-primary">
                    <p class="mb-1 opacity-75">Doanh thu tháng</p>
                    <h3 class="fw-bold m-0">0đ</h3>
                    <i class="bi bi-currency-dollar"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-success">
                    <p class="mb-1 opacity-75">Đơn hàng mới</p>
                    <h3 class="fw-bold m-0">0</h3>
                    <i class="bi bi-bag-check"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-warning text-dark">
                    <p class="mb-1 opacity-75">Tổng sản phẩm</p>
                    <h3 class="fw-bold m-0">0</h3>
                    <i class="bi bi-box"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-danger">
                    <p class="mb-1 opacity-75">Khách hàng</p>
                    <h3 class="fw-bold m-0">0</h3>
                    <i class="bi bi-people"></i>
                </div>
            </div>
        </div>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <h5 class="m-0 fw-bold"><i class="bi bi-clock-history me-2 text-primary"></i>Đơn hàng gần đây nhất</h5>
            </div>
            <div class="card-body text-center py-5">
                <img src="https://cdn-icons-png.flaticon.com/512/4076/4076432.png" width="80" class="opacity-25 mb-3">
                <p class="text-muted">Hệ thống hiện tại chưa ghi nhận dữ liệu mới.</p>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>