<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Sửa Sản Phẩm - Admin</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<div class="container mt-5 mb-5">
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
              <input type="text" name="name" class="form-control" value="${p.product_name}" required>
            </div>

            <div class="row">
              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold">Giá gốc (VNĐ) (*)</label>
                <input type="number" id="price" name="price" class="form-control"
                       value="${p.price.longValue()}" required oninput="calculateDiscount()">
              </div>

              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold text-danger">Giảm giá (%)</label>
                <input type="number" id="discount" name="discount" class="form-control"
                       value="${p.discount_percent}" min="0" max="100" required oninput="calculateDiscount()">
              </div>

              <div class="col-md-4 mb-3">
                <label class="form-label fw-bold">Số lượng kho (*)</label>
                <input type="number" name="quantity" class="form-control" value="${p.quantity}" required>
              </div>
            </div>

            <%-- HIỂN THỊ GIÁ SAU GIẢM (CHỈ XEM) --%>
            <div class="mb-3">
              <div class="alert alert-info py-2 shadow-sm">
                <i class="bi bi-calculator me-2"></i>
                Giá bán thực tế: <span id="finalPrice" class="fw-bold text-danger">0</span> VNĐ
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Danh mục (*)</label>
              <select name="category" class="form-select" required>
                <c:forEach items="${listC}" var="c">
                  <option value="${c.category_id}" ${c.category_id == p.category_id ? 'selected' : ''}>
                      ${c.category_name}
                  </option>
                </c:forEach>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Hình ảnh sản phẩm</label>
              <div class="mb-2 border p-2 d-inline-block rounded bg-white">
                <span class="d-block mb-1 small text-muted">Ảnh hiện tại:</span>
                <img src="${p.image_url}" alt="Ảnh cũ" style="height: 80px; border-radius: 5px;">
              </div>
              <input type="file" name="image" class="form-control" accept="image/*">
              <small class="text-muted">Bỏ trống nếu không muốn thay đổi ảnh</small>
            </div>

            <div class="mb-4">
              <label class="form-label fw-bold">Mô tả sản phẩm</label>
              <textarea name="description" class="form-control" rows="4">${p.description}</textarea>
            </div>

            <div class="d-flex justify-content-between pt-3 border-top">
              <a href="admin-products" class="btn btn-secondary px-4"><i class="bi bi-arrow-left"></i> Hủy bỏ</a>
              <button type="submit" class="btn btn-primary px-4 fw-bold shadow"><i class="bi bi-check-circle me-1"></i> Cập Nhật</button>
            </div>

          </form>

        </div>
      </div>
    </div>
  </div>
</div>

<script>
  // Hàm tính toán giá sau giảm tự động khi Admin nhập số
  function calculateDiscount() {
    const price = document.getElementById('price').value || 0;
    const discount = document.getElementById('discount').value || 0;
    const finalPrice = price * (1 - (discount / 100));

    // Định dạng số có dấu phẩy
    document.getElementById('finalPrice').innerText = new Intl.NumberFormat('vi-VN').format(Math.round(finalPrice));
  }

  // Gọi hàm luôn khi trang vừa load để hiện giá mặc định
  window.onload = calculateDiscount;
</script>

</body>
</html>