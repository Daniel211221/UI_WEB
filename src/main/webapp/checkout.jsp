<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --radius-card: 20px;
            --radius-input: 14px;
            --radius-pill: 999px;
        }

        body {
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .checkout-wrapper {
            flex: 1 0 auto;
            max-width: 1200px !important;
            padding-top: 40px;
            padding-bottom: 64px;
        }

        .page-title {
            font-size: 1.9rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        /* --- EMPTY STATE --- */
        .empty-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 72px 24px;
            text-align: center;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        /* --- PANELS --- */
        .checkout-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 36px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        @media (max-width: 768px) {
            .checkout-panel {
                padding: 24px 18px;
                border-radius: 16px;
            }
        }

        .section-heading {
            font-size: 1.08rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            color: var(--ink-primary);
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 20px;
        }

        .step-badge {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: var(--ink-primary);
            color: #ffffff;
            font-size: 0.8rem;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .form-label-custom {
            font-size: 0.78rem;
            font-weight: 600;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 7px;
            display: block;
        }

        .form-control {
            border-radius: var(--radius-input);
            padding: 12px 16px;
            font-size: 0.94rem;
            color: var(--ink-primary);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            transition: all 0.2s ease;
        }

        .form-control:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
            color: var(--ink-primary);
        }

        /* --- PAYMENT OPTIONS --- */
        .payment-option {
            border: 1.5px solid var(--border-subtle);
            border-radius: 16px;
            padding: 16px 20px;
            cursor: pointer;
            margin-bottom: 12px;
            background-color: var(--bg-surface);
            transition: all 0.2s ease;
        }

        .payment-option:hover {
            border-color: #b0b0b5;
        }

        .payment-option:has(input:checked) {
            border-color: var(--ink-primary);
            background-color: var(--bg-subtle);
        }

        .payment-option label {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 600;
            font-size: 0.94rem;
            color: var(--ink-primary);
            cursor: pointer;
            margin: 0;
            width: 100%;
        }

        .payment-option input[type="radio"] {
            accent-color: var(--ink-primary);
            width: 18px;
            height: 18px;
            cursor: pointer;
        }

        /* --- BUTTONS --- */
        .btn-pill-dark {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 14px 28px;
            font-size: 0.94rem;
            font-weight: 700;
            letter-spacing: 0.02em;
            width: 100%;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.25s ease;
        }

        .btn-pill-dark:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        /* --- SUMMARY --- */
        .summary-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 30px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
            position: sticky;
            top: 92px;
            z-index: 100;
        }

        .summary-title {
            font-size: 1.15rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            color: var(--ink-primary);
            margin-bottom: 18px;
        }

        .summary-divider {
            border-top: 1px solid var(--border-subtle);
            margin: 18px 0;
        }

        .summary-item-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 12px;
            margin-bottom: 14px;
            font-size: 0.92rem;
            color: var(--ink-secondary);
        }

        .summary-item-name {
            line-height: 1.45;
        }

        .summary-item-price {
            color: var(--ink-primary);
            font-weight: 600;
            white-space: nowrap;
        }

        .summary-total-price {
            font-size: 1.55rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
        }

        footer {
            flex-shrink: 0;
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp"></jsp:include>

<div class="container checkout-wrapper">
    <h2 class="page-title"><i class="bi bi-bag-check"></i> Xác nhận đơn hàng</h2>

    <c:choose>
        <c:when test="${empty checkoutItems}">
            <div class="empty-panel">
                <i class="bi bi-bag-x text-muted d-block mb-3" style="font-size: 3.5rem;"></i>
                <h4 class="fw-bold mb-2">Giỏ hàng thanh toán đang trống</h4>
                <p class="text-muted mb-4">Vui lòng chọn sản phẩm trong giỏ hàng trước khi tiến hành thanh toán.</p>
                <a href="cart" class="btn-pill-dark" style="width: auto;">Quay lại giỏ hàng</a>
            </div>
        </c:when>

        <c:otherwise>
            <div class="row g-4">
                <div class="col-lg-7">
                    <div class="checkout-panel">
                        <form id="checkoutForm" action="checkout" method="post">
                            <%-- Đánh dấu lượt xác nhận mua --%>
                            <input type="hidden" name="action_type" value="confirm_order">

                            <%-- Giữ danh sách ID sản phẩm được chọn --%>
                            <c:forEach items="${selectedIds}" var="id">
                                <input type="hidden" name="selectedIds" value="${id}">
                            </c:forEach>

                            <h4 class="section-heading">
                                <span class="step-badge">1</span>
                                Thông tin giao hàng
                            </h4>
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="form-label-custom">Họ và tên người nhận *</label>
                                    <input type="text" class="form-control" name="fullname" id="fullname"
                                           value="<c:out value='${not empty fullname ? fullname : sessionScope.acc.fullname}'/>" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="form-label-custom">Số điện thoại *</label>
                                    <input type="text" class="form-control" name="phone" id="phone"
                                           value="<c:out value='${not empty phone ? phone : sessionScope.acc.phone}'/>" required>
                                </div>
                            </div>
                            <div class="mb-4">
                                <label class="form-label-custom">Địa chỉ nhận hàng chi tiết *</label>
                                <textarea class="form-control" name="address" id="address" rows="3" required><c:out value='${not empty address ? address : sessionScope.acc.address}'/></textarea>
                            </div>

                            <h4 class="section-heading mt-2">
                                <span class="step-badge">2</span>
                                Phương thức thanh toán
                            </h4>
                            <div class="payment-option">
                                <label>
                                    <input type="radio" name="payment_method" value="Tiền mặt" checked>
                                    <span><i class="bi bi-cash-stack me-2"></i>Thanh toán khi nhận hàng (COD)</span>
                                </label>
                            </div>
                            <div class="payment-option">
                                <label>
                                    <input type="radio" name="payment_method" value="Chuyển khoản">
                                    <span><i class="bi bi-qr-code-scan me-2"></i>Chuyển khoản VietQR</span>
                                </label>
                            </div>

                            <button type="button" onclick="handleCheckout()" class="btn-pill-dark mt-4">XÁC NHẬN ĐẶT HÀNG</button>
                        </form>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="summary-panel">
                        <h4 class="summary-title">Tóm tắt đơn hàng</h4>
                        <div class="summary-divider"></div>

                        <c:forEach items="${checkoutItems}" var="i">
                            <div class="summary-item-row">
                                <span class="summary-item-name">${i.product.product_name} <strong class="text-dark">(x${i.quantity})</strong></span>
                                <span class="summary-item-price">
                                    <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number"/>đ
                                </span>
                            </div>
                        </c:forEach>

                        <div class="summary-divider"></div>

                        <div class="d-flex justify-content-between align-items-center mb-2 text-muted" style="font-size: 0.92rem;">
                            <span>Phí vận chuyển</span>
                            <span class="text-success fw-semibold">Miễn phí</span>
                        </div>

                        <div class="d-flex justify-content-between align-items-baseline mt-3">
                            <span class="fw-bold" style="font-size: 1rem;">Tổng cộng</span>
                            <span class="summary-total-price"><fmt:formatNumber value="${totalMoneyToPay}" type="number"/>đ</span>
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
            const qrUrl = "https://img.vietqr.io/image/970436-1042191108-qr_only.png?amount="
                          + total
                          + "&addInfo=THANHTOAN"
                          + "&accountName=DANG%20DINH%20GIA%20BAO";

            Swal.fire({
                title: 'Quét mã VietQR',
                html: '<img src="' + qrUrl + '" style="width:250px; border-radius: 12px; border: 1px solid #e5e5e7; padding: 8px;"><br>'
                    + '<p class="mt-3 mb-0">Số tiền cần thanh toán: <b class="text-dark">'
                    + Number(total).toLocaleString('vi-VN') + 'đ</b></p>',
                showCancelButton: true,
                confirmButtonText: 'Tôi đã chuyển khoản',
                cancelButtonText: 'Hủy',
                confirmButtonColor: '#111111',
                cancelButtonColor: '#6e6e73'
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