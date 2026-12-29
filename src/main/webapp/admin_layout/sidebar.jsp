<%@ page pageEncoding="UTF-8" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
    /* Reset font cho sidebar */
    .sidebar, .sidebar * {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif !important;
    }

    .sidebar {
        width: 260px;
        height: 100vh;
        position: fixed;
        background: #ffffff; /* Nền trắng sáng */
        border-right: 1px solid #e5e5e5; /* Viền xám nhạt chia tách */
        padding-top: 24px;
        z-index: 1000;
        overflow-y: auto;
    }

    /* Tiêu đề Brand */
    .sidebar-brand {
        padding: 0 24px 24px;
        border-bottom: 1px solid #e5e5e5;
        margin-bottom: 16px;
    }
    .sidebar-brand h3 {
        color: #111111;
        letter-spacing: -0.5px;
    }

    /* Các link menu */
    .sidebar .nav-link {
        color: #707072;
        margin: 4px 16px;
        padding: 12px 16px;
        border-radius: 8px;
        transition: all 0.2s ease;
        font-size: 15px;
        font-weight: 500;
        display: flex;
        align-items: center;
    }
    .sidebar .nav-link i { font-size: 1.15rem; }

    /* Hiệu ứng Hover */
    .sidebar .nav-link:hover {
        background: #f5f5f5;
        color: #111111;
    }

    /* Trạng thái Đang chọn (Active) */
    .sidebar .nav-link.active {
        background: #111111 !important;
        color: #ffffff !important;
        font-weight: 600;
        box-shadow: 0 4px 12px rgba(0,0,0,0.08);
    }

    /* Đường kẻ ngang */
    .sidebar hr.mx-3 {
        border-color: #e5e5e5;
        opacity: 1;
        margin: 16px 16px;
    }

    /* Nút về trang mua hàng */
    .sidebar .nav-link.btn-return {
        background: #f9f9f9;
        border: 1px solid #e5e5e5;
        color: #111111;
        font-weight: 600;
        justify-content: center;
    }
    .sidebar .nav-link.btn-return:hover {
        background: #111111;
        color: #ffffff;
        border-color: #111111;
    }

    /* Ẩn thanh cuộn nếu có */
    .sidebar::-webkit-scrollbar { width: 6px; }
    .sidebar::-webkit-scrollbar-thumb { background-color: #e5e5e5; border-radius: 10px; }
</style>

<div class="sidebar">
    <div class="sidebar-brand text-center">
        <h3 class="fw-bold m-0 text-uppercase">Technomous</h3>
    </div>

    <ul class="nav flex-column">
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin"
               class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                <i class="bi bi-speedometer2 me-3"></i> Tổng quan
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-orders"
               class="nav-link ${param.active == 'orders' ? 'active' : ''}">
                <i class="bi bi-cart-check me-3"></i> Quản lý đơn hàng
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/products"
               class="nav-link ${param.active == 'products' ? 'active' : ''}">
                <i class="bi bi-box-seam me-3"></i> Quản lý sản phẩm
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/category"
               class="nav-link ${param.active == 'category' ? 'active' : ''}">
                <i class="bi bi-tags me-3"></i> Quản lý danh mục
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-users"
               class="nav-link ${param.active == 'users' ? 'active' : ''}">
                <i class="bi bi-people me-3"></i> Khách hàng
            </a>
        </li>

        <!-- ========================================================================= -->
        <!-- MỤC THÊM MỚI: QUẢN LÝ ĐÁNH GIÁ -->
        <!-- ========================================================================= -->
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/feedback"
               class="nav-link ${param.active == 'feedback' ? 'active' : ''}">
                <i class="bi bi-chat-left-heart me-3"></i> Quản lý đánh giá
            </a>
        </li>
        <!-- ========================================================================= -->

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/behavior"
               class="nav-link ${param.active == 'behavior' ? 'active' : ''}">
                <i class="bi bi-diagram-3 me-3"></i> Phân tích hành vi
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-slider"
               class="nav-link ${param.active == 'slider' ? 'active' : ''}">
                <i class="bi bi-images me-3"></i> Quản lý Slider
            </a>
        </li>

        <hr class="mx-3">

        <li class="nav-item mt-2">
            <a href="${pageContext.request.contextPath}/home"
               class="nav-link btn-return mx-3">
                <i class="bi bi-house-door me-2"></i> Về trang mua hàng
            </a>
        </li>
    </ul>
</div>