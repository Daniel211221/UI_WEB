<%@ page pageEncoding="UTF-8" %>
<style>
    /* ===== TIÊU CHUẨN THANH CUỘN SIÊU MỎNG THẨM MỸ (MODERN SLEEK SCROLLBAR) CHO ADMIN ===== */
    html {
        scrollbar-width: thin;
        scrollbar-color: #cbd5e1 transparent;
    }

    body {
        overflow-x: hidden;
    }

    ::-webkit-scrollbar {
        width: 6px;
        height: 6px;
    }

    ::-webkit-scrollbar-track {
        background: transparent;
    }

    ::-webkit-scrollbar-thumb {
        background: #cbd5e1;
        border-radius: 9999px;
        transition: background 0.2s ease;
    }

    ::-webkit-scrollbar-thumb:hover {
        background: #94a3b8;
    }

    /* SIDEBAR ADMIN CỐ ĐỊNH & CUỘN MƯỢT TRÊN MÀN HÌNH NHỎ */
    .sidebar {
        width: 250px;
        height: 100vh;
        position: fixed;
        top: 0;
        left: 0;
        background: #212529;
        color: white;
        padding-top: 20px;
        padding-bottom: 25px;
        overflow-y: auto;
        overflow-x: hidden;
        z-index: 1020;
        scrollbar-width: thin;
        scrollbar-color: #475569 transparent;
    }
    .sidebar::-webkit-scrollbar {
        width: 4px;
    }
    .sidebar::-webkit-scrollbar-track {
        background: transparent;
    }
    .sidebar::-webkit-scrollbar-thumb {
        background: #475569;
        border-radius: 9999px;
    }
    .sidebar::-webkit-scrollbar-thumb:hover {
        background: #64748b;
    }

    .sidebar .nav-link { color: rgba(255,255,255,0.8); margin: 5px 15px; border-radius: 5px; transition: 0.3s; }
    .sidebar .nav-link:hover { background: rgba(255,255,255,0.1); color: white; }
    .sidebar .nav-link.active { background: #0d6efd !important; color: white !important; }
    .sidebar-brand { padding: 0 25px 20px; border-bottom: 1px solid #343a40; margin-bottom: 20px; }
    hr.mx-3 { opacity: 0.2; }
</style>

<div class="sidebar">
    <div class="sidebar-brand text-center">
        <h3 class="fw-bold text-white m-0 text-uppercase">Technomous</h3>
    </div>

    <ul class="nav flex-column">
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin"
               class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                <i class="bi bi-speedometer2 me-2"></i> Tổng quan
            </a>
        </li>
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-orders"
               class="nav-link ${param.active == 'orders' ? 'active' : ''}">
                <i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng
            </a>
        </li>
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/products"
               class="nav-link ${param.active == 'products' ? 'active' : ''}">
                <i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/category"
               class="nav-link ${param.active == 'category' ? 'active' : ''}">
                <i class="bi bi-tags me-2"></i> Quản lý danh mục
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-users"
               class="nav-link ${param.active == 'users' ? 'active' : ''}">
                <i class="bi bi-people me-2"></i> Khách hàng
            </a>
        </li>

        <!-- ========================================================================= -->
        <!-- MỤC THÊM MỚI: QUẢN LÝ ĐÁNH GIÁ -->
        <!-- ========================================================================= -->
        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/feedback"
               class="nav-link ${param.active == 'feedback' ? 'active' : ''}">
                <i class="bi bi-chat-left-heart me-2"></i> Quản lý đánh giá
            </a>
        </li>
        <!-- ========================================================================= -->

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/behavior"
               class="nav-link ${param.active == 'behavior' ? 'active' : ''}">
                <i class="bi bi-diagram-3 me-2"></i> Phân tích hành vi SVM
            </a>
        </li>

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin-slider"
               class="nav-link ${param.active == 'slider' ? 'active' : ''}">
                <i class="bi bi-images me-2"></i> Quản lý Slider
            </a>
        </li>

        <hr class="mx-3 border-secondary">

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/home"
               class="nav-link text-warning">
                <i class="bi bi-house-door me-2"></i> Về trang mua hàng
            </a>
        </li>
    </ul>
</div>