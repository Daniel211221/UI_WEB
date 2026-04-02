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
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root { --main-blue: #2196F3; }
        .btn-checkout { background-color: var(--main-blue); color: white; border: none; }
        .btn-checkout:hover { background-color: #1976D2; color: white; }
        .text-blue { color: var(--main-blue); }

        /* Tối ưu ô lựa chọn thanh toán để click được toàn diện tích */
        .payment-option {
            transition: all 0.2s ease;
            cursor: pointer;
            padding: 0 !important; /* Xóa padding của div để label phủ kín */
            overflow: hidden;
        }

        .payment-option label {
            display: block;
            padding: 1rem; /* Tạo khoảng cách bên trong label */
            width: 100%;
            cursor: pointer;
            margin: 0;
        }

        .payment-option:hover {
            border-color: var(--main-blue) !important;
            background-color: #f8f9fa;
        }

        /* Hiệu ứng khi radio được chọn (Tùy chọn thêm để đẹp hơn) */
        .payment-option:has(input:checked) {
            border-color: var(--main-blue) !important;
            background-color: #e3f2fd;
        }
    </style>
</head>
<body class="bg-light">

<jsp:include page="header.jsp"></jsp:include>

<div class="container mt-5 mb-5">
    <h2 class="mb-4"><i class="bi bi-credit-card text-blue"></i> Thanh toán đơn hàng</h2>

    <c:choose>
        <c:when test="${empty sessionScope.acc}">
            <div class="alert alert-warning text-center shadow-sm p-5">
                <h4><i class="bi bi-exclamation-triangle"></i> Bạn chưa đăng nhập!</h4>
                <a href="login.jsp" class="btn btn-checkout mt-3 px-4 shadow-sm">Đến trang Đăng nhập</a>
            </div>
        </c:when>

        <c:otherwise>
            <div class="row">
                <div class="col-md-7">
                    <div class="card shadow-sm p-4 mb-4 border-0">
                        <h4 class="mb-3 text-blue">Thông tin giao hàng</h4>
                        <hr>
                        <form id="checkoutForm" action="checkout" method="post">
                            <div class="mb-3">
                                <label class="form-label fw-bold">Người đặt hàng:</label>
                                <input type="text" class="form-control bg-light" value="${sessionScope.acc.fullname}" readonly>
                            </div>

                            <div class="mb-4">
                                <label class="form-label">Địa chỉ nhận hàng chi tiết *</label>
                                <textarea class="form-control" name="address" id="address" rows="3"
                                          placeholder="Số nhà, tên đường, phường/xã..." required>${sessionScope.acc.address}</textarea>
                            </div>

                            <h4 class="mb-3 mt-4 text-blue">Phương thức thanh toán</h4>
                            <hr>

                            <div class="mb-3 border rounded shadow-sm payment-option">
                                <label for="cod">
                                    <input class="form-check-input" type="radio" name="payment_method" id="cod" value="Tiền mặt" checked>
                                    <span class="fw-bold ms-2">
                                        <i class="bi bi-cash-coin text-success"></i> Thanh toán khi nhận hàng (COD)
                                    </span>
                                </label>
                            </div>

                            <div class="mb-4 border rounded shadow-sm payment-option">
                                <label for="banking">
                                    <input class="form-check-input" type="radio" name="payment_method" id="banking" value="Chuyển khoản">
                                    <span class="fw-bold ms-2">
                                        <i class="bi bi-bank text-primary"></i> Chuyển khoản ngân hàng
                                    </span>
                                </label>
                            </div>

                            <button type="button" onclick="handleCheckout()" class="btn btn-checkout btn-lg w-100 fw-bold shadow-sm mt-3">
                                <i class="bi bi-check-circle"></i> XÁC NHẬN ĐẶT HÀNG
                            </button>
                        </form>
                    </div>
                </div>

                <div class="col-md-5">
                    <div class="card shadow-sm p-4 sticky-top border-0" style="top: 20px;">
                        <h4 class="mb-3 text-blue">Đơn hàng của bạn</h4>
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

<script>
function handleCheckout() {
    const address = document.getElementById('address').value;

    if (!address.trim()) {
        Swal.fire({
            icon: 'warning',
            title: 'Thiếu thông tin',
            text: 'Vui lòng nhập địa chỉ giao hàng!',
            confirmButtonColor: '#2196F3'
        });
        return;
    }

    // Hiển thị thông báo thành công với dấu tích xanh
    Swal.fire({
        title: 'Đặt hàng thành công!',
        text: 'Hệ thống đang xử lý và gửi hóa đơn vào email của bạn.',
        imageUrl: 'https://cdn-icons-png.flaticon.com/512/5610/5610944.png',
        imageWidth: 80,
        imageHeight: 80,
        showConfirmButton: false,
        timer: 2500,
        timerProgressBar: true
    }).then(() => {
        document.getElementById('checkoutForm').submit();
    });
}
</script>

</body>
</html>