<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Quản lý Sản phẩm - Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
  <style>
    /* CSS dùng chung cho Sidebar Admin */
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

    <%-- SIDEBAR (Menu trái) --%>
    <div class="col-md-2 sidebar p-3">
      <h4 class="text-center text-white mb-4 fw-bold">TECHNOMOUS</h4>
      <hr class="text-secondary">
      <a href="admin"><i class="bi bi-speedometer2 me-2"></i> Tổng quan</a>
      <a href="admin-orders"><i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng</a>
      <a href="admin-products" class="active"><i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm</a>
      <a href="admin-users"><i class="bi bi-people me-2"></i> Khách hàng & Phân quyền</a>
      <a href="admin-slider"><i class="bi bi-images me-2"></i> Quản lý Slider</a>
      <hr class="text-secondary mt-5">
      <a href="home" class="text-warning"><i class="bi bi-house-door me-2"></i> Về trang mua hàng</a>
    </div>

    <%-- NỘI DUNG CHÍNH --%>
    <div class="col-md-10 main-content">
      <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-3 rounded shadow-sm">
        <h4 class="m-0 text-dark"><i class="bi bi-laptop text-primary"></i> Quản lý Sản phẩm</h4>

        <%-- Form tìm kiếm sản phẩm --%>
        <form action="admin-products" method="get" class="d-flex w-50">
          <div class="input-group">
            <input type="text" name="search" value="${txtS}" class="form-control" placeholder="Nhập tên sản phẩm cần tìm...">
            <button class="btn btn-primary" type="submit">
              <i class="bi bi-search"></i> Tìm kiếm
            </button>
          </div>
        </form>

        <%-- Nút thêm sản phẩm mới --%>
        <a href="add-product" class="btn btn-success fw-bold">
          <i class="bi bi-plus-circle"></i> Thêm Sản Phẩm Mới
        </a>
      </div>

      <div class="card shadow-sm">
        <div class="card-body">
          <table class="table table-hover align-middle">
            <thead class="table-dark">
            <tr>
              <th>ID</th>
              <th>Hình ảnh</th>
              <th>Tên sản phẩm</th>
              <th>Giá</th>
              <th>Kho</th>
              <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${listP}" var="p">
              <tr>
                <td>${p.product_id}</td>
                <td>
                  <img src="${p.image_url}" alt="${p.product_name}" style="width: 60px; height: 60px; object-fit: cover; border-radius: 5px;">
                </td>
                <td class="fw-bold text-primary">${p.product_name}</td>
                <td class="text-danger fw-bold">
                  <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true" />đ
                </td>
                <td>${p.quantity}</td>
                <td>
                  <a href="edit-product?id=${p.product_id}" class="btn btn-sm btn-outline-primary">
                    <i class="bi bi-pencil-square"></i> Sửa
                  </a>
                  <a href="delete-product?id=${p.product_id}"
                     class="btn btn-sm btn-outline-danger"
                     onclick="return confirm('Bạn có chắc chắn muốn XÓA vĩnh viễn sản phẩm này không?');">
                    <i class="bi bi-trash"></i> Xóa
                  </a>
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