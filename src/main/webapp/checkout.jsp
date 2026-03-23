<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh toán - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<jsp:include page="header.jsp" />

<div class="container mt-5 mb-5">
    <h2 class="mb-4"><i class="bi bi-credit-card"></i> Thanh toán đơn hàng</h2>

    <%-- BƯỚC 1: KIỂM TRA ĐĂNG NHẬP --%>
    <c:choose>
        <%-- Nếu chưa đăng nhập -> Bắt đi đăng nhập --%>
        <c:when test="${empty sessionScope.acc}">
            <div class="alert alert-warning text-center shadow-sm p-5">
                <h4><i class="bi bi-exclamation-triangle"></i> Bạn chưa đăng nhập!</h4>
                <p>Vui lòng đăng nhập để tiến hành đặt hàng và lưu lịch sử mua sắm của bạn.</p>
                <a href="login.jsp" class="btn btn-primary mt-3 px-4">Đến trang Đăng nhập</a>
            </div>
        </c:when>

        <%-- BƯỚC 2: NẾU ĐÃ ĐĂNG NHẬP -> HIỂN THỊ FORM THANH TOÁN --%>
        <c:otherwise>
            <div class="row">
                    <%-- CỘT TRÁI: FORM ĐIỀN THÔNG TIN (Gửi về CheckoutServlet) --%>
                <div class="col-md-7">
                    <div class="card shadow-sm p-4 mb-4">
                        <h4 class="mb-3">Thông tin giao hàng</h4>
                        <hr>

                        <form action="checkout" method="post">
                                <%-- Thông tin người đặt (Chỉ đọc, lấy từ Session) --%>
                            <div class="mb-3">
                                <label class="form-label fw-bold">Người đặt hàng:</label>
                                <input type="text" class="form-control bg-light" value="${sessionScope.acc.username}" readonly>
                            </div>

                                <%-- Địa chỉ giao hàng --%>
                            <div class="mb-4">
                                <label class="form-label fw-bold">Địa chỉ nhận hàng chi tiết <span class="text-danger">*</span></label>
                                <textarea name="address" class="form-control" rows="3" placeholder="Ví dụ: Số 123, Đường ABC, Quận XYZ, TP.HCM" required></textarea>
                            </div>

                            <h4 class="mb-3 mt-4">Phương thức thanh toán</h4>
                            <hr>

                                <%-- Nút Radio chọn Phương thức thanh toán --%>
                            <div class="form-check mb-3 p-3 border rounded">
                                <input class="form-check-input ms-1" type="radio" name="payment_method" id="cod" value="Tiền mặt" checked>
                                <label class="form-check-label fw-bold ms-2" for="cod">
                                    <i class="bi bi-cash-coin text-success"></i> Thanh toán khi nhận hàng (COD)
                                </label>
                            </div>
                            <div class="form-check mb-4 p-3 border rounded">
                                <input class="form-check-input ms-1" type="radio" name="payment_method" id="banking" value="Chuyển khoản">
                                <label class="form-check-label fw-bold ms-2" for="banking">
                                    <i class="bi bi-bank text-primary"></i> Chuyển khoản ngân hàng
                                </label>
                            </div>

                            <button type="submit" class="btn btn-success btn-lg w-100 fw-bold shadow-sm">
                                <i class="bi bi-check-circle"></i> XÁC NHẬN ĐẶT HÀNG
                            </button>
                        </form>
                    </div>
                </div>

                    <%-- CỘT PHẢI: TÓM TẮT LẠI GIỎ HÀNG (Cho khách nhìn lại lần cuối) --%>
                <div class="col-md-5">
                    <div class="card shadow-sm p-4 sticky-top" style="top: 20px;">
                        <h4 class="mb-3">Đơn hàng của bạn</h4>
                        <hr>

                        <c:set var="cart" value="${sessionScope.cart}" />

                        <div class="table-responsive">
                            <table class="table table-borderless">
                                <tbody>
                                <c:forEach items="${cart.items}" var="i">
                                    <tr class="border-bottom">
                                        <td>
                                            <strong class="text-dark">${i.product.product_name}</strong><br>
                                            <small class="text-muted">SL: ${i.quantity}</small>
                                        </td>
                                        <td class="text-end fw-bold">
                                            <fmt:formatNumber value="${i.price * i.quantity}" type="number" />đ
                                        </td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>

                        <div class="d-flex justify-content-between mt-3 mb-2">
                            <span class="fs-5">Tổng tiền:</span>
                            <span class="fw-bold text-danger fs-3"><fmt:formatNumber value="${cart.totalMoney}" type="number"/>đ</span>
                        </div>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

</body>
</html>