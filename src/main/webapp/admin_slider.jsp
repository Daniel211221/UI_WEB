<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Slider - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; }
        .sidebar { min-height: 100vh; background-color: #212529; color: white; }
        .sidebar a { color: #adb5bd; text-decoration: none; padding: 12px 20px; display: block; border-radius: 5px; margin-bottom: 5px; }
        .sidebar a:hover, .sidebar a.active { background-color: #0d6efd; color: white; }
        .main-content { padding: 20px; }
        .slider-img { width: 250px; height: 100px; object-fit: cover; border-radius: 8px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
    </style>
</head>
<body>

<div class="container-fluid">
    <div class="row">

        <%-- SIDEBAR --%>
        <div class="col-md-2 sidebar p-3">
            <h4 class="text-center text-white mb-4 fw-bold">TECHNOMOUS</h4>
            <hr class="text-secondary">
            <a href="admin"><i class="bi bi-speedometer2 me-2"></i> Tổng quan</a>
            <a href="admin-orders"><i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng</a>
            <a href="admin-products"><i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm</a>
            <a href="admin-users"><i class="bi bi-people me-2"></i> Khách hàng & Phân quyền</a>
            <a href="admin-slider" class="active"><i class="bi bi-images me-2"></i> Quản lý Slider</a>
            <hr class="text-secondary mt-5">
            <a href="home" class="text-warning"><i class="bi bi-house-door me-2"></i> Về trang mua hàng</a>
        </div>

        <%-- NỘI DUNG CHÍNH --%>
        <div class="col-md-10 main-content">
            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-3 rounded shadow-sm">
                <h4 class="m-0 text-dark"><i class="bi bi-images text-primary"></i> Quản lý Slider (Banner)</h4>
                <%-- Nút thêm Slider mới (Sẽ code sau nếu cần) --%>
                <a href="#" class="btn btn-success fw-bold">
                    <i class="bi bi-plus-circle"></i> Thêm Slider Mới
                </a>
            </div>

            <div class="card shadow-sm border-0">
                <div class="card-body">
                    <table class="table table-hover align-middle text-center">
                        <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Hình Ảnh Banner</th>
                            <th>Tiêu đề</th>
                            <th>Trạng thái</th>
                            <th>Hành động</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${listS}" var="s">
                            <tr>
                                <td class="fw-bold">${s.slider_id}</td>
                                <td>
                                    <img src="${s.image_url}" alt="${s.title}" class="slider-img">
                                </td>
                                <td class="fw-bold text-secondary">${s.title}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.status_slider == 1}">
                                            <span class="badge bg-success px-3 py-2"><i class="bi bi-eye"></i> Đang hiện</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary px-3 py-2"><i class="bi bi-eye-slash"></i> Đang ẩn</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <a href="#" class="btn btn-sm btn-outline-primary">
                                        <i class="bi bi-pencil-square"></i> Sửa
                                    </a>
                                    <a href="#" class="btn btn-sm btn-outline-danger">
                                        <i class="bi bi-trash"></i> Xóa
                                    </a>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>

                    <c:if test="${empty listS}">
                        <div class="alert alert-warning text-center mt-3">Chưa có Slider nào trong hệ thống!</div>
                    </c:if>
                </div>
            </div>
        </div>

    </div>
</div>
</body>
</html>