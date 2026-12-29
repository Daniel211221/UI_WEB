<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Slider - Admin</title>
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
            --radius-card: 20px;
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
            transition: all 0.3s;
        }

        @media (max-width: 992px) {
            .main-content {
                margin-left: 0;
                padding: 20px 16px;
            }
        }

        /* --- PAGE HEADER --- */
        .page-header {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 20px 28px;
            margin-bottom: 24px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 14px;
        }

        .brand-eyebrow {
            display: block;
            font-size: 0.65rem;
            font-weight: 700;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            margin-bottom: 2px;
        }

        .page-title {
            font-size: 1.4rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 9px 22px;
            font-size: 0.88rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: all 0.25s ease;
        }

        .btn-brand:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(0, 0, 0, 0.12);
        }

        .btn-pill-outline {
            background-color: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 5px 14px;
            font-size: 0.8rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-pill-outline:hover {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .btn-pill-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            border-radius: var(--radius-pill);
            padding: 5px 14px;
            font-size: 0.8rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-pill-success:hover {
            background-color: #15803d;
            border-color: #15803d;
            color: #ffffff;
        }

        .btn-pill-danger {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-pill);
            padding: 5px 14px;
            font-size: 0.8rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-pill-danger:hover {
            background-color: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }

        /* --- ALERT --- */
        .alert-custom-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            border-radius: 14px;
            font-size: 0.9rem;
            font-weight: 500;
            padding: 14px 18px;
        }

        /* --- TABLE CARD --- */
        .table-card {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
            overflow: hidden;
        }

        .table {
            margin-bottom: 0;
        }

        .table thead th {
            background-color: var(--bg-subtle);
            color: var(--ink-secondary);
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 15px 18px;
            white-space: nowrap;
        }

        .table tbody td {
            padding: 18px;
            vertical-align: middle;
            border-bottom: 1px solid var(--border-subtle);
            font-size: 0.92rem;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .table-hover tbody tr:hover td {
            background-color: #fafafa;
        }

        .slider-img-stage {
            display: inline-block;
            padding: 4px;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: 14px;
        }

        .slider-img {
            width: 280px;
            height: 110px;
            object-fit: cover;
            border-radius: 10px;
            display: block;
        }

        /* --- BADGES --- */
        .badge-status {
            padding: 5px 13px;
            border-radius: var(--radius-pill);
            font-size: 0.76rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
        }

        .status-active {
            background-color: #f0fdf4;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }

        .status-hidden {
            background-color: var(--bg-subtle);
            color: var(--ink-secondary);
            border: 1px solid var(--border-subtle);
        }

        .empty-state {
            padding: 64px 24px;
            text-align: center;
            color: var(--ink-secondary);
        }

        .admin-footer {
            margin-top: 28px;
            text-align: center;
            color: var(--ink-muted);
            font-size: 0.82rem;
        }
    </style>
</head>
<body>

    <%-- SIDEBAR NHÚNG VÀO --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="slider" />
    </jsp:include>

    <div class="main-content">

        <div class="page-header">
            <div>
                <span class="brand-eyebrow">Technomous Admin</span>
                <h4 class="page-title"><i class="bi bi-images"></i> Quản lý Slider (Banner)</h4>
            </div>
            <a href="add-slider" class="btn-brand">
                <i class="bi bi-plus-circle"></i> Thêm Slider Mới
            </a>
        </div>

        <%-- Hiển thị thông báo thành công/thất bại từ Servlet --%>
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-custom-success alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <c:remove var="message" scope="session" />
        </c:if>

        <div class="table-card">
            <div class="table-responsive">
                <table class="table table-hover align-middle text-center">
                    <thead>
                        <tr>
                            <th style="width: 80px;">ID</th>
                            <th style="width: 320px;">Hình Ảnh Banner</th>
                            <th class="text-start">Tiêu đề quảng cáo</th>
                            <th>Trạng thái</th>
                            <th style="width: 200px;">Hành động</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${listS}" var="s">
                            <tr>
                                <td class="fw-bold text-muted">#${s.slider_id}</td>
                                <td>
                                    <div class="slider-img-stage">
                                        <img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}" class="slider-img">
                                    </div>
                                </td>
                                <td class="text-start">
                                    <div class="fw-bold text-dark">${s.title}</div>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.status_slider == 1}">
                                            <span class="badge-status status-active">
                                                <i class="bi bi-check-circle-fill"></i> Đang hiện
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge-status status-hidden">
                                                <i class="bi bi-eye-slash-fill"></i> Đang ẩn
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="d-inline-flex align-items-center gap-2">
                                        <c:choose>
                                            <c:when test="${s.status_slider == 1}">
                                                <a href="toggle-slider?id=${s.slider_id}&status=0" class="btn-pill-outline" title="Ẩn Slider">
                                                    <i class="bi bi-eye-slash"></i> Ẩn
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="toggle-slider?id=${s.slider_id}&status=1" class="btn-pill-success" title="Hiện Slider">
                                                    <i class="bi bi-eye"></i> Hiện
                                                </a>
                                            </c:otherwise>
                                        </c:choose>

                                        <a href="delete-slider?id=${s.slider_id}"
                                           class="btn-pill-danger"
                                           onclick="return confirm('Bạn có chắc chắn muốn XÓA VĨNH VIỄN slider này khỏi Database?');">
                                            <i class="bi bi-trash"></i> Xóa
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <c:if test="${empty listS}">
                <div class="empty-state">
                    <i class="bi bi-image opacity-25 d-block mb-3" style="font-size: 3.5rem;"></i>
                    <p class="mb-0 fw-medium">Chưa có Slider nào được tải lên.</p>
                </div>
            </c:if>
        </div>

        <div class="admin-footer">
            © 2026 Technomous Admin - Quản lý giao diện linh hoạt
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>