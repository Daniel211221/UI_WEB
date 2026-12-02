<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết đơn hàng #${order.order_id} - Technomous</title>

    <!-- Bootstrap 5 & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --brand-color: #111111;
            --bg-body: #f5f5f7;
            --border-color: #e5e5e5;
            --text-muted: #6e6e73;
        }

        body {
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            background-color: var(--bg-body);
            color: var(--brand-color);
        }

        /* --- CARDS & PANELS --- */
        .detail-card {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-color);
            box-shadow: 0 4px 20px rgba(0,0,0,0.03);
            overflow: hidden;
            margin-bottom: 24px;
        }

        .card-header-custom {
            background-color: #ffffff;
            border-bottom: 1px solid var(--border-color);
            padding: 20px 24px;
        }

        /* --- PRODUCT ITEM --- */
        .product-img {
            width: 70px;
            height: 70px;
            object-fit: cover;
            border-radius: 12px;
            border: 1px solid var(--border-color);
            background-color: #fafafa;
        }

        .table-products td {
            padding: 16px 24px;
            vertical-align: middle;
            border-bottom: 1px solid #f5f5f5;
        }

        .table-products tr:last-child td {
            border-bottom: none;
        }

        /* --- BADGES --- */
        .badge-status {
            padding: 6px 14px;
            border-radius: 20px;
            font-weight: 500;
            font-size: 13px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .status-pending { background-color: #fff8e1; color: #f57f17; }
        .status-shipping { background-color: #e3f2fd; color: #1976d2; }
        .status-delivered { background-color: #e8f5e9; color: #388e3c; }
        .status-cancelled { background-color: #ffebee; color: #d32f2f; }
        .status-default { background-color: #f5f5f5; color: #616161; }

        /* --- INFO LIST --- */
        .info-label {
            color: var(--text-muted);
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 600;
            margin-bottom: 4px;
        }
        .info-value {
            font-size: 15px;
            font-weight: 500;
            color: var(--brand-color);
        }

        /* --- BUTTONS --- */
        .btn-outline-custom {
            border: 1px solid var(--border-color);
            border-radius: 20px;
            color: var(--brand-color);
            font-weight: 500;
            font-size: 14px;
            padding: 8px 20px;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background-color: #fff;
        }
        .btn-outline-custom:hover {
            background-color: var(--brand-color);
            color: #fff;
            border-color: var(--brand-color);
        }
    </style>
</head>
<body>

    <!-- Header layout -->
    <jsp:include page="layout/header.jsp" />

    <div class="container mt-5 mb-5" style="max-width: 1100px;">

        <!-- Thanh điều hướng quay lại -->
        <div class="d-flex align-items-center justify-content-between mb-4">
            <a href="account" class="btn-outline-custom">
                <i class="bi bi-arrow-left"></i> Quay lại tài khoản
            </a>
            <span class="text-muted fs-6">Chi tiết đơn hàng</span>
        </div>

        <!-- Header thông tin chính của đơn hàng -->
        <div class="detail-card">
            <div class="card-header-custom d-flex flex-wrap align-items-center justify-content-between gap-3">
                <div>
                    <h4 class="fw-bold mb-1">Mã đơn hàng: #${order.order_id}</h4>
                    <span class="text-muted" style="font-size: 14px;">
                        <i class="bi bi-calendar3 me-1"></i> Ngày đặt: <fmt:formatDate value="${order.order_date}" pattern="dd/MM/yyyy HH:mm"/>
                    </span>
                </div>
                <div>
                    <c:choose>
                        <c:when test="${order.status_od == 'Đang chờ xử lý'}">
                            <span class="badge-status status-pending"><i class="bi bi-clock"></i> Đang chờ xử lý</span>
                        </c:when>
                        <c:when test="${order.status_od == 'Đang giao hàng'}">
                            <span class="badge-status status-shipping"><i class="bi bi-truck"></i> Đang giao hàng</span>
                        </c:when>
                        <c:when test="${order.status_od == 'Đã giao'}">
                            <span class="badge-status status-delivered"><i class="bi bi-check-circle"></i> Đã giao</span>
                        </c:when>
                        <c:when test="${order.status_od == 'Đã hủy'}">
                            <span class="badge-status status-cancelled"><i class="bi bi-x-circle"></i> Đã hủy</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge-status status-default">${order.status_od}</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- CỘT TRÁI: DANH SÁCH SẢN PHẨM -->
            <div class="col-lg-8">
                <div class="detail-card mb-0">
                    <div class="card-header-custom">
                        <h5 class="fw-bold mb-0"><i class="bi bi-box-seam me-2"></i> Sản phẩm đã đặt</h5>
                    </div>
                    <div class="table-responsive">
                        <table class="table table-products align-middle mb-0">
                            <tbody>
                                <c:forEach items="${details}" var="d">
                                    <tr>
                                        <td style="width: 80px;">
                                            <img src="${d.image_url}" class="product-img" alt="${d.product_name}"
                                                 onerror="this.src='https://via.placeholder.com/70?text=No+Image'">
                                        </td>
                                        <td>
                                            <h6 class="fw-bold mb-1">${d.product_name}</h6>
                                            <span class="text-muted small">Đơn giá: <fmt:formatNumber value="${d.price}" type="number"/>đ</span>
                                        </td>
                                        <td class="text-center fw-medium">
                                            x${d.quantity}
                                        </td>
                                        <td class="text-end fw-bold">
                                            <fmt:formatNumber value="${d.price * d.quantity}" type="number"/>đ
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                    <!-- Tổng tiền thanh toán -->
                    <div class="p-4 bg-light text-end border-top">
                        <span class="fs-6 text-muted me-3">Tổng số tiền:</span>
                        <span class="fs-4 fw-bold text-danger"><fmt:formatNumber value="${order.total_money}" type="number"/>đ</span>
                    </div>
                </div>
            </div>

            <!-- CỘT PHẢI: THÔNG TIN GIAO HÀNG & KHÁCH HÀNG -->
            <div class="col-lg-4">
                <!-- Thông tin người nhận -->
                <div class="detail-card">
                    <div class="card-header-custom">
                        <h5 class="fw-bold mb-0"><i class="bi bi-person me-2"></i> Thông tin khách hàng</h5>
                    </div>
                    <div class="p-4">
                        <div class="mb-3">
                            <div class="info-label">Người nhận hàng</div>
                            <div class="info-value">${order.user.fullname}</div>
                        </div>
                        <div class="mb-3">
                            <div class="info-label">Số điện thoại</div>
                            <div class="info-value">${order.user.phone}</div>
                        </div>
                        <div class="mb-3">
                            <div class="info-label">Email</div>
                            <div class="info-value text-truncate">${order.user.email}</div>
                        </div>
                        <div class="mb-0">
                            <div class="info-label">Địa chỉ giao hàng</div>
                            <div class="info-value">${order.shipping_address}</div>
                        </div>
                    </div>
                </div>

                <!-- Phương thức thanh toán & Vận chuyển -->
                <div class="detail-card">
                    <div class="card-header-custom">
                        <h5 class="fw-bold mb-0"><i class="bi bi-credit-card me-2"></i> Thanh toán & Vận chuyển</h5>
                    </div>
                    <div class="p-4">
                        <div class="mb-3">
                            <div class="info-label">Phương thức thanh toán</div>
                            <div class="info-value">${order.payment_method}</div>
                        </div>
                        <c:if test="${not empty order.tracking_number}">
                            <div class="mb-3">
                                <div class="info-label">Mã vận đơn</div>
                                <div class="info-value text-primary fw-bold">${order.tracking_number}</div>
                            </div>
                        </c:if>
                        <c:if test="${not empty order.cancel_reason}">
                            <div class="mb-0">
                                <div class="info-label text-danger">Lý do hủy đơn</div>
                                <div class="info-value text-danger" style="font-size: 14px;">${order.cancel_reason}</div>
                            </div>
                        </c:if>
                    </div>
                </div>

            </div>
        </div>

    </div>

    <!-- Footer layout -->
    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>