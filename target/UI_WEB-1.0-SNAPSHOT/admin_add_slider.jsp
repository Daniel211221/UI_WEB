<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thêm Slider Mới - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        /* Đảm bảo khoảng cách với Sidebar (khớp với trang danh sách) */
        .main-content {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
        }

        .card { border: none; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); }

        .page-header {
            background: white;
            padding: 20px 30px;
            margin: -30px -30px 30px -30px;
            border-bottom: 1px solid #dee2e6;
        }

        .form-label { fw-bold: 600; color: #495057; }

        /* Preview ảnh khi nhập link */
        #imagePreview {
            width: 100%;
            max-height: 200px;
            object-fit: cover;
            border-radius: 10px;
            display: none; /* Ẩn khi chưa có link */
            margin-top: 10px;
            border: 1px solid #dee2e6;
        }

        @media (max-width: 992px) {
            .main-content { margin-left: 0; }
        }
    </style>
</head>
<body>

    <%-- SIDEBAR --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="slider" />
    </jsp:include>

    <div class="main-content">
        <div class="page-header">
            <h4 class="m-0 fw-bold text-dark">
                <a href="admin-slider" class="text-decoration-none text-muted me-2">
                    <i class="bi bi-arrow-left"></i>
                </a>
                Thêm Banner Quảng Cáo Mới
            </h4>
        </div>

        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6">
                <div class="card">
                    <div class="card-body p-4">
                        <form action="add-slider" method="POST">

                            <div class="mb-4">
                                <label class="form-label fw-bold">Tiêu đề quảng cáo</label>
                                <input type="text" name="title" class="form-control form-control-lg"
                                       placeholder="Ví dụ: Siêu Sale Công Nghệ 4.4" required>
                                <div class="form-text">Tiêu đề này sẽ hiển thị khi di chuột vào ảnh.</div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-bold">Đường dẫn hình ảnh (Image URL)</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light"><i class="bi bi-link-45deg"></i></span>
                                    <input type="text" id="imageUrlInput" name="imageUrl" class="form-control"
                                           placeholder="images/sliders/ten_anh.png" required>
                                </div>
                                <div class="form-text">Bạn nên để ảnh trong thư mục images/sliders/ của dự án.</div>

                                <div class="mt-3">
                                    <small class="text-muted d-block mb-1">Xem trước banner:</small>
                                    <img id="imagePreview" src="" alt="Preview">
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-bold">Trạng thái hiển thị</label>
                                <div class="d-flex gap-4 mt-2">
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="status" id="status1" value="1" checked>
                                        <label class="form-check-label" for="status1">
                                            <span class="badge bg-success">Công khai ngay</span>
                                        </label>
                                    </div>
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="status" id="status0" value="0">
                                        <label class="form-check-label" for="status0">
                                            <span class="badge bg-secondary">Tạm ẩn (Lưu nháp)</span>
                                        </label>
                                    </div>
                                </div>
                            </div>

                            <hr class="my-4 text-muted opacity-25">

                            <div class="d-flex gap-2">
                                <button type="submit" class="btn btn-primary btn-lg px-5 fw-bold shadow-sm">
                                    <i class="bi bi-cloud-arrow-up me-2"></i>Lưu Banner
                                </button>
                                <a href="admin-slider" class="btn btn-light btn-lg px-4 border">Hủy bỏ</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <div class="mt-5 text-center text-muted small">
            © 2026 Technomous Admin - Hệ thống quản lý Banner chuyên nghiệp
        </div>
    </div>

    <script>
        const imageInput = document.getElementById('imageUrlInput');
        const imagePreview = document.getElementById('imagePreview');

        imageInput.addEventListener('input', function() {
            if (this.value.trim() !== "") {
                imagePreview.src = this.value;
                imagePreview.style.display = 'block';
            } else {
                imagePreview.style.display = 'none';
            }
        });

        // Xử lý nếu ảnh lỗi không tìm thấy path
        imagePreview.onerror = function() {
            this.style.display = 'none';
        };
    </script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>