<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm Slider Mới - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --radius-card: 24px;
            --radius-input: 14px;
            --radius-pill: 999px;
        }

        body {
            min-height: 100vh;
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .main-content {
            margin-left: 250px;
            padding: 32px;
            min-height: 100vh;
        }

        @media (max-width: 992px) {
            .main-content {
                margin-left: 0;
                padding: 20px 16px;
            }
        }

        /* --- PAGE HEADER --- */
        .page-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: 20px;
            padding: 20px 28px;
            margin-bottom: 28px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
        }

        .btn-back-circle {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: var(--bg-subtle);
            color: var(--ink-primary);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: all 0.2s ease;
        }

        .btn-back-circle:hover {
            background: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .brand-eyebrow {
            display: inline-block;
            font-size: 0.65rem;
            font-weight: 700;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            margin-bottom: 2px;
        }

        .page-title {
            font-size: 1.35rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
            margin: 0;
        }

        /* --- FORM CARD --- */
        .slider-card {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.03);
            padding: 36px;
            animation: fadeUp 0.5s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        @media (max-width: 576px) {
            .slider-card {
                padding: 24px 20px;
                border-radius: 20px;
            }
        }

        .form-label-custom {
            font-size: 0.78rem;
            font-weight: 700;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 8px;
            display: block;
        }

        .form-control {
            border-radius: var(--radius-input);
            padding: 12px 16px;
            font-size: 0.94rem;
            color: var(--ink-primary);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            transition: all 0.2s ease;
        }

        .form-control::placeholder {
            color: var(--ink-muted);
        }

        .form-control:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
            color: var(--ink-primary);
        }

        .input-group-custom .input-group-text {
            border-radius: var(--radius-input) 0 0 var(--radius-input);
            border: 1px solid var(--border-subtle);
            border-right: none;
            background-color: var(--bg-subtle);
            color: var(--ink-secondary);
            padding: 0 16px;
        }

        .input-group-custom .form-control {
            border-radius: 0 var(--radius-input) var(--radius-input) 0;
        }

        .preview-box {
            margin-top: 14px;
            border: 1.5px dashed var(--border-subtle);
            border-radius: 16px;
            background: var(--bg-subtle);
            padding: 14px;
            text-align: center;
        }

        #imagePreview {
            width: 100%;
            max-height: 260px;
            object-fit: cover;
            border-radius: 12px;
            display: none;
            margin-top: 8px;
            border: 1px solid var(--border-subtle);
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.06);
        }

        /* --- STATUS RADIO CARDS --- */
        .status-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
        }

        @media (max-width: 576px) {
            .status-grid {
                grid-template-columns: 1fr;
            }
        }

        .status-option {
            border: 1.5px solid var(--border-subtle);
            border-radius: 14px;
            padding: 14px 16px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 10px;
            background: var(--bg-surface);
            transition: all 0.2s ease;
            margin: 0;
        }

        .status-option:hover {
            border-color: #b0b0b5;
        }

        .status-option:has(input:checked) {
            border-color: var(--ink-primary);
            background: var(--bg-subtle);
        }

        .status-option input[type="radio"] {
            accent-color: var(--ink-primary);
            width: 17px;
            height: 17px;
            margin: 0;
            cursor: pointer;
        }

        .status-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
        }

        .status-dot-active { background-color: #16a34a; }
        .status-dot-hidden { background-color: #8e8e93; }

        .status-label-text {
            font-size: 0.9rem;
            font-weight: 600;
            color: var(--ink-primary);
        }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 12px 32px;
            font-size: 0.94rem;
            font-weight: 600;
            letter-spacing: 0.01em;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: all 0.25s ease;
        }

        .btn-brand:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .btn-outline-dark-pill {
            background-color: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 12px 28px;
            font-size: 0.94rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }

        .btn-outline-dark-pill:hover {
            background-color: var(--bg-subtle);
            border-color: var(--ink-primary);
            color: var(--ink-primary);
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(14px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="slider" />
    </jsp:include>

    <div class="main-content">
        <div class="page-header">
            <div class="d-flex align-items-center gap-3">
                <a href="admin-slider" class="btn-back-circle" title="Quay lại danh sách">
                    <i class="bi bi-arrow-left"></i>
                </a>
                <div>
                    <span class="brand-eyebrow">Technomous Admin</span>
                    <h4 class="page-title">Thêm Banner Quảng Cáo Mới</h4>
                </div>
            </div>
        </div>

        <div class="row justify-content-center">
            <div class="col-md-10 col-lg-7 col-xl-6">
                <div class="slider-card">
                    <form action="add-slider" method="POST" enctype="multipart/form-data">

                        <div class="mb-4">
                            <label class="form-label-custom">Tiêu đề quảng cáo</label>
                            <input type="text" name="title" class="form-control"
                                   placeholder="Ví dụ: Siêu sale mùa hè" required>
                        </div>

                        <div class="mb-4">
                            <label class="form-label-custom">Chọn hình ảnh từ máy tính</label>
                            <div class="input-group input-group-custom">
                                <span class="input-group-text"><i class="bi bi-image"></i></span>
                                <input type="file" id="imageFileInput" name="imageFile" class="form-control" accept="image/*" required>
                            </div>
                            <div class="form-text text-muted mt-2" style="font-size: 0.82rem;">
                                <i class="bi bi-folder2-open me-1"></i>Ảnh sẽ được lưu tự động vào <code>/images/sliders/</code>
                            </div>

                            <div class="preview-box">
                                <small class="text-muted fw-medium d-block">Xem trước banner</small>
                                <img id="imagePreview" src="" alt="Preview">
                            </div>
                        </div>

                        <div class="mb-4">
                            <label class="form-label-custom">Trạng thái hiển thị</label>
                            <div class="status-grid mt-2">
                                <label class="status-option" for="status1">
                                    <input class="form-check-input" type="radio" name="status" id="status1" value="1" checked>
                                    <span class="status-dot status-dot-active"></span>
                                    <span class="status-label-text">Công khai ngay</span>
                                </label>
                                <label class="status-option" for="status0">
                                    <input class="form-check-input" type="radio" name="status" id="status0" value="0">
                                    <span class="status-dot status-dot-hidden"></span>
                                    <span class="status-label-text">Tạm ẩn</span>
                                </label>
                            </div>
                        </div>

                        <hr class="my-4" style="border-color: var(--border-subtle); opacity: 1;">

                        <div class="d-flex gap-3 flex-wrap">
                            <button type="submit" class="btn-brand flex-grow-1">
                                <i class="bi bi-cloud-arrow-up"></i> Lưu Banner
                            </button>
                            <a href="admin-slider" class="btn-outline-dark-pill">Hủy bỏ</a>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script>
        const fileInput = document.getElementById('imageFileInput');
        const imagePreview = document.getElementById('imagePreview');

        fileInput.addEventListener('change', function() {
            const file = this.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    imagePreview.src = e.target.result;
                    imagePreview.style.display = 'block';
                }
                reader.readAsDataURL(file);
            }
        });
    </script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>