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
  <style>
    /* CSS cho nút X xóa ảnh */
    .btn-delete-img {
      position: absolute;
      top: -8px;
      right: -8px;
      width: 24px;
      height: 24px;
      padding: 0;
      display: flex;
      align-items: center;
      justify-content: center;
      border-radius: 50%;
      z-index: 10;
    }
  </style>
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

            <div class="mb-3">
              <div class="alert alert-info py-2 shadow-sm">
                <i class="bi bi-calculator me-2"></i>
                Giá bán thực tế: <span id="finalPrice" class="fw-bold text-danger">0</span> VNĐ
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Danh mục (*)</label>
              <select name="category" class="form-select" required>
                <option value="" disabled>-- Chọn danh mục --</option>
                <c:forEach items="${listC}" var="c">
                  <option value="${c.category_id}" ${c.category_id == p.category_id ? 'selected' : ''}>
                      ${c.category_name}
                  </option>
                </c:forEach>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label fw-bold">Hình ảnh chính sản phẩm</label>
              <div class="mb-2 border p-2 d-inline-block rounded bg-white">
                <span class="d-block mb-1 small text-muted">Ảnh hiện tại:</span>
                <img src="${p.image_url}" alt="Ảnh cũ" style="height: 80px; border-radius: 5px;">
              </div>
              <input type="file" name="image" class="form-control" accept="image/*">
              <small class="text-muted">Bỏ trống nếu không muốn thay đổi ảnh chính.</small>
            </div>

            <div class="mb-4 p-3 border rounded bg-white">
                <label class="form-label fw-bold">Quản lý hình ảnh phụ</label>

                <c:if test="${not empty extraImages}">
                    <div class="mb-3">
                        <span class="d-block mb-2 small text-muted">Các ảnh phụ hiện tại (Click 'X' để xóa):</span>
                        <div class="d-flex flex-wrap gap-3">
                            <c:forEach items="${extraImages}" var="img" varStatus="loop">
                                <div class="position-relative border p-1 rounded bg-light" id="old-img-${loop.index}">
                                    <img src="${img}" style="height: 80px; width: 80px; object-fit: cover; border-radius: 4px;">
                                    <button type="button" class="btn btn-danger btn-delete-img shadow"
                                            onclick="removeOldExtraImage('${img}', 'old-img-${loop.index}')">
                                        <i class="bi bi-x"></i>
                                    </button>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>

                <div id="deletedImagesContainer"></div>

                <div>
                    <label class="form-label fw-bold small">Thêm ảnh phụ mới (Không bắt buộc)</label>
                    <input type="file" id="extraImages" name="extraImages" class="form-control" accept="image/*" multiple onchange="displaySelectedFiles()">
                    <small class="text-muted d-block mt-1">Bạn có thể chọn nhiều ảnh cùng lúc (giữ phím Ctrl hoặc quét chuột).</small>

                    <div id="fileList" class="mt-2 p-3 border rounded-3 bg-light shadow-sm" style="display: none;">
                        <div class="fw-bold mb-2 text-success border-bottom pb-2">
                            <i class="bi bi-file-earmark-check me-2"></i>Ảnh mới chuẩn bị tải lên:
                        </div>
                        <ul id="fileNameList" class="list-unstyled mb-0 ms-2"></ul>
                    </div>
                </div>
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
  function calculateDiscount() {
    const price = document.getElementById('price').value || 0;
    const discount = document.getElementById('discount').value || 0;
    const finalPrice = price * (1 - (discount / 100));
    document.getElementById('finalPrice').innerText = new Intl.NumberFormat('vi-VN').format(Math.round(finalPrice));
  }

  window.onload = calculateDiscount;

  // Hàm xử lý khi Admin bấm xóa ảnh phụ hiện tại
  function removeOldExtraImage(imageUrl, divId) {
      // 1. Ẩn ảnh trên giao diện
      document.getElementById(divId).style.display = 'none';

      // 2. Tạo một input ẩn chứa URL của ảnh cần xóa để gửi về Servlet
      const input = document.createElement('input');
      input.type = 'hidden';
      input.name = 'deleteExtraImages';
      input.value = imageUrl;
      document.getElementById('deletedImagesContainer').appendChild(input);
  }

  // Hàm hiển thị list tên file giống bên trang Thêm Sản Phẩm
  function displaySelectedFiles() {
      const input = document.getElementById('extraImages');
      const fileListDiv = document.getElementById('fileList');
      const fileNameList = document.getElementById('fileNameList');

      fileNameList.innerHTML = '';

      if (input.files.length > 0) {
          fileListDiv.style.display = 'block';

          Array.from(input.files).forEach((file) => {
              const li = document.createElement('li');
              li.className = "mb-2 py-2 px-3 bg-white rounded-2 d-flex justify-content-between align-items-center border";

              li.innerHTML = `
                  <div class="text-truncate me-3">
                      <i class="bi bi-file-earmark-image text-primary me-2"></i>
                      <span class="font-monospace small">\${file.name}</span>
                  </div>
                  <span class="badge rounded-pill bg-info text-dark">
                      \${(file.size / 1024).toFixed(1)} KB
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