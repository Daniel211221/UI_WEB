<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<style>
    /* ===== TIÊU CHUẨN THANH CUỘN SIÊU MỎNG THẨM MỸ (MODERN SLEEK SCROLLBAR) ===== */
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

    /* ===== RESET & CHUNG ===== */

    .navbar, .category-bar, .user-dropdown-menu, .mega-menu-container, input, button {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif !important;
    }

    .navbar-blue {
        background-color: #007bff; /* Bootstrap primary blue */
    }

    ul { list-style: none; margin: 0; padding: 0; }

    /* CỐ ĐỊNH TOÀN BỘ CỤM HEADER KHI CUỘN TRANG */
    .header-sticky-wrapper {
        position: sticky;
        top: 0;
        z-index: 1030;
        width: 100%;
        box-shadow: 0 4px 14px rgba(0, 0, 0, 0.12);
    }

    .navbar {
        background-color: #007bff !important;
        position: relative;
        z-index: 1032;
        padding-top: 5px !important;
        padding-bottom: 5px !important;
    }
    .category-bar {
        background-color: #0070e8 !important;
        position: relative;
        z-index: 1031;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1) !important;
        border-top: 1px solid rgba(255, 255, 255, 0.12);
    }

    /* KHUNG NỘI DUNG CHÍNH CỦA NAVBAR TRÊN (FLEX CÂN ĐỐI 3 PHẦN) */
    @media (min-width: 992px) {
        .header-custom-container {
            display: flex !important;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 15px;
        }

        .header-brand-box {
            flex: 0 0 auto;
        }

        .search-wrapper {
            flex: 1 1 auto;
            max-width: 520px !important;
            margin: 0 auto !important;
            position: relative !important;
        }

        .header-actions-box {
            flex: 0 0 auto;
            display: flex;
            align-items: center;
            gap: 8px;
            justify-content: flex-end;
        }
    }

    /* KHUNG NỘI DUNG THANH DANH MỤC */
    .category-custom-container {
        width: 100%;
        max-width: 1200px;
        margin-right: auto;
        margin-left: auto;
        padding-right: 15px;
        padding-left: 15px;
        display: flex;
        align-items: center;
        justify-content: center; /* Giữ toàn bộ cụm danh mục ở chính giữa màn hình */
        position: relative; /* Neo giữ mega menu luôn ở giữa theo khung này */
    }

    /* ===== CHỮ VÀ ICON TRÊN HEADER  ===== */
    .nav-icon-text {
        font-size: 13px !important;
        font-weight: 500 !important;
        color: #f1f5f9 !important;
        transition: all 0.2s;
    }

    /* ===== USER DROPDOWN ===== */
    .user-nav-dropdown { position: relative; display: inline-block; }
    .user-nav-trigger {
        display: flex; align-items: center; padding: 4px 10px;
        cursor: pointer; transition: 0.2s;
        text-decoration: none;
        border-radius: 8px;
        gap: 6px;
    }

    .user-nav-trigger:hover {
        background-color: rgba(255, 255, 255, 0.15);
    }
    .user-nav-trigger:hover * {
        color: #ffffff !important;
    }

    /* Khung tròn icon tài khoản */
    .user-icon-circle {
        width: 28px; height: 28px;
        background-color: rgba(255, 255, 255, 0.15) !important;
        border-radius: 50%;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.88rem !important;
        border: 1px solid rgba(255, 255, 255, 0.25);
    }
    .user-icon-circle i {
        color: #f1f5f9 !important;
    }

    /* ===== MENU TÀI KHOẢN  ===== */
    .user-dropdown-menu {
        display: none; position: absolute; top: 100%; right: 0; background: #ffffff !important;
        min-width: 220px; box-shadow: 0 8px 20px rgba(0,0,0,0.15); border-radius: 8px;
        overflow: hidden; z-index: 1200;
        border: 1px solid #eee;
    }
    .user-nav-dropdown:hover .user-dropdown-menu { display: block; }
    .dropdown-user-header { padding: 12px 15px; background: #f8f9fa; border-bottom: 1px solid #eee; }
    .dropdown-user-header span { display: inline; font-size: 12px !important; color: #6c757d !important; margin-right: 5px; }
    .dropdown-user-header strong { color: #333333 !important; font-size: 14px !important; }

    .user-dropdown-menu li a {
        display: flex; align-items: center; gap: 10px; padding: 10px 15px;
        color: #333333 !important;
        text-decoration: none; font-size: 14px !important; transition: all 0.2s;
    }
    .user-dropdown-menu li a i { color: #333333 !important; }

    .user-dropdown-menu li a:hover { background-color: #f5f5f5 !important; color: #0056b3 !important; }
    .user-dropdown-menu li a:hover i { color: #0056b3 !important; }
    .user-dropdown-menu li a.text-danger:hover { background-color: #fff1f1 !important; color: #d70018 !important; }
    .user-dropdown-menu li a.text-danger:hover i { color: #d70018 !important; }

    /* CHỈNH SỬA Ô TÌM KIẾM */
    .form-control.rounded-pill {
        font-size: 13.5px !important;
        height: 36px !important;
        background-color: #ffffff !important;
        color: #1e293b !important;
        border: none !important;
        box-shadow: 0 1px 2px rgba(0,0,0,0.06) !important;
    }
    .pe-5-custom { padding-right: 90px !important; }

    /* HIỆU ỨNG CHO NÚT TÌM KIẾM */
    .search-btn-custom {
        display: flex; align-items: center; gap: 4px; font-size: 12.5px !important; height: 100%; padding: 0 14px;
        transition: all 0.2s ease-in-out;
    }
    .search-btn-custom i, .search-btn-custom span {
        color: #64748b !important;
        transition: color 0.2s;
    }
    .search-btn-custom:hover {
        transform: translateY(-50%) scale(1.05) !important;
    }
    .search-btn-custom:hover i, .search-btn-custom:hover span {
        color: #0056b3 !important;
    }

    /* ===== MENU DANH MỤC ===== */
    .category-menu {
        display: flex;
        justify-content: center;
        align-items: center;
        gap: 4px;
        width: auto;
        margin: 0;
        padding: 0;
    }

    .category-root {
        position: static !important;
        text-align: center;
    }

    /* HIỆU ỨNG HOVER ĐỔI MÀU NỀN SÁNG */
    .category-root > a {
        display: block;
        padding: 6px 14px;
        text-decoration: none;
        white-space: nowrap;
        font-size: 13px !important;
        font-weight: 500 !important;
        color: #f1f5f9 !important;
        border-radius: 6px;
        transition: all 0.2s ease;
    }

    .category-root:hover > a {
        background-color: rgba(255, 255, 255, 0.15);
        color: #ffffff !important;
    }

    /* ===== MEGA MENU LUÔN CỐ ĐỊNH Ở GIỮA THANH BAR ===== */
    .mega-menu-container {
        display: none;
        position: absolute;
        top: 100%;
        left: 50%;
        transform: translateX(-50%); /* Luôn giữ bảng ở vị trí chính giữa tuyệt đối */
        width: 650px; /* Độ rộng vừa vặn cho các cột thương hiệu & nhu cầu ôm khít nhau */
        background: #ffffff !important;
        box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
        border-radius: 8px;
        padding: 14px 18px;
        z-index: 9999;
        border: 1px solid #eef0f3;
        text-align: left;
    }

    .category-root:hover .mega-menu-container {
        display: flex !important;
    }

    .mega-column.col-brands {
        flex: 1.8;
        padding-right: 15px;
        border-right: 1px solid #ededed;
    }

    .mega-column.col-attributes {
        flex: 1;
        padding-left: 18px;
    }

    .mega-title {
        font-size: 13px !important;
        font-weight: bold !important;
        color: #111111 !important;
        margin-bottom: 6px;
        text-transform: uppercase;
        letter-spacing: 0.3px;
    }

    .grid-brands {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 2px 8px;
    }

    .grid-attributes {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 2px 8px;
    }

    .mega-item-link {
        display: inline-block !important;
        height: auto !important;
        border: none !important;
        background: none !important;
        padding: 1px 0 !important;
        color: #555555 !important;
        font-size: 12px !important;
        text-decoration: none !important;
        transition: color 0.15s;
        text-align: left !important;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .mega-item-link:hover {
        color: #0056b3 !important;
        background: none !important;
        box-shadow: none !important;
        transform: none !important;
    }

    /* ===== NÚT GIỎ HÀNG HOVER ===== */
    .cart-link-custom {
        display: flex; align-items: center; gap: 6px; text-decoration: none; padding: 4px 10px; border-radius: 8px; transition: 0.2s;
    }
    .cart-link-custom:hover {
        background-color: rgba(255, 255, 255, 0.15);
    }
    .cart-link-custom:hover * {
        color: #ffffff !important;
    }
    .cart-badge { color: #ffffff !important; }

    /* ===== MOBILE RESPONSIVE ===== */
    @media (max-width: 991px) {
        .header-custom-container, .category-custom-container { flex-wrap: wrap; padding-top: 6px; padding-bottom: 6px; }
        .search-wrapper { order: 3; width: 100%; max-width: 100% !important; margin: 6px 0 0 0 !important; }
        .pe-5-custom { padding-right: 80px !important; }
        .nav-icon-text { display: none !important; }
        .category-bar { padding: 0; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        .category-bar::-webkit-scrollbar { display: none; }
        .category-menu { justify-content: flex-start; padding: 0 15px; gap: 4px; }
        .category-root > a { padding: 6px 10px; font-size: 12.5px !important; }
        .mega-menu-container { display: none !important; }
        .user-nav-trigger span, .user-nav-trigger i.bi-chevron-down { display: none; }
    }

    /* Ô tìm kiếm nằm giữa */
    @media (min-width: 992px) {
        .search-wrapper {
            width: 100% !important;
            max-width: 520px !important;
            margin: 0 auto !important;
            position: relative !important;
        }

        .header-actions-box {
            display: flex;
            align-items: center;
            gap: 8px;
            justify-content: flex-end;
        }
    }

    .user-nav-trigger, .cart-link-custom {
        white-space: nowrap !important;
    }
</style>

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script>
    function addToCartAsync(productId) {
        const Toast = Swal.mixin({
            toast: true, position: 'top-end', showConfirmButton: false, timer: 1500
        });
        Toast.fire({ icon: 'success', title: 'Đã thêm vào giỏ hàng!' });
        const cartBadge = document.querySelector('.cart-badge');
        if (cartBadge) {
            cartBadge.innerText = (parseInt(cartBadge.innerText) || 0) + 1;
        }
        fetch('${pageContext.request.contextPath}/add-to-cart?id=' + productId).catch(err => console.error('Lỗi:', err));
    }
</script>

<header class="header-sticky-wrapper">
<nav class="navbar navbar-expand-lg navbar-dark py-1">
    <div class="header-custom-container">

        <a class="navbar-brand header-brand-box d-flex align-items-center m-0" href="${pageContext.request.contextPath}/home">
            <img src="${pageContext.request.contextPath}/images/logo-2.png"
                 alt="Technomous Logo"
                 style="
                    height: 32px;
                    width: auto;
                    border-radius: 4px;
                 ">
        </a>

        <div class="search-wrapper">
            <form action="${pageContext.request.contextPath}/home" method="GET" class="d-flex position-relative m-0">
                <input type="text" name="txtSearch" value="${txtSearch}" class="form-control rounded-pill ps-3.5 pe-5-custom shadow-none" placeholder="Bạn tìm gì hôm nay...">

                <button type="submit" class="btn position-absolute end-0 top-50 translate-middle-y me-1 border-0 bg-transparent search-btn-custom">
                    <i class="bi bi-search"></i>
                    <span class="d-none d-sm-inline opacity-75">Tìm kiếm</span>
                </button>
            </form>
        </div>

        <div class="header-actions-box d-flex align-items-center gap-1 gap-md-2">

            <c:choose>
                <c:when test="${not empty sessionScope.acc}">
                    <div class="user-nav-dropdown">
                        <div class="user-nav-trigger gap-2">
                            <div class="user-icon-circle">
                                <i class="bi bi-person"></i>
                            </div>
                            <span class="nav-icon-text">
                                ${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}
                            </span>
                            <i class="bi bi-chevron-down small opacity-75"></i>
                        </div>

                        <ul class="user-dropdown-menu">
                            <li class="dropdown-user-header">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <span>Xin chào,</span>
                                        <strong>${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}</strong>
                                    </div>
                                    <%-- BỔ SUNG BADGE VAI TRÒ DỄ NHẬN BIẾT --%>
                                    <c:choose>
                                        <c:when test="${sessionScope.acc.role_id == 1}">
                                            <span class="badge bg-danger text-white" style="font-size: 10px;">Admin</span>
                                        </c:when>
                                        <c:when test="${sessionScope.acc.role_id == 2}">
                                            <span class="badge bg-warning text-dark" style="font-size: 10px;">Quản lý</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary text-white" style="font-size: 10px;">Khách hàng</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </li>

                            <%-- CHO PHÉP CẢ ADMIN (role_id == 1) VÀ QUẢN LÝ (role_id == 2) TRUY CẬP TRANG QUẢN TRỊ --%>
                            <c:if test="${sessionScope.acc.role_id == 1 || sessionScope.acc.role_id == 2}">
                                <li>
                                    <a href="${pageContext.request.contextPath}/admin">
                                        <i class="bi bi-shield-lock"></i> Quản trị hệ thống
                                    </a>
                                </li>
                            </c:if>

                            <li><a href="${pageContext.request.contextPath}/account"><i class="bi bi-person-circle"></i> Thông tin tài khoản</a></li>
                            <li><a href="${pageContext.request.contextPath}/logout" class="text-danger"><i class="bi bi-box-arrow-right"></i> Đăng xuất</a></li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="user-nav-trigger gap-2">
                        <div class="user-icon-circle">
                            <i class="bi bi-person"></i>
                        </div>
                        <span class="nav-icon-text">Tài Khoản/Đăng nhập</span>
                    </a>
                </c:otherwise>
            </c:choose>

            <a href="${pageContext.request.contextPath}/cart" class="cart-link-custom">
                <div class="position-relative d-flex align-items-center justify-content-center" style="font-size: 1.15rem; width: 30px; height: 30px;">
                    <i class="bi bi-cart3"></i>
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger cart-badge" style="font-size: 0.65rem; padding: 2px 5px;">
                        ${not empty sessionScope.cartSize ? sessionScope.cartSize : 0}
                    </span>
                </div>
                <span class="nav-icon-text">Giỏ hàng</span>
            </a>
        </div>

    </div>
</nav>

<div class="category-bar">
    <div class="category-custom-container">
        <ul class="category-menu">

            <c:forEach items="${sessionScope.listC}" var="c">
                <li class="category-root">
                    <a href="${pageContext.request.contextPath}/home?cateID=${c.category_id}">
                        ${c.category_name}
                    </a>

                    <c:if test="${not empty c.brands || not empty c.attributes}">
                        <div class="mega-menu-container">

                            <%-- THƯƠNG HIỆU --%>
                            <div class="mega-column col-brands">
                                <div class="mega-title">Thương hiệu</div>
                                <div class="grid-brands">
                                    <c:forEach items="${c.brands}" var="b">
                                        <a class="mega-item-link" href="${pageContext.request.contextPath}/home?brandId=${b.brand_id}&cateID=${c.category_id}">
                                            ${b.brand_name}
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>

                            <%-- NHU CẦU SỬ DỤNG --%>
                            <div class="mega-column col-attributes">
                                <div class="mega-title">Nhu cầu sử dụng</div>
                                <div class="grid-attributes">
                                    <c:forEach items="${c.attributes}" var="attr">
                                        <a class="mega-item-link" href="${pageContext.request.contextPath}/home?attributeId=${attr.attribute_id}&cateID=${c.category_id}">
                                            ${attr.attribute_name}
                                        </a>
                                    </c:forEach>
                                </div>
                            </div>

                        </div>
                    </c:if>
                </li>
            </c:forEach>

        </ul>
    </div>
</div>
</header>