<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh toán - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root { --main-blue: #2196F3; }
        .text-blue { color: var(--main-blue); }
        .btn-checkout { background-color: var(--main-blue); color: white; border: none; padding: 12px; font-weight: bold; width: 100%; border-radius: 8px; }
        .payment-option { border: 2px solid #eee; border-radius: 8px; padding: 15px; cursor: pointer; margin-bottom: 10px; }
        .payment-option:has(input:checked) { border-color: var(--main-blue); background-color: #f0f8ff; }
    </style>
</head>
<body class="bg-light">

<jsp:include page="layout/header.jsp"></jsp:include>

<div class="container mt-5 mb-5">
    <h2 class="mb-4 text-blue fw-bold"><i class="bi bi-bag-check"></i> Xác nhận đơn hàng</h2>

    <c:choose>
        <c:when test="${empty checkoutItems}">
            <div class="alert alert-info p-5 text-center shadow-sm">
                <h4>Giỏ hàng thanh toán đang trống</h4>
                <a href="cart" class="btn btn-primary mt-3">Quay lại giỏ hàng</a>
            </div>
        </c:when>

        <c:otherwise>
            <div class="row">
                <div class="col-md-7">
                    <div class="card p-4 shadow-sm border-0">
                        <form id="checkoutForm" action="checkout" method="post">
                                <%-- THÊM DÒNG NÀY ĐỂ ĐÁNH DẤU LƯỢT XÁC NHẬN MUA --%>
                            <input type="hidden" name="action_type" value="confirm_order">

                                <%-- Giữ danh sách ID sản phẩm được chọn --%>
                            <c:forEach items="${selectedIds}" var="id">
                                <input type="hidden" name="selectedIds" value="${id}">
                            </c:forEach>

                            <h4 class="mb-4 text-blue fw-bold">1. Thông tin giao hàng</h4>
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="fw-bold">Họ và tên người nhận *</label>
                                    <%-- FIX LỖI Ở ĐÂY: Thay acc.user thành acc.fullname hoặc acc.username --%>
                                    <input type="text" class="form-control" name="fullname" id="fullname"
                                           value="<c:out value='${not empty fullname ? fullname : sessionScope.acc.fullname}'/>" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="fw-bold">Số điện thoại *</label>
                                    <input type="text" class="form-control" name="phone" id="phone"
                                           value="<c:out value='${not empty phone ? phone : sessionScope.acc.phone}'/>" required>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label class="fw-bold">Địa chỉ nhận hàng chi tiết *</label>
                                <textarea class="form-control" name="address" id="address" rows="3" required><c:out value='${not empty address ? address : sessionScope.acc.address}'/></textarea>
                            </div>

                            <h4 class="mt-4 mb-3 text-blue fw-bold">2. Phương thức thanh toán</h4>
                            <div class="payment-option">
                                <label class="w-100 m-0 cursor-pointer">
                                    <input type="radio" name="payment_method" value="Tiền mặt" checked> Thanh toán khi nhận hàng (COD)
                                </label>
                            </div>
                            <div class="payment-option">
                                <label class="w-100 m-0 cursor-pointer">
                                    <input type="radio" name="payment_method" value="Chuyển khoản"> Chuyển khoản VietQR
                                </label>
                            </div>

                            <button type="button" onclick="handleCheckout()" class="btn btn-checkout mt-4">XÁC NHẬN ĐẶT HÀNG</button>
                        </form>
                    </div>
                </div>

                <div class="col-md-5">
                    <div class="card p-4 shadow-sm border-0 sticky-top" style="top: 115px; z-index: 100;">
                        <h4 class="text-blue fw-bold">Tóm tắt đơn hàng</h4>
                        <hr>
                        <c:forEach items="${checkoutItems}" var="i">
                            <div class="d-flex justify-content-between mb-2">
                                <span>${i.product.product_name} (x${i.quantity})</span>
                                <span class="fw-bold">
                                    <%-- SỬA TẠI ĐÂY: Tính giá đã giảm --%>
                                    <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number"/>đ
                                </span>
                            </div>
                        </c:forEach>
                        <hr>
                        <div class="d-flex justify-content-between">
                            <span class="fs-5 fw-bold">Tổng cộng:</span>
                            <span class="fs-4 fw-bold text-danger"><fmt:formatNumber value="${totalMoneyToPay}" type="number"/>đ</span>
                        </div>
                    </div>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    function handleCheckout() {
        const name = document.getElementById('fullname').value.trim();
        const phone = document.getElementById('phone').value.trim();
        const addr = document.getElementById('address').value.trim();

        if (!name || !phone || !addr) {
            Swal.fire('Thông báo', 'Vui lòng nhập đầy đủ thông tin giao hàng!', 'warning');
            return;
        }

        const method = document.querySelector('input[name="payment_method"]:checked').value;


        const total = Math.round(parseFloat("${totalMoneyToPay}"));

        if (method === "Chuyển khoản") {
            // VietQR cần tham số amount là con số thuần (không có dấu chấm, không có chữ 'đ')
            const qrUrl = "https://img.vietqr.io/image/970436-1042191108-qr_only.png?amount="
                          + total
                          + "&addInfo=THANHTOAN"
                          + "&accountName=DANG%20DINH%20GIA%20BAO";

            Swal.fire({
                title: 'Quét mã VietQR',
                html: '<img src="' + qrUrl + '" style="width:250px;"><br>'
                    + '<p class="mt-2">Số tiền cần thanh toán: <b class="text-danger">'
                    + Number(total).toLocaleString('vi-VN') + 'đ</b></p>', // Hiển thị định dạng tiền Việt cho người dùng dễ nhìn
                showCancelButton: true,
                confirmButtonText: 'Tôi đã chuyển khoản'
            }).then((result) => {
                if (result.isConfirmed) {
                    submitForm();
                }
            });
        } else {
            submitForm();
        }
    }

    function submitForm() {
        Swal.fire({ title: 'Đang xử lý...', didOpen: () => Swal.showLoading() });
        document.getElementById('checkoutForm').submit();
    }
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>