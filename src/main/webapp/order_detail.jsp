<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Chi tiết đơn hàng #${order.order_id} - Technomous</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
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
                --radius-img: 12px;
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

            .detail-wrapper {
                flex: 1 0 auto;
                max-width: 1200px !important;
                padding-top: 40px;
                padding-bottom: 64px;
            }

            /* --- TOP BAR --- */
            .top-action-bar {
                display: flex;
                justify-content: space-between;
                align-items: center;
                flex-wrap: wrap;
                gap: 16px;
                margin-bottom: 28px;
            }

            .btn-back-pill {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                background-color: var(--bg-surface);
                border: 1px solid var(--border-subtle);
                color: var(--ink-primary);
                border-radius: var(--radius-pill);
                padding: 9px 20px;
                font-size: 0.88rem;
                font-weight: 600;
                text-decoration: none;
                box-shadow: 0 2px 10px rgba(0, 0, 0, 0.02);
                transition: all 0.2s ease;
            }

            .btn-back-pill:hover {
                background-color: var(--ink-primary);
                border-color: var(--ink-primary);
                color: #ffffff;
            }

            .brand-eyebrow {
                display: inline-block;
                font-size: 0.68rem;
                font-weight: 700;
                letter-spacing: 0.2em;
                text-transform: uppercase;
                color: var(--ink-secondary);
                padding: 4px 12px;
                border: 1px solid var(--border-subtle);
                border-radius: var(--radius-pill);
                background: var(--bg-surface);
                margin-bottom: 6px;
            }

            .order-title {
                font-size: 1.65rem;
                font-weight: 800;
                letter-spacing: -0.03em;
                color: var(--ink-primary);
                margin: 0;
            }

            /* --- CARDS --- */
            .detail-card {
                background: var(--bg-surface);
                border: 1px solid var(--border-subtle);
                border-radius: var(--radius-card);
                box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
                margin-bottom: 20px;
                overflow: hidden;
            }

            .detail-card-body {
                padding: 26px 28px;
            }

            @media (max-width: 768px) {
                .detail-card-body {
                    padding: 20px 18px;
                }
            }

            .section-title {
                font-size: 0.95rem;
                font-weight: 700;
                letter-spacing: -0.01em;
                color: var(--ink-primary);
                display: flex;
                align-items: center;
                gap: 10px;
                margin-bottom: 20px;
            }

            .section-icon {
                width: 32px;
                height: 32px;
                border-radius: 50%;
                background: var(--bg-subtle);
                border: 1px solid var(--border-subtle);
                display: inline-flex;
                align-items: center;
                justify-content: center;
                color: var(--ink-primary);
                font-size: 0.95rem;
                flex-shrink: 0;
            }

            /* --- TABLE --- */
            .table {
                margin-bottom: 0;
            }

            .table thead th {
                font-size: 0.72rem;
                font-weight: 700;
                letter-spacing: 0.08em;
                text-transform: uppercase;
                color: var(--ink-secondary);
                background: var(--bg-subtle);
                border-bottom: 1px solid var(--border-subtle) !important;
                padding: 13px 16px;
            }

            .table tbody td {
                padding: 18px 16px;
                vertical-align: middle;
                border-bottom: 1px solid var(--border-subtle);
                font-size: 0.92rem;
            }

            .table tbody tr:last-child td {
                border-bottom: none;
            }

            .product-img-stage {
                width: 68px;
                height: 68px;
                border-radius: var(--radius-img);
                background: var(--bg-subtle);
                border: 1px solid var(--border-subtle);
                padding: 6px;
                flex-shrink: 0;
                display: flex;
                align-items: center;
                justify-content: center;
                margin-right: 16px;
            }

            .product-img {
                width: 100%;
                height: 100%;
                object-fit: contain;
            }

            .total-bar {
                margin-top: 20px;
                padding-top: 20px;
                border-top: 1px solid var(--border-subtle);
                display: flex;
                justify-content: flex-end;
                align-items: baseline;
                gap: 14px;
            }

            .total-label {
                font-size: 0.95rem;
                font-weight: 600;
                color: var(--ink-secondary);
            }

            .total-amount {
                font-size: 1.65rem;
                font-weight: 800;
                letter-spacing: -0.02em;
                color: var(--ink-primary);
            }

            /* --- INFO ROWS --- */
            .info-box {
                background: var(--bg-subtle);
                border: 1px solid var(--border-subtle);
                border-radius: 14px;
                padding: 14px 16px;
            }

            .info-row {
                display: flex;
                align-items: flex-start;
                gap: 10px;
                font-size: 0.88rem;
                color: var(--ink-primary);
                margin-bottom: 10px;
                line-height: 1.45;
            }

            .info-row:last-child {
                margin-bottom: 0;
            }

            .info-row i {
                color: var(--ink-secondary);
                margin-top: 2px;
            }

            .status-pill {
                display: inline-flex;
                align-items: center;
                gap: 6px;
                padding: 6px 14px;
                border-radius: var(--radius-pill);
                background: var(--ink-primary);
                color: #ffffff;
                font-size: 0.8rem;
                font-weight: 600;
                letter-spacing: 0.01em;
            }

            .alert-cancel-reason {
                background-color: #fef2f2;
                border: 1px solid #fecaca;
                color: #b91c1c;
                border-radius: 12px;
                padding: 12px 14px;
                font-size: 0.86rem;
                margin-top: 14px;
            }

            footer {
                flex-shrink: 0;
            }
        </style>
    </head>
    <body>
        <div class="container detail-wrapper">
            <div class="top-action-bar">
                <a href="admin-orders" class="btn-back-pill">
                    <i class="bi bi-arrow-left"></i> Quay lại
                </a>
                <div class="text-end">
                    <span class="brand-eyebrow">Technomous</span>
                    <h4 class="order-title">Đơn hàng #${order.order_id}</h4>
                </div>
            </div>

            <div class="row g-4">
                <div class="col-lg-8">
                    <div class="detail-card">
                        <div class="detail-card-body">
                            <h5 class="section-title">
                                <span class="section-icon"><i class="bi bi-box-seam"></i></span>
                                Sản phẩm đã đặt
                            </h5>
                            <div class="table-responsive">
                                <table class="table align-middle">
                                    <thead>
                                        <tr>
                                            <th>Sản phẩm</th>
                                            <th class="text-center">Số lượng</th>
                                            <th class="text-end">Đơn giá</th>
                                            <th class="text-end">Thành tiền</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${details}" var="d">
                                            <tr>
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <div class="product-img-stage">
                                                            <img src="${pageContext.request.contextPath}/${d.image_url}" class="product-img" alt="${d.product_name}">
                                                        </div>
                                                        <div>
                                                            <div class="fw-bold text-dark">${d.product_name}</div>
                                                            <small class="text-muted">Mã SP: #${d.product_id}</small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td class="text-center fw-semibold">x${d.quantity}</td>
                                                <td class="text-end text-muted"><fmt:formatNumber value="${d.price}" pattern="###,###"/>đ</td>
                                                <td class="text-end fw-bold text-dark"><fmt:formatNumber value="${d.price * d.quantity}" pattern="###,###"/>đ</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                            <div class="total-bar">
                                <span class="total-label">Tổng cộng:</span>
                                <span class="total-amount"><fmt:formatNumber value="${order.total_money}" pattern="###,###"/>đ</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="detail-card">
                        <div class="detail-card-body">
                            <h5 class="section-title">
                                <span class="section-icon"><i class="bi bi-person"></i></span>
                                Khách hàng
                            </h5>
                            <div class="fw-bold fs-5 mb-1">${order.user.fullname}</div>
                            <div class="text-muted small mb-3 text-uppercase" style="letter-spacing: 0.05em;">ID: #${order.user.user_id}</div>
                            <div class="info-box">
                                <div class="info-row">
                                    <i class="bi bi-envelope"></i>
                                    <span class="text-break">${order.user.email}</span>
                                </div>
                                <div class="info-row">
                                    <i class="bi bi-telephone"></i>
                                    <span>${order.user.phone}</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="detail-card">
                        <div class="detail-card-body">
                            <h5 class="section-title">
                                <span class="section-icon"><i class="bi bi-info-circle"></i></span>
                                Trạng thái đơn hàng
                            </h5>
                            <span class="status-pill">${order.status_od}</span>
                            <c:if test="${not empty order.cancel_reason}">
                                <div class="alert-cancel-reason">
                                    <strong>Lý do hủy:</strong> ${order.cancel_reason}
                                </div>
                            </c:if>
                        </div>
                    </div>

                    <div class="detail-card">
                        <div class="detail-card-body">
                            <h5 class="section-title">
                                <span class="section-icon"><i class="bi bi-truck"></i></span>
                                Vận chuyển
                            </h5>
                            <div class="info-box">
                                <div class="info-row">
                                    <i class="bi bi-geo-alt"></i>
                                    <span><strong>Địa chỉ:</strong> ${order.shipping_address}</span>
                                </div>
                                <div class="info-row">
                                    <i class="bi bi-credit-card"></i>
                                    <span><strong>Thanh toán:</strong> ${order.payment_method}</span>
                                </div>
                                <div class="info-row">
                                    <i class="bi bi-upc-scan"></i>
                                    <span><strong>Mã vận đơn:</strong> ${empty order.tracking_number ? 'Chưa có' : order.tracking_number}</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </body>
    <jsp:include page="layout/footer.jsp" />
</html>