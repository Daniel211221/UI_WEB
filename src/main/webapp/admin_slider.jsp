<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Slider - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        /* FIX LỖI HIỂN THỊ: Đẩy nội dung sang phải để không bị Sidebar đè */
        .main-content {
            margin-left: 250px; /* Khoảng cách này phải bằng chiều rộng Sidebar của bạn */
            padding: 30px;
            min-height: 100vh;
            transition: all 0.3s;
        }

        /* Tối ưu ảnh Slider giống như trong database */
        .slider-img {
            width: 280px;
            height: 110px;
            object-fit: cover;
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            border: 2px solid #fff;
        }

        .card { border: none; border-radius: 15px; }

        .page-header {
            background: white;
            padding: 20px 30px;
            margin: -30px -30px 30px -30px; /* Tràn viền header */
            border-bottom: 1px solid #dee2e6;
            box-shadow: 0 2px 4px rgba(0,0,0,0.02);
        }

        /* Responsive cho màn hình nhỏ */
        @media (max-width: 992px) {
            .main-content { margin-left: 0; padding: 15px; }
        }
    </style>
</head>
<body>

    <%-- SIDEBAR NHÚNG VÀO --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="slider" />
    </jsp:include>

    <%-- NỘI DUNG CHÍNH: Không dùng row/col-md-10 ở đây nếu Sidebar dùng position:fixed --%>
    <div class="main-content">

        <div class="page-header d-flex justify-content-between align-items-center">
            <h4 class="m-0 fw-bold text-dark">
                <i class="bi bi-images text-primary me-2"></i>Quản lý Slider (Banner)
            </h4>
            <a href="add-slider" class="btn btn-success fw-bold shadow-sm">
                <i class="bi bi-plus-circle me-1"></i> Thêm Slider Mới
            </a>
        </div>

        <%-- Hiển thị thông báo thành công/thất bại từ Servlet --%>
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-success alert-dismissible fade show mb-3 shadow-sm border-0" role="alert" style="border-radius: 10px;">
                <i class="bi bi-check-circle-fill me-2"></i> ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <%-- Xóa thông báo sau khi hiển thị xong --%>
            <c:remove var="message" scope="session" />
        </c:if>
        <div class="card shadow-sm border-0">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle text-center mb-0">
                        <thead class="table-dark">
                            <tr>
                                <th style="width: 80px;">ID</th>
                                <th style="width: 320px;">Hình Ảnh Banner</th>
                                <th class="text-start">Tiêu đề quảng cáo</th>
                                <th>Trạng thái</th>
                                <th style="width: 180px;">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listS}" var="s">
                                <tr>
                                    <td class="fw-bold text-muted">#${s.slider_id}</td>
                                    <td>
                                        <img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}" class="slider-img">
                                    </td>
                                    <td class="text-start">
                                        <div class="fw-bold text-secondary">${s.title}</div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.status_slider == 1}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2">
                                                    <i class="bi bi-check-circle-fill me-1"></i> Đang hiện
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle px-3 py-2">
                                                    <i class="bi bi-eye-slash-fill me-1"></i> Đang ẩn
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="btn-group">
                                            <c:choose>
                                                <c:when test="${s.status_slider == 1}">
                                                    <form action="toggle-slider" method="post" class="d-inline">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                        <input type="hidden" name="id" value="${s.slider_id}">
                                                        <input type="hidden" name="status" value="0">
                                                        <button type="submit" class="btn btn-sm btn-outline-warning px-3" title="Ẩn Slider"><i class="bi bi-eye-slash"></i> Ẩn</button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <form action="toggle-slider" method="post" class="d-inline">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                        <input type="hidden" name="id" value="${s.slider_id}">
                                                        <input type="hidden" name="status" value="1">
                                                        <button type="submit" class="btn btn-sm btn-outline-success px-3" title="Hiện Slider"><i class="bi bi-eye"></i> Hiện</button>
                                                    </form>
                                                </c:otherwise>
                                            </c:choose>

                                            <form action="delete-slider" method="post" class="d-inline"
                                                  onsubmit="return confirm('Bạn có chắc chắn muốn XÓA VĨNH VIỄN slider này khỏi Database?');">
                                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                <input type="hidden" name="id" value="${s.slider_id}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger px-3"><i class="bi bi-trash"></i> Xóa</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>

                <c:if test="${empty listS}">
                    <div class="py-5 text-center">
                        <i class="bi bi-image-fill text-muted opacity-25" style="font-size: 4rem;"></i>
                        <p class="text-muted mt-2">Chưa có Slider nào được tải lên.</p>
                    </div>
                </c:if>
            </div>
        </div>

        <div class="mt-4 text-center text-muted small">
            © 2026 Technomous Admin - Quản lý giao diện linh hoạt
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>