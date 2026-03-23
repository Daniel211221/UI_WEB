<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Sửa Sản Phẩm - Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<div class="container mt-5">
  <div class="row justify-content-center">
    <div class="col-md-8">
      <div class="card shadow-sm border-0">
        <div class="card-header bg-primary text-white">
          <h4 class="m-0"><i class="bi bi-pencil-square me-2"></i>Sửa Thông Tin Sản Phẩm</h4>
        </div>
        <div class="card-body p-4">

          <form action="edit-product" method="POST" enctype="multipart/form-data">

            <input type="hidden" name="id" value="${p.product_id}">
            <input type="hidden" name="oldImage" value="${p.image_url}">

            <div class="mb-3">
              <label class="form-label fw-bold">Tên sản phẩm (*)</label>
              <%-- Dùng value="${p.tên_biến}" để điền sẵn dữ liệu --%>
              <input type="text" name="name" class="form-control" value="${p.product_name}" required>
            </div>

            <div class="row">
              <div class="col-md-6 mb-3">
                <label class="form-label fw-bold">Giá bán (VNĐ) (*)</label>
                <input type="number" name="price" class="form-control"
                       value="${p.price.longValue()}" required>
              </div>
              <div class="col-md-6 mb-3">
                <label class="form-label fw-bold">Số lượng kho (*)</label>
                <input type="number" name="quantity" class="form-control" value="${p.quantity}" required>
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Danh mục (*)</label>
              <select name="category" class="form-select" required>
                <c:forEach items="${listC}" var="c">
                  <%-- Thêm logic kiểm tra: Nếu ID danh mục khớp với ID danh mục của SP thì thêm chữ 'selected' --%>
                  <option value="${c.category_id}" ${c.category_id == p.category_id ? 'selected' : ''}>
                      ${c.category_name}
                  </option>
                </c:forEach>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Hình ảnh sản phẩm</label>
              <div class="mb-2">
                <span>Ảnh hiện tại: </span>
                <img src="${p.image_url}" alt="Ảnh cũ" style="height: 60px; border-radius: 5px;">
              </div>
              <input type="file" name="image" class="form-control" accept="image/*">
              <small class="text-muted">Bỏ trống nếu không muốn thay đổi ảnh</small>
            </div>

            <div class="mb-4">
              <label class="form-label fw-bold">Mô tả sản phẩm</label>
              <%-- Textarea không dùng value, mà đặt nội dung ở giữa cặp thẻ --%>
              <textarea name="description" class="form-control" rows="4">${p.description}</textarea>
            </div>

            <div class="d-flex justify-content-between">
              <a href="admin-products" class="btn btn-secondary"><i class="bi bi-arrow-left"></i> Hủy bỏ</a>
              <button type="submit" class="btn btn-primary fw-bold"><i class="bi bi-check-circle me-1"></i> Cập Nhật</button>
            </div>

          </form>

        </div>
      </div>
    </div>
  </div>
</div>

</body>
</html>