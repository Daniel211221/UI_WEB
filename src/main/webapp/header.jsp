<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark py-3">
    <div class="container">
        <%-- 1. LOGO --%>
        <a class="navbar-brand fw-bold d-flex align-items-center" href="home">
            <img src="images/logo.png" alt="Technomous Logo" style="height: 60px; width: auto; border-radius: 10px;" class="me-2">
        </a>

        <%-- 2. THANH TÌM KIẾM --%>
        <div class="flex-grow-1 mx-lg-5 mx-2">
            <form action="search" method="GET" class="d-flex position-relative">
                <input type="text"
                       name="txtSearch"
                       value="${param.txtSearch}"
                       class="form-control rounded-pill ps-4 pe-5 shadow-none border-0"
                       placeholder="Tìm kiếm sản phẩm, thương hiệu..."
                       style="height: 45px;">

                <button type="submit"
                        class="btn position-absolute end-0 top-50 translate-middle-y me-2 text-danger"
                        style="background: transparent; border: none; z-index: 5;">
                    <i class="bi bi-search fs-5"></i>
                </button>
            </form>
        </div>

        <%-- 3. CỤM ĐĂNG NHẬP & GIỎ HÀNG --%>
        <div class="ms-auto d-flex align-items-center">

            <%-- NÚT ĐĂNG NHẬP --%>
            <c:choose>
                <%-- ĐÃ ĐĂNG NHẬP --%>
                <c:when test="${not empty sessionScope.acc}">
                    <span class="me-3 fw-bold text-light d-none d-md-inline">👋 Chào, ${sessionScope.acc.username}</span>

                    <c:if test="${sessionScope.acc.role_id == 1}">
                        <a href="admin" class="btn btn-warning btn-sm me-2 fw-bold">
                            <i class="bi bi-shield-lock-fill"></i> Admin
                        </a>
                    </c:if>

                    <a href="logout" class="btn btn-outline-danger btn-sm me-2">Đăng xuất</a>
                </c:when>

                <%-- NẾU CHƯA ĐĂNG NHẬP --%>
                <c:otherwise>
                    <a href="login.jsp" class="btn btn-outline-light btn-sm me-2">Đăng nhập</a>
                </c:otherwise>
            </c:choose>

            <%-- NÚT GIỎ HÀNG --%>
            <a href="cart.jsp" class="btn btn-primary btn-sm position-relative ms-2">
                <i class="bi bi-cart3"></i>
                <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger">
                    ${not empty sessionScope.cartSize ? sessionScope.cartSize : 0}
                </span>
            </a>
        </div>
    </div>
</nav>