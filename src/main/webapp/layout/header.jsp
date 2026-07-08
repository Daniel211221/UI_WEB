<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<style>
    /* ===== RESET & CHUNG ===== */

    .navbar-blue {
        background-color: #007bff; /* Bootstrap primary blue */
    }

    ul { list-style: none; margin: 0; padding: 0; }

    /* ===== DANH MỤC 3 CẤP (BẢN FIX HOVER & BÁM ĐỈNH) ===== */
    .header-category-dropdown {
        position: relative;
        z-index: 1100;
        padding-bottom: 15px;
        margin-bottom: -15px;
    }

    .category-btn {
        color: white; padding: 8px 12px; cursor: pointer;
        font-weight: 500; font-size: 0.95rem; display: flex; align-items: center; gap: 5px; transition: 0.3s;
    }
    .category-btn:hover { color: #ffc107; }

    .category-list-wrapper {
        display: none;
        position: absolute;
        top: 100%;
        left: 0;
        width: 240px;
        background: #fff;
        border: 1px solid #ddd;
        box-shadow: 0 8px 20px rgba(0,0,0,0.15);
        height: 330px;
        margin-top: -5px;
    }

    .header-category-dropdown:hover .category-list-wrapper {
        display: block;
    }

    .category-item {
        position: static !important;
        border-bottom: 1px solid #f1f1f1;
    }

    .category-item > a, .mega-menu li a, .sub-mega-menu li a {
        height: 36px; padding: 0 15px; display: flex; align-items: center;
        justify-content: space-between; font-size: 0.85rem; color: #333;
        text-decoration: none; transition: 0.2s;
    }

    .category-item:hover > a, .mega-menu li:hover > a, .sub-mega-menu li:hover > a {
        background: #fff1f1; color: #d70018;
    }

    .mega-menu {
        display: none;
        position: absolute;
        top: 0px !important;
        left: 100%;
        width: 240px;
        height: 330px;
        background: white;
        border: 1px solid #ddd;
        border-left: none;
        z-index: 1000;
    }
    .category-item:hover > .mega-menu { display: block; }

    .mega-menu li { position: static !important; }

    .sub-mega-menu {
        display: none;
        position: absolute;
        top: 0px !important;
        left: 100%;
        width: 400px;
        height: 330px;
        background: white;
        border: 1px solid #ddd;
        border-left: none;
        z-index: 1001;
        grid-template-columns: repeat(2, 1fr);
        align-content: start;
    }
    .mega-menu li:hover > .sub-mega-menu { display: grid; }

    /* ===== USER DROPDOWN ===== */
    .user-nav-dropdown { position: relative; display: inline-block; }
    .user-nav-trigger {
        display: flex; align-items: center; color: white; padding: 5px;
        cursor: pointer; transition: 0.3s;
    }
    .user-icon-circle {
        width: 38px; height: 38px; background-color: #495057; border-radius: 50%;
        display: flex; align-items: center; justify-content: center;
        font-size: 1.3rem; border: 2px solid rgba(255, 255, 255, 0.2);
    }
    .user-dropdown-menu {
        display: none; position: absolute; top: 100%; right: 0; background: white;
        min-width: 220px; box-shadow: 0 8px 20px rgba(0,0,0,0.15); border-radius: 8px;
        overflow: hidden; z-index: 1200;
    }
    .user-nav-dropdown:hover .user-dropdown-menu { display: block; }
    .dropdown-user-header { padding: 15px; background: #f8f9fa; border-bottom: 1px solid #eee; }
    .dropdown-user-header span { display: inline; font-size: 0.8rem; color: #6c757d; margin-right: 5px; }
    .dropdown-user-header strong { font-size: 0.95rem; color: #212529; }

    .user-dropdown-menu li a {
        display: flex; align-items: center; gap: 10px; padding: 10px 15px;
        color: #333; text-decoration: none; font-size: 0.9rem;
    }
    .user-dropdown-menu li a:hover { background-color: #fff1f1; color: #d70018; }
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

<nav class="navbar navbar-expand-lg navbar-blue bg-blue py-2">
    <div class="container">
        <a class="navbar-brand fw-bold d-flex align-items-center" href="${pageContext.request.contextPath}/home">
            <img src="${pageContext.request.contextPath}/images/logo-1.png"
                 alt="Technomous Logo"
                 style="
                    height: 46px;
                    width: auto;
                    transform: scale(1.3);
                    transform-origin: left center;
                    border-radius: 4px;
                    background-color: #fff;
                 "
                 class="me-2">
        </a>

        <div class="header-category-dropdown me-3">
            <div class="category-btn">
                <i class="bi bi-list fs-4"></i> <span>Danh mục</span>
            </div>

            <div class="category-list-wrapper">
                <ul>
                    <c:forEach items="${listC}" var="c">
                        <li class="category-item">
                            <a href="${pageContext.request.contextPath}/home?cateID=${c.category_id}">
                                ${c.category_name}
                                <c:if test="${not empty c.subCategories}">
                                    <i class="bi bi-chevron-right small"></i>
                                </c:if>
                            </a>

                            <c:if test="${not empty c.subCategories}">
                                <div class="mega-menu">
                                    <ul>
                                        <c:forEach items="${c.subCategories}" var="child">
                                            <li>
                                                <a href="${pageContext.request.contextPath}/home?cateID=${child.category_id}">
                                                    ${child.category_name}
                                                    <c:if test="${not empty child.subCategories}">
                                                        <i class="bi bi-chevron-right extra-small"></i>
                                                    </c:if>
                                                </a>

                                                <c:if test="${not empty child.subCategories}">
                                                    <ul class="sub-mega-menu">
                                                        <c:forEach items="${child.subCategories}" var="g">
                                                            <li>
                                                                <a href="${pageContext.request.contextPath}/home?cateID=${g.category_id}">
                                                                    ${g.category_name}
                                                                </a>
                                                            </li>
                                                        </c:forEach>
                                                    </ul>
                                                </c:if>
                                            </li>
                                        </c:forEach>
                                    </ul>
                                </div>
                            </c:if>
                        </li>
                    </c:forEach>
                </ul>
            </div>
        </div>

        <div class="flex-grow-1 mx-2">
            <form action="${pageContext.request.contextPath}/home" method="GET" class="d-flex position-relative">
                <input type="text" name="txtSearch" value="${txtSearch}"  class="form-control rounded-pill ps-4 shadow-none" placeholder="Bạn tìm gì hôm nay..." style="height: 40px;">
                <button type="submit" class="btn position-absolute end-0 top-50 translate-middle-y me-2 text-danger border-0">
                    <i class="bi bi-search"></i>
                </button>
            </form>
        </div>

        <div class="ms-auto d-flex align-items-center">
            <c:choose>
                <c:when test="${not empty sessionScope.acc}">
                    <div class="user-nav-dropdown me-3">
                        <div class="user-nav-trigger d-flex align-items-center">
                            <i class="bi bi-person-circle fs-5 me-2 text-warning"></i>
                            <span class="fw-bold">
                                ${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}
                            </span>
                            <i class="bi bi-chevron-down small ms-1 opacity-75"></i>
                        </div>

                        <ul class="user-dropdown-menu">
                            <li class="dropdown-user-header">
                                <span>Xin chào,</span>
                                <strong>${not empty sessionScope.acc.fullname ? sessionScope.acc.fullname : sessionScope.acc.username}</strong>
                            </li>
                            <c:if test="${sessionScope.acc.role_id == 1}">
                                <li><a href="${pageContext.request.contextPath}/admin"><i class="bi bi-shield-lock"></i> Quản trị hệ thống</a></li>
                            </c:if>
                            <li><a href="${pageContext.request.contextPath}/account"><i class="bi bi-person-circle"></i> Thông tin tài khoản</a></li>
                            <li><a href="${pageContext.request.contextPath}/logout" class="text-danger"><i class="bi bi-box-arrow-right"></i> Đăng xuất</a></li>
                        </ul>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="user-nav-trigger me-3 text-decoration-none">
                        <div class="user-icon-circle">
                            <i class="bi bi-person text-warning"></i>
                        </div>
                    </a>
                </c:otherwise>
            </c:choose>

            <a href="${pageContext.request.contextPath}/cart.jsp" class="btn btn-primary btn-sm position-relative ms-1">
                <i class="bi bi-cart3"></i>
                <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger cart-badge">
                    ${not empty sessionScope.cartSize ? sessionScope.cartSize : 0}
                </span>
            </a>
        </div>
    </div>
</nav>