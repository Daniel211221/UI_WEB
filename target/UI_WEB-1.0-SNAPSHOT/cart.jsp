<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<%-- Nhúng Header vào để giữ thanh menu điều hướng --%>
<jsp:include page="header.jsp" />

<div class="container mt-5 mb-5">
    <h2 class="mb-4"><i class="bi bi-cart3"></i> Giỏ hàng của bạn</h2>

    <c:set var="cart" value="${sessionScope.cart}" />

    <%-- KIỂM TRA: NẾU GIỎ HÀNG TRỐNG --%>
    <c:choose>
        <c:when test="${empty cart or empty cart.items}">
            <div class="text-center bg-white p-5 rounded shadow-sm">
                <i class="bi bi-cart-x text-muted" style="font-size: 5rem;"></i>
                <h4 class="mt-3 text-muted">Giỏ hàng của bạn đang trống</h4>
                <p>Hãy tìm kiếm thêm các sản phẩm công nghệ tuyệt vời nhé!</p>
                <a href="home" class="btn btn-primary mt-3 px-4 py-2">Tiếp tục mua sắm</a>
            </div>
        </c:when>

        <%-- NẾU GIỎ HÀNG CÓ ĐỒ --%>
        <c:otherwise>
            <div class="row">
                <div class="col-md-8">
                    <div class="card shadow-sm p-3 mb-4">
                        <table class="table align-middle">
                            <thead>
                            <tr>
                                <th>Sản phẩm</th>
                                <th>Giá</th>
                                <th class="text-center">Số lượng</th>
                                <th>Tổng</th>
                                <th></th>
                            </tr>
                            </thead>
                            <tbody>
                                <%-- VÒNG LẶP: In ra từng món đồ trong giỏ --%>
                            <c:forEach items="${cart.items}" var="i">
                                <tr>
                                    <td style="width: 40%;">
                                        <div class="d-flex align-items-center">
                                            <img src="${i.product.image_url}" class="rounded me-3 shadow-sm" style="width: 60px; height: 60px; object-fit: cover;">
                                            <strong class="text-dark">${i.product.product_name}</strong>
                                        </div>
                                    </td>
                                    <td>
                                        <fmt:formatNumber value="${i.price}" type="number" />đ
                                    </td>
                                    <td>
                                            <%-- Nút Tăng/Giảm số lượng (Đã gắn sẵn link chờ xử lý) --%>
                                        <div class="d-flex justify-content-center align-items-center">
                                            <a href="process-cart?id=${i.product.product_id}&num=-1" class="btn btn-sm btn-outline-secondary px-2">-</a>
                                            <input type="text" value="${i.quantity}" class="form-control form-control-sm text-center mx-1 fw-bold" style="width: 50px;" readonly>
                                            <a href="process-cart?id=${i.product.product_id}&num=1" class="btn btn-sm btn-outline-secondary px-2">+</a>
                                        </div>
                                    </td>
                                    <td class="fw-bold text-danger">
                                        <fmt:formatNumber value="${i.price * i.quantity}" type="number" />đ
                                    </td>
                                    <td>
                                            <%-- Nút Xóa khỏi giỏ hàng --%>
                                        <form action="process-cart" method="post" class="m-0">
                                            <input type="hidden" name="id" value="${i.product.product_id}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                    <a href="home" class="btn btn-link text-decoration-none fw-bold"><i class="bi bi-arrow-left"></i> Tiếp tục mua sắm</a>
                </div>

                    <%-- PHẦN TỔNG TIỀN BÊN PHẢI --%>
                <div class="col-md-4">
                    <div class="card shadow-sm p-4 sticky-top" style="top: 20px;">
                        <h4>Tóm tắt đơn hàng</h4>
                        <hr>
                        <div class="d-flex justify-content-between mb-2">
                            <span>Tạm tính:</span>
                            <span><fmt:formatNumber value="${cart.totalMoney}" type="number"/>đ</span>
                        </div>
                        <div class="d-flex justify-content-between mb-3">
                            <span>Phí vận chuyển:</span>
                            <span class="text-success fw-bold">Miễn phí</span>
                        </div>
                        <hr>
                        <div class="d-flex justify-content-between mb-4">
                            <span class="fw-bold fs-5">Tổng cộng:</span>
                            <span class="fw-bold text-danger fs-3"><fmt:formatNumber value="${cart.totalMoney}" type="number"/>đ</span>
                        </div>
                        <a href="checkout.jsp" class="btn btn-primary btn-lg w-100 fw-bold shadow-sm">THANH TOÁN NGAY</a>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

</div>

</body>
</html>