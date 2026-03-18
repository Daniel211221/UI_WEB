<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand fw-bold d-flex align-items-center" href="home">
            <img src="images/logo.png" alt="Technomous Logo" style="height: 70px; width: 130px; border-radius: 15px; " class="me-2">
        </a>

        <div class="ms-auto d-flex align-items-center">

            <%-- NÚT ĐĂNG NHẬP --%>
            <c:choose>
                <%-- ĐÃ ĐĂNG NHẬP --%>
                <c:when test="${not empty sessionScope.acc}">
                    <span class="me-3 fw-bold text-light">👋 Chào, ${sessionScope.acc.user_name}</span>
                    <a href="logout" class="btn btn-outline-danger btn-sm me-2">Đăng xuất</a>
                </c:when>

                <%-- NẾU CHƯA ĐĂNG NHẬP --%>
                <c:otherwise>
                    <a href="login.jsp" class="btn btn-outline-light me-2">Đăng nhập/Đăng ký</a>
                </c:otherwise>
            </c:choose>
                <%-- Nút giỏ hàng sẽ tự động đếm số lượng mặt hàng --%>
                <a href="cart.jsp" class="btn btn-primary position-relative me-3">
                    🛒 Giỏ hàng
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger">
                        ${not empty sessionScope.cartSize ? sessionScope.cartSize : 0}
                    </span>
                </a>
        </div>
    </div>
</nav>