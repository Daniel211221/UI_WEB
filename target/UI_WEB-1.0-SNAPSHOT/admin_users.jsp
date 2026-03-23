<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Khách hàng - Admin</title>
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
        body { min-height: 100vh; background-color: #f8f9fa; }
        .sidebar { min-height: 100vh; background-color: #212529; color: white; }
        .sidebar a { color: #adb5bd; text-decoration: none; padding: 12px 20px; display: block; border-radius: 5px; margin-bottom: 5px; }
        .sidebar a:hover, .sidebar a.active { background-color: #0d6efd; color: white; }
        .main-content { padding: 20px; }
    </style>
</head>
<body>

<div class="container-fluid">
    <div class="row">

        <%-- SIDEBAR --%>
        <div class="col-md-2 sidebar p-3">
            <h4 class="text-center text-white mb-4 fw-bold">
                <i class="bi bi-cpu-fill text-primary"></i> TECHNOMOUS
            </h4>
            <hr class="text-secondary">
            <a href="admin"><i class="bi bi-speedometer2 me-2"></i> Tổng quan</a>
            <a href="admin-orders"><i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng</a>
            <a href="admin-products"><i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm</a>
            <a href="admin-users" class="active"><i class="bi bi-people me-2"></i> Khách hàng</a>
            <a href="admin-slider"><i class="bi bi-images me-2"></i> Quản lý Slider</a>
            <hr class="text-secondary mt-5">
            <a href="home" class="text-warning"><i class="bi bi-house-door me-2"></i> Về trang mua hàng</a>
        </div>

        <%-- NỘI DUNG CHÍNH --%>
        <div class="col-md-10 main-content">
            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-3 rounded shadow-sm">
                <h4 class="m-0 text-dark"><i class="bi bi-people-fill text-primary"></i> Danh sách Khách hàng</h4>
            </div>

            <div class="card shadow-sm">
                <div class="card-body">
                    <table class="table table-hover align-middle">
                        <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Tài khoản</th>
                            <th>Họ Tên</th>
                            <th>Email</th>
                            <th>SĐT</th>
                            <th>Trạng thái</th>
                            <th>Hành động</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${listU}" var="u">
                            <tr>
                                <td>${u.user_id}</td>
                                <td class="fw-bold">${u.username}</td>
                                <td>${u.fullname}</td>
                                <td>${u.email}</td>
                                <td>${u.phone}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.status_usr == 1}">
                                            <span class="badge bg-success">Hoạt động</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger">Đã khóa</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                        <%-- Nút bấm chuyển hướng đến Servlet xử lý khóa/mở khóa --%>
                                    <c:if test="${u.status_usr == 1}">
                                        <a href="block-user?id=${u.user_id}&action=block" class="btn btn-sm btn-outline-danger" onclick="return confirm('Bạn có chắc muốn KHÓA tài khoản này?');">
                                            <i class="bi bi-lock-fill"></i> Khóa
                                        </a>
                                    </c:if>
                                    <c:if test="${u.status_usr == 0}">
                                        <a href="block-user?id=${u.user_id}&action=unblock" class="btn btn-sm btn-outline-success">
                                            <i class="bi bi-unlock-fill"></i> Mở khóa
                                        </a>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div>
</div>
</body>
</html>