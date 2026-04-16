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
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        .main-content {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
        }

        .product-img {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #dee2e6;
        }

        .card { border: none; border-radius: 12px; }

        .page-header {
            background: white;
            padding: 20px 30px;
            margin: -30px -30px 30px -30px;
            border-bottom: 1px solid #dee2e6;
            box-shadow: 0 2px 4px rgba(0,0,0,0.02);
        }

        .table thead { background-color: #212529; color: white; }
    </style>
</head>
<body>

<jsp:include page="/admin_layout/sidebar.jsp">
    <jsp:param name="active" value="products" />
</jsp:include>

<div class="main-content">

    <div class="page-header d-flex justify-content-between align-items-center">
        <h4 class="m-0 fw-bold text-dark">
            <i class="bi bi-box-seam me-2 text-primary"></i>Quản lý Sản phẩm
        </h4>

        <div class="d-flex gap-3 align-items-center w-50 justify-content-end">
            <form action="admin-products" method="get" class="flex-grow-1" style="max-width: 400px;">
                <div class="input-group">
                    <input type="text" name="search" value="${txtS}" class="form-control" placeholder="Nhập tên sản phẩm cần tìm...">
                    <button class="btn btn-primary" type="submit">
                        <i class="bi bi-search"></i> Tìm kiếm
                    </button>
                </div>
            </form>

            <a href="add-product" class="btn btn-success fw-bold text-nowrap">
                <i class="bi bi-plus-lg me-1"></i> Thêm Sản Phẩm Mới
            </a>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle text-center mb-0">
                    <thead class="table-dark">
                    <tr>
                        <th style="width: 80px;">ID</th>
                        <th style="width: 100px;">Hình ảnh</th>
                        <th class="text-start">Tên sản phẩm</th>
                        <th>Giá gốc</th>
                        <th>Giảm giá</th>
                        <th>Giá thực tế</th>

                        <th>Kho</th>
                        <th style="width: 180px;">Hành động</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${listP}" var="p">
                        <tr>
                            <td class="text-muted fw-bold">#${p.product_id}</td>
                            <td>
                                <img src="${pageContext.request.contextPath}/${p.image_url}" alt="${p.product_name}" class="product-img">
                            </td>
                            <td class="text-start">
                                <div class="fw-bold text-primary">${p.product_name}</div>
                            </td>

                                <%-- GIÁ GỐC --%>
                            <td class="${p.discount_percent > 0 ? 'text-decoration-line-through text-muted small' : 'text-dark fw-bold'}">
                                <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true" />đ
                            </td>

                                <%-- PHẦN TRĂM GIẢM GIÁ --%>
                            <td>
                                <c:choose>
                                    <c:when test="${p.discount_percent > 0}">
                                        <span class="badge bg-danger rounded-pill px-2 py-1">-${p.discount_percent}%</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-muted">-</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>

                                <%-- GIÁ ĐÃ GIẢM: Giá * (1 - discount/100) --%>
                            <td class="text-danger fw-bold">
                                <fmt:formatNumber value="${p.price - (p.price * p.discount_percent / 100)}" type="number" groupingUsed="true" />đ
                            </td>

                            <td>
                                    <span class="badge ${p.quantity > 10 ? 'bg-light text-dark border' : 'bg-danger-subtle text-danger'}">
                                            ${p.quantity}
                                    </span>
                            </td>
                            <td>
                                <div class="btn-group">
                                    <a href="edit-product?id=${p.product_id}" class="btn btn-sm btn-outline-primary px-3">
                                        <i class="bi bi-pencil-square"></i> Sửa
                                    </a>
                                    <a href="delete-product?id=${p.product_id}"
                                       class="btn btn-sm btn-outline-danger px-3"
                                       onclick="return confirm('Bạn có chắc chắn muốn XÓA vĩnh viễn sản phẩm này không?');">
                                        <i class="bi bi-trash"></i> Xóa
                                    </a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="mt-4 text-center text-muted small">
        © 2026 Technomous Admin - Hệ thống quản lý bán hàng
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>