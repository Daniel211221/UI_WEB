<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<style>
    /* ===== RESET & CHUNG ===== */
    .navbar, .category-bar, .user-dropdown-menu, .mega-menu-container, input, button {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif !important;
    }
    ul { list-style: none; margin: 0; padding: 0; }

    /* Nền trắng chuẩn Nike */
    .navbar {
        background-color: #ffffff !important;
        position: relative;
        z-index: 1050 !important; /* Đẩy navbar lên trên cùng để không bị danh mục đè */
        box-shadow: none !important;
        border-bottom: 1px solid #e5e5e5;
    }
    .category-bar {
        background-color: #ffffff !important;
        position: relative;
        z-index: 1000; /* Nằm dưới navbar */
        box-shadow: none !important;
    }

    /* KHUNG NỘI DUNG CHÍNH CỦA NAVBAR TRÊN */
    @media (min-width: 992px) {
        .header-custom-container {
            display: grid !important;
            grid-template-columns: 1.5fr 2fr 1.5fr;
            align-items: center;
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 15px;
        }
    }

    .category-custom-container {
        width: 100%; max-width: 1200px; margin: 0 auto;
        padding: 0 15px; display: flex; align-items: center; justify-content: center; position: relative;
    }

    /* ===== CHỮ VÀ ICON TRÊN HEADER (Màu Đen) ===== */
    .nav-icon-text, .category-root > a, .user-nav-trigger span, .user-nav-trigger i, .cart-link-custom i {
        font-size: 14px !important;
        color: #111111 !important;
        font-weight: 500;
        transition: all 0.2s;
    }

    /* ===== USER DROPDOWN ===== */
    .user-nav-dropdown { position: relative; display: inline-block; }

    /* Tạo cầu nối tàng hình lấp đầy khoảng trống để không rớt chuột */
    .user-nav-dropdown::after {
        content: "";
        position: absolute;
        top: 100%;
        left: 0;
        width: 100%;
        height: 15px;
        background-color: transparent;
    }

    .user-nav-trigger {
        display: flex; align-items: center; padding: 6px 12px; cursor: pointer; transition: 0.2s; text-decoration: none; border-radius: 8px;
    }
    .user-nav-trigger:hover, .cart-link-custom:hover {
        background-color: transparent !important;
        opacity: 0.6;
    }

    /* Khung icon tài khoản (Bỏ viền tròn) */
    .user-icon-circle {
        width: 30px; height: 30px;
        background-color: transparent !important;
        display: flex; align-items: center; justify-content: center;
        border: none;
    }
    .user-icon-circle i { color: #111111 !important; font-size: 1.4rem !important; }

    /* ===== MENU TÀI KHOẢN ===== */
    .user-dropdown-menu {
        display: none; position: absolute; top: 100%; right: 0; background: #ffffff !important;
        min-width: 220px; box-shadow: 0 8px 24px rgba(0,0,0,0.1); border-radius: 8px; overflow: hidden; z-index: 1200; border: 1px solid #e5e5e5;
    }
    .user-nav-dropdown:hover .user-dropdown-menu { display: block; }
    .dropdown-user-header { padding: 12px 15px; background: #f9f9f9; border-bottom: 1px solid #e5e5e5; }
    .dropdown-user-header span { font-size: 12px !important; color: #707072 !important; margin-right: 5px; }
    .dropdown-user-header strong { color: #111111 !important; font-size: 14px !important; }

    .user-dropdown-menu li a {
        display: flex; align-items: center; gap: 10px; padding: 10px 15px;
        color: #111111 !important; text-decoration: none; font-size: 14px !important; transition: all 0.2s;
    }
    .user-dropdown-menu li a i { color: #111111 !important; }
    .user-dropdown-menu li a:hover { background-color: #f5f5f5 !important; }
    .user-dropdown-menu li a.text-danger:hover { background-color: #fff1f1 !important; color: #d70018 !important; }

    /* CHỈNH SỬA Ô TÌM KIẾM (Xám nhạt) */
    .form-control.rounded-pill {
        font-size: 14px !important; height: 40px !important;
        background-color: #f5f5f5 !important; color: #111111 !important; border: none !important;
    }
    .form-control.rounded-pill:focus { background-color: #e5e5e5 !important; box-shadow: none !important; }
    .pe-5-custom { padding-right: 100px !important; }

    .search-btn-custom {
        display: flex; align-items: center; gap: 4px; font-size: 13px !important; height: 100%; padding: 0 15px; transition: all 0.2s ease-in-out;
    }
    .search-btn-custom i, .search-btn-custom span { color: #111111 !important; font-weight: 500; }
    .search-btn-custom:hover { opacity: 0.7; }

    /* ===== MENU DANH MỤC ===== */
    .category-menu { display: flex; justify-content: center; align-items: center; gap: 10px; width: auto; margin: 0; padding: 0; }
    .category-root { position: static !important; text-align: center; }

    /* HOVER GẠCH CHÂN NHƯ NIKE */
    .category-root > a {
        display: block; padding: 14px 16px; text-decoration: none; white-space: nowrap;
        font-size: 14px !important; font-weight: 500 !important; transition: all 0.2s ease; color: #111111 !important;
    }
    .category-root:hover > a {
        background-color: transparent !important;
        text-decoration: underline; text-underline-offset: 6px; text-decoration-thickness: 2px;
    }

    /* MEGA MENU */
    .mega-menu-container {
        display: none; position: absolute; top: 100%; left: 50%; transform: translateX(-50%);
        width: 650px; background: #ffffff !important; box-shadow: 0 8px 24px rgba(0, 0, 0, 0.08);
        border-radius: 8px; padding: 20px; z-index: 9999; border: 1px solid #e5e5e5; text-align: left;
    }
    .category-root:hover .mega-menu-container { display: flex !important; }
    .mega-column.col-brands { flex: 1.8; padding-right: 15px; border-right: 1px solid #ededed; }
    .mega-column.col-attributes { flex: 1; padding-left: 18px; }
    .mega-title { font-size: 14px !important; font-weight: bold !important; color: #111111 !important; margin-bottom: 12px; }
    .grid-brands, .grid-attributes { display: grid; grid-template-columns: repeat(2, 1fr); gap: 6px 8px; }
    .grid-brands { grid-template-columns: repeat(4, 1fr); }

    .mega-item-link {
        display: inline-block !important; padding: 4px 0 !important; color: #707072 !important;
        font-size: 13px !important; text-decoration: none !important; transition: color 0.15s;
    }
    .mega-item-link:hover { color: #111111 !important; }

    /* ===== NÚT GIỎ HÀNG ===== */
    .cart-link-custom { display: flex; align-items: center; gap: 8px; text-decoration: none; padding: 6px 12px; transition: 0.2s; }
    .cart-badge { background-color: #111111 !important; color: #ffffff !important; font-weight: bold; }

    @media (max-width: 991px) {
        .header-custom-container, .category-custom-container { flex-wrap: wrap; padding-top: 8px; padding-bottom: 8px; }
        .search-wrapper { order: 3; width: 100%; max-width: 100% !important; margin: 8px 0 0 0 !important; }
        .pe-5-custom { padding-right: 90px !important; }
        .nav-icon-text { display: none !important; }
        .category-bar { padding: 0; overflow-x: auto; -webkit-overflow-scrolling: touch; }
        .category-bar::-webkit-scrollbar { display: none; }
        .category-menu { justify-content: flex-start; padding: 0 15px; gap: 5px; }
        .mega-menu-container { display: none !important; }
        .user-nav-trigger span, .user-nav-trigger i.bi-chevron-down { display: none; }
    }
    @media (min-width: 992px) {
        .search-wrapper { width: 100% !important; max-width: 500px !important; margin: 0 auto !important; position: relative !important; }
        .header-custom-container .d-flex.gap-1 { justify-content: flex-end; }
    }
</style>

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script>
    function addToCartAsync(productId) {
        const eventId = (window.crypto && typeof window.crypto.randomUUID === 'function')
            ? window.crypto.randomUUID()
            : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
                const r = Math.random() * 16 | 0;
                return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
            });
        const url = '${pageContext.request.contextPath}/add-to-cart?id=' + encodeURIComponent(productId)
            + '&action=ajax&behavior_event_id=' + encodeURIComponent(eventId);
        fetch(url, { credentials: 'same-origin' })
            .then(response => {
                if (!response.ok) throw new Error('add-to-cart request failed: ' + response.status);
                const Toast = Swal.mixin({
                    toast: true, position: 'top-end', showConfirmButton: false, timer: 1500
                });
                Toast.fire({ icon: 'success', title: 'Đã thêm vào giỏ hàng!' });
                const cartBadge = document.querySelector('.cart-badge');
                if (cartBadge) cartBadge.innerText = (parseInt(cartBadge.innerText) || 0) + 1;
            })
            .catch(err => {
                console.warn('Đang chuyển sang fallback với cùng action ID:', err);
                // If the first request reached the server, the session action registry
                // will prevent a second quantity increment.
                const fallbackUrl = new URL(url, window.location.href);
                fallbackUrl.searchParams.delete('action');
                window.location.href = fallbackUrl.toString();
            });
    }
</script>

<nav class="navbar navbar-expand-lg py-2">
    <div class="header-custom-container">

        <a class="navbar-brand d-flex align-items-center m-0" href="${pageContext.request.contextPath}/home">
            <img src="${pageContext.request.contextPath}/images/Logo -2.png" alt="Technomous Logo" style="height: 38px; width: auto;">
        </a>

        <div class="search-wrapper">
            <form action="${pageContext.request.contextPath}/home" method="GET" class="d-flex position-relative m-0">
                <input type="text" name="txtSearch" value="${txtSearch}" class="form-control rounded-pill ps-4 pe-5-custom shadow-none" placeholder="Tìm kiếm...">
                <button type="submit" class="btn position-absolute end-0 top-50 translate-middle-y me-1 border-0 bg-transparent search-btn-custom">
                    <i class="bi bi-search"></i>
                </button>
            </form>
        </div>

        <div class="d-flex align-items-center gap-1 gap-md-2">
            <c:choose>
                <c:when test="${not empty sessionScope.acc}">
                    <div class="user-nav-dropdown">
                        <div class="user-nav-trigger gap-2">
                            <div class="user-icon-circle"><i class="bi bi-person"></i></div>
                            <span class="nav-icon-text">${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}</span>
                        </div>
                        <ul class="user-dropdown-menu">
                            <li class="dropdown-user-header">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div><span>Xin chào,</span><br><strong>${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}</strong></div>
                                    <c:choose>
                                        <c:when test="${sessionScope.acc.role_id == 1}"><span class="badge bg-dark text-white" style="font-size: 10px;">Admin</span></c:when>
                                        <c:when test="${sessionScope.acc.role_id == 2}"><span class="badge bg-secondary text-white" style="font-size: 10px;">Quản lý</span></c:when>
                                        <c:otherwise><span class="badge bg-light text-dark border" style="font-size: 10px;">Khách hàng</span></c:otherwise>
                                    </c:choose>
                                </div>
                            </li>
                            <c:if test="${sessionScope.acc.role_id == 1 || sessionScope.acc.role_id == 2}">
                                <li><a href="${pageContext.request.contextPath}/admin"><i class="bi bi-shield-lock"></i> Quản trị hệ thống</a></li>
                            </c:if>
                            <li><a href="${pageContext.request.contextPath}/account"><i class="bi bi-person-circle"></i> Thông tin tài khoản</a></li>
                            <li><a href="${pageContext.request.contextPath}/logout" class="text-danger"><i class="bi bi-box-arrow-right"></i> Đăng xuất</a></li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="user-nav-trigger gap-2">
                        <div class="user-icon-circle"><i class="bi bi-person"></i></div>
                        <span class="nav-icon-text">Đăng nhập</span>
                    </a>
                </c:otherwise>
            </c:choose>

            <a href="${pageContext.request.contextPath}/cart" class="cart-link-custom">
                <div class="position-relative d-flex align-items-center justify-content-center" style="font-size: 1.4rem; width: 34px; height: 34px;">
                    <i class="bi bi-bag"></i>
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill cart-badge" style="font-size: 0.65rem; padding: 3px 6px;">${not empty sessionScope.cartSize ? sessionScope.cartSize : 0}</span>
                </div>
            </a>
        </div>
    </div>
</nav>

<div class="category-bar">
    <div class="category-custom-container">
        <ul class="category-menu">
            <c:forEach items="${sessionScope.listC}" var="c">
                <li class="category-root">
                    <a href="${pageContext.request.contextPath}/home?cateID=${c.category_id}">${c.category_name}</a>
                    <c:if test="${not empty c.brands || not empty c.attributes}">
                        <div class="mega-menu-container">
                            <div class="mega-column col-brands">
                                <div class="mega-title">Thương hiệu</div>
                                <div class="grid-brands">
                                    <c:forEach items="${c.brands}" var="b">
                                        <a class="mega-item-link" href="${pageContext.request.contextPath}/home?brandId=${b.brand_id}&cateID=${c.category_id}">${b.brand_name}</a>
                                    </c:forEach>
                                </div>
                            </div>
                            <div class="mega-column col-attributes">
                                <div class="mega-title">Nhu cầu sử dụng</div>
                                <div class="grid-attributes">
                                    <c:forEach items="${c.attributes}" var="attr">
                                        <a class="mega-item-link" href="${pageContext.request.contextPath}/home?attributeId=${attr.attribute_id}&cateID=${c.category_id}">${attr.attribute_name}</a>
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