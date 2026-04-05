<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thêm Sản Phẩm Mới - Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<div class="container mt-5 mb-5">
  <div class="row justify-content-center">
    <div class="col-md-8">
      <div class="card shadow-sm border-0">
        <div class="card-header bg-success text-white">
          <h4 class="m-0"><i class="bi bi-plus-circle me-2"></i>Thêm Sản Phẩm Mới</h4>
        </div>
        <div class="card-body p-4">

          <form action="add-product" method="POST" enctype="multipart/form-data">

            <div class="mb-3">
              <label class="form-label fw-bold">Tên sản phẩm (*)</label>
              <input type="text" name="name" class="form-control" required placeholder="Nhập tên sản phẩm...">
            </div>

            <div class="row">
              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold">Giá gốc (VNĐ) (*)</label>
                <input type="number" id="price" name="price" class="form-control"
                       required placeholder="Ví dụ: 15000000" oninput="calculateDiscount()">
              </div>

              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold text-danger">Giảm giá (%)</label>
                <input type="number" id="discount" name="discount" class="form-control"
                       value="0" min="0" max="100" required oninput="calculateDiscount()">
              </div>

              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold">Số lượng kho (*)</label>
                <input type="number" name="quantity" class="form-control" required placeholder="Ví dụ: 50">
              </div>
            </div>

            <%-- HIỂN THỊ GIÁ SAU GIẢM --%>
            <div class="mb-3">
              <div class="alert alert-info py-2 shadow-sm">
                <i class="bi bi-calculator me-2"></i>
                Giá bán thực tế sẽ là: <span id="finalPrice" class="fw-bold text-danger">0</span> VNĐ
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Danh mục (*)</label>
              <select name="category" class="form-select" required>
                <option value="" disabled selected>-- Chọn danh mục --</option>
                <c:forEach items="${listC}" var="c">
                  <option value="${c.category_id}">${c.category_name}</option>
                </c:forEach>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Hình ảnh sản phẩm (*)</label>
              <%-- Đổi từ text sang file để khớp với Servlet --%>
              <input type="file" name="image" class="form-control" accept="image/*" required>
              <small class="text-muted">Chọn file ảnh từ máy tính (.jpg, .png, .webp)</small>
            </div>

            <div class="mb-4">
              <label class="form-label fw-bold">Mô tả sản phẩm</label>
              <textarea name="description" class="form-control" rows="4" placeholder="Nhập mô tả chi tiết..."></textarea>
            </div>

            <div class="d-flex justify-content-between pt-3 border-top">
              <a href="admin-products" class="btn btn-secondary px-4"><i class="bi bi-arrow-left"></i> Quay lại</a>
              <button type="submit" class="btn btn-success px-4 fw-bold shadow"><i class="bi bi-save me-1"></i> Lưu Sản Phẩm</button>
            </div>

          </form>

        </div>
      </div>
    </div>
  </div>
</div>

<script>
  function calculateDiscount() {
    const price = document.getElementById('price').value || 0;
    const discount = document.getElementById('discount').value || 0;
    const finalPrice = price * (1 - (discount / 100));

    // Format hiển thị tiền tệ VN
    document.getElementById('finalPrice').innerText = new Intl.NumberFormat('vi-VN').format(Math.round(finalPrice));
  }
</script>

</body>
</html>