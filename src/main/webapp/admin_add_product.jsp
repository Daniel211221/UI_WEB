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
                  <%-- Tên c.category_name lúc này đã là "-- Tên Con" hoặc "---- Tên Cháu" --%>
                  <option value="${c.category_id}">${c.category_name}</option>
                </c:forEach>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Hình ảnh chính sản phẩm (*)</label>
              <input type="file" name="mainImage" class="form-control" accept="image/*" required>
              <small class="text-muted">Ảnh này sẽ hiển thị làm đại diện (thumbnail).</small>
            </div>

            <div class="mb-3">
                <label class="form-label fw-bold">Các hình ảnh phụ (Không bắt buộc)</label>
                <input type="file" id="extraImages" name="extraImages" class="form-control" accept="image/*" multiple onchange="displaySelectedFiles()">
                <small class="text-muted">Bạn có thể chọn nhiều ảnh cùng lúc (giữ phím Ctrl hoặc quét chuột).</small>

                <div id="fileList" class="mt-2 p-3 border rounded-3 bg-white shadow-sm" style="display: none;">
                    <div class="fw-bold mb-2 text-success border-bottom pb-2">
                        <i class="bi bi-file-earmark-check me-2"></i>Chi tiết danh sách tệp đính kèm:
                    </div>
                    <ul id="fileNameList" class="list-unstyled mb-0 ms-2"></ul>
                </div>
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

  function displaySelectedFiles() {
      const input = document.getElementById('extraImages');
      const fileListDiv = document.getElementById('fileList');
      const fileNameList = document.getElementById('fileNameList');

      fileNameList.innerHTML = '';

      if (input.files.length > 0) {
          fileListDiv.style.display = 'block';

          Array.from(input.files).forEach((file) => {
              const li = document.createElement('li');
              li.className = "mb-2 py-2 px-3 bg-light rounded-2 d-flex justify-content-between align-items-center border";

              li.innerHTML = `
                  <div class="text-truncate me-3">
                      <i class="bi bi-file-earmark-code text-primary me-2"></i>
                      <span class="font-monospace small">C:\\fakepath\\${file.name}</span>
                  </div>
                  <span class="badge rounded-pill bg-info text-dark">
                      ${(file.size / 1024).toFixed(1)} KB
                  </span>`;
              fileNameList.appendChild(li);
          });
      } else {
          fileListDiv.style.display = 'none';
      }
  }
</script>

</body>
</html>