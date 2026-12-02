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
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root {
            --brand-color: #111111;
            --bg-color: #f5f5f7;
            --border-color: #e5e5e5;
            --text-muted: #6e6e73;
        }

        body {
            background-color: var(--bg-color);
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            color: var(--brand-color);
        }

        .checkout-header-title {
            font-size: 28px;
            font-weight: 700;
            letter-spacing: -0.5px;
            margin-bottom: 30px;
        }

        /* --- CARDS --- */
        .section-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 32px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.03);
            border: 1px solid rgba(0,0,0,0.05);
            margin-bottom: 24px;
        }

        .summary-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 32px;
            border: 1px solid var(--border-color);
            position: sticky;
            top: 24px;
        }

        .section-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* --- FORMS --- */
        .form-label {
            font-size: 14px;
            font-weight: 500;
            color: var(--text-muted);
            margin-bottom: 6px;
        }
        .form-control {
            border-radius: 8px;
            padding: 12px 16px;
            border: 1px solid var(--border-color);
            font-size: 15px;
            transition: all 0.2s;
            box-shadow: none !important;
        }
        .form-control:focus {
            border-color: var(--brand-color);
            background-color: #fff;
        }

        /* --- PAYMENT OPTIONS --- */
        .payment-option {
            border: 1px solid var(--border-color);
            border-radius: 12px;
            padding: 16px 20px;
            cursor: pointer;
            margin-bottom: 12px;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            gap: 12px;
            background: #fff;
        }
        .payment-option:hover {
            border-color: #999;
        }
        .payment-option:has(input:checked) {
            border-color: var(--brand-color);
            background-color: #fafafa;
            box-shadow: 0 0 0 1px var(--brand-color);
        }
        .payment-option input[type="radio"] {
            width: 18px;
            height: 18px;
            accent-color: var(--brand-color);
            margin: 0;
            cursor: pointer;
        }
        .payment-icon {
            font-size: 24px;
            color: var(--brand-color);
            display: flex;
            align-items: center;
        }

        /* --- BUTTONS --- */
        .btn-checkout {
            background-color: var(--brand-color);
            color: white;
            border: none;
            padding: 16px;
            font-weight: 600;
            font-size: 16px;
            width: 100%;
            border-radius: 30px;
            transition: all 0.2s;
            margin-top: 10px;
        }
        .btn-checkout:hover {
            background-color: #333;
            color: white;
            transform: translateY(-1px);
        }
        .btn-checkout:active {
            transform: scale(0.98);
        }

        /* --- SUMMARY ITEMS --- */
        .summary-item {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            padding: 12px 0;
            border-bottom: 1px dashed var(--border-color);
            font-size: 15px;
        }
        .summary-item:last-child {
            border-bottom: none;
        }
        .summary-item-name {
            color: var(--text-muted);
            padding-right: 16px;
            line-height: 1.4;
        }

        .empty-cart-box {
            background: #fff;
            border-radius: 16px;
            padding: 60px 20px;
            text-align: center;
            border: 1px solid var(--border-color);
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp"></jsp:include>

<div class="container mt-4 mb-5" style="max-width: 1140px;">

    <c:choose>
        <c:when test="${empty checkoutItems}">
            <div class="empty-cart-box shadow-sm mt-5">
                <i class="bi bi-cart-x text-muted" style="font-size: 64px;"></i>
                <h4 class="mt-4 fw-bold">Giỏ hàng thanh toán đang trống</h4>
                <p class="text-muted mb-4">Có vẻ như bạn chưa chọn sản phẩm nào để thanh toán.</p>
                <a href="cart" class="btn btn-dark px-4 py-2" style="border-radius: 30px;">Quay lại giỏ hàng</a>
            </div>
        </c:when>

        <c:otherwise>
            <h2 class="checkout-header-title">Thanh toán an toàn</h2>

            <div class="row g-4">
                <!-- CỘT FORM THÔNG TIN -->
                <div class="col-lg-7">
                    <form id="checkoutForm" action="checkout" method="post">

                        <%-- THÊM DÒNG NÀY ĐỂ ĐÁNH DẤU LƯỢT XÁC NHẬN MUA --%>
                        <input type="hidden" name="action_type" value="confirm_order">
                        <input type="hidden" name="checkout_token" value="<c:out value='${checkoutToken}'/>">

                        <%-- Giữ danh sách ID sản phẩm được chọn --%>
                        <c:forEach items="${selectedIds}" var="id">
                            <input type="hidden" name="selectedIds" value="${id}">
                        </c:forEach>

                        <!-- Khối Thông tin giao hàng -->
                        <div class="section-card">
                            <h4 class="section-title"><i class="bi bi-geo-alt"></i> Thông tin giao hàng</h4>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label">Họ và tên người nhận *</label>
                                    <input type="text" class="form-control" name="fullname" id="fullname"
                                           value="<c:out value='${not empty fullname ? fullname : sessionScope.acc.fullname}'/>" required placeholder="Nhập họ tên...">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Số điện thoại *</label>
                                    <input type="text" class="form-control" name="phone" id="phone"
                                           value="<c:out value='${not empty phone ? phone : sessionScope.acc.phone}'/>" required placeholder="Nhập số điện thoại...">
                                </div>
                                <div class="col-12 mt-3">
                                    <label class="form-label">Địa chỉ nhận hàng chi tiết *</label>
                                    <textarea class="form-control" name="address" id="address" rows="3" required placeholder="Số nhà, Tên đường, Phường/Xã, Quận/Huyện..."><c:out value='${not empty address ? address : sessionScope.acc.address}'/></textarea>
                                </div>
                            </div>
                        </div>

                        <!-- Khối Phương thức thanh toán -->
                        <div class="section-card">
                            <h4 class="section-title"><i class="bi bi-credit-card"></i> Phương thức thanh toán</h4>

                            <label class="payment-option">
                                <input type="radio" name="payment_method" value="Tiền mặt" checked>
                                <div class="payment-icon"><i class="bi bi-cash-stack"></i></div>
                                <div>
                                    <div class="fw-bold" style="font-size: 15px;">Thanh toán khi nhận hàng (COD)</div>
                                    <div class="text-muted" style="font-size: 13px;">Thanh toán bằng tiền mặt khi giao hàng</div>
                                </div>
                            </label>

                            <label class="payment-option">
                                <input type="radio" name="payment_method" value="Chuyển khoản">
                                <div class="payment-icon"><i class="bi bi-qr-code-scan"></i></div>
                                <div>
                                    <div class="fw-bold" style="font-size: 15px;">Chuyển khoản VietQR</div>
                                    <div class="text-muted" style="font-size: 13px;">Quét mã QR qua ứng dụng ngân hàng</div>
                                </div>
                            </label>
                        </div>

                    </form>
                </div>

                <!-- CỘT TÓM TẮT ĐƠN HÀNG -->
                <div class="col-lg-5">
                    <div class="summary-card">
                        <h4 class="fw-bold mb-4">Tóm tắt đơn hàng</h4>

                        <div class="mb-4" style="max-height: 400px; overflow-y: auto; padding-right: 8px;">
                            <c:forEach items="${checkoutItems}" var="i">
                                <div class="summary-item">
                                    <span class="summary-item-name">${i.product.product_name} <strong class="text-dark">x${i.quantity}</strong></span>
                                    <span class="fw-bold text-nowrap">
                                        <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number"/>đ
                                    </span>
                                </div>
                            </c:forEach>
                        </div>

                        <div class="d-flex justify-content-between align-items-center pt-3 border-top mt-3">
                            <span class="text-muted fw-bold">Tổng cộng</span>
                            <span class="fs-3 fw-bold text-danger"><fmt:formatNumber value="${totalMoneyToPay}" type="number"/>đ</span>
                        </div>

                        <button type="button" onclick="handleCheckout()" class="btn btn-checkout mt-4">
                            ĐẶT HÀNG NGAY
                        </button>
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
            Swal.fire({
                icon: 'warning',
                title: 'Thông báo',
                text: 'Vui lòng nhập đầy đủ thông tin giao hàng!',
                confirmButtonColor: '#111'
            });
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
                html: '<img src="' + qrUrl + '" style="width:250px; border-radius: 12px; border: 1px solid #eee; padding: 10px;"><br>'
                    + '<p class="mt-3 mb-0" style="font-size: 15px;">Số tiền cần thanh toán:</p>'
                    + '<h3 class="text-danger fw-bold">' + Number(total).toLocaleString('vi-VN') + 'đ</h3>',
                showCancelButton: true,
                confirmButtonText: 'Tôi đã chuyển khoản',
                cancelButtonText: 'Đóng',
                confirmButtonColor: '#111',
                cancelButtonColor: '#6c757d'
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
        Swal.fire({
            title: 'Đang xử lý...',
            didOpen: () => Swal.showLoading(),
            allowOutsideClick: false
        });
        document.getElementById('checkoutForm').submit();
    }
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>