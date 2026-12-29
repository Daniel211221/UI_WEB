<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý đơn hàng - Technomous Admin</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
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
                --radius-input: 12px;
                --radius-pill: 999px;
            }

            body {
                font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
                background-color: var(--bg-body);
                color: var(--ink-primary);
                margin: 0;
                -webkit-font-smoothing: antialiased;
            }

            .main-content {
                margin-left: 250px;
                padding: 32px;
                min-height: 100vh;
            }

            @media (max-width: 992px) {
                .main-content {
                    margin-left: 0;
                    padding: 20px 16px;
                }
            }

            /* --- PAGE HEADER --- */
            .page-header {
                background: var(--bg-surface);
                border: 1px solid var(--border-subtle);
                border-radius: var(--radius-card);
                padding: 20px 28px;
                margin-bottom: 24px;
                box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
                display: flex;
                justify-content: space-between;
                align-items: center;
                flex-wrap: wrap;
                gap: 14px;
            }

            .brand-eyebrow {
                display: block;
                font-size: 0.65rem;
                font-weight: 700;
                letter-spacing: 0.18em;
                text-transform: uppercase;
                color: var(--ink-secondary);
                margin-bottom: 2px;
            }

            .page-title {
                font-size: 1.4rem;
                font-weight: 800;
                letter-spacing: -0.02em;
                color: var(--ink-primary);
                margin: 0;
                display: flex;
                align-items: center;
                gap: 10px;
            }

            .total-count-pill {
                background: var(--bg-subtle);
                border: 1px solid var(--border-subtle);
                border-radius: var(--radius-pill);
                padding: 7px 16px;
                font-size: 0.85rem;
                color: var(--ink-secondary);
            }

            .total-count-pill strong {
                color: var(--ink-primary);
                font-weight: 700;
            }

            /* --- ALERTS --- */
            .alert-custom-success {
                background-color: #f0fdf4;
                border: 1px solid #bbf7d0;
                color: #15803d;
                border-radius: 14px;
                font-size: 0.9rem;
                font-weight: 500;
                padding: 14px 18px;
            }

            .alert-custom-danger {
                background-color: #fef2f2;
                border: 1px solid #fecaca;
                color: #b91c1c;
                border-radius: 14px;
                font-size: 0.9rem;
                font-weight: 500;
                padding: 14px 18px;
            }

            /* --- TABLE CARD --- */
            .table-card {
                background: var(--bg-surface);
                border: 1px solid var(--border-subtle);
                border-radius: var(--radius-card);
                box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
                overflow: hidden;
            }

            .table {
                margin-bottom: 0;
            }

            .table thead th {
                background-color: var(--bg-subtle);
                color: var(--ink-secondary);
                font-size: 0.72rem;
                font-weight: 700;
                letter-spacing: 0.08em;
                text-transform: uppercase;
                border-bottom: 1px solid var(--border-subtle) !important;
                padding: 15px 16px;
                white-space: nowrap;
            }

            .table tbody td {
                padding: 18px 16px;
                vertical-align: middle;
                border-bottom: 1px solid var(--border-subtle);
                font-size: 0.9rem;
            }

            .table tbody tr:last-child td {
                border-bottom: none;
            }

            .table-hover tbody tr:hover td {
                background-color: #fafafa;
            }

            /* --- BADGES --- */
            .badge-status {
                font-size: 0.76rem;
                font-weight: 600;
                padding: 5px 12px;
                border-radius: var(--radius-pill);
                display: inline-flex;
                align-items: center;
                gap: 5px;
                white-space: nowrap;
            }

            .status-pending { background-color: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
            .status-shipping { background-color: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
            .status-delivered { background-color: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }
            .status-cancelled { background-color: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
            .status-default { background-color: var(--bg-subtle); color: var(--ink-secondary); border: 1px solid var(--border-subtle); }

            .cancel-reason {
                font-size: 0.74rem;
                color: #b91c1c;
                font-style: italic;
                margin-top: 5px;
            }

            /* --- TRACKING INPUT & BUTTONS --- */
            .tracking-input {
                border-radius: var(--radius-pill);
                background-color: var(--bg-subtle);
                border: 1px solid var(--border-subtle);
                font-size: 0.82rem;
                padding: 6px 14px;
                width: 135px;
                transition: all 0.2s ease;
            }

            .tracking-input:focus {
                background-color: var(--bg-surface);
                border-color: var(--ink-primary);
                box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
            }

            .btn-pill-dark {
                background-color: var(--ink-primary);
                border: 1px solid var(--ink-primary);
                color: #ffffff;
                border-radius: var(--radius-pill);
                padding: 5px 14px;
                font-size: 0.8rem;
                font-weight: 600;
                transition: all 0.2s ease;
                white-space: nowrap;
            }

            .btn-pill-dark:hover {
                background-color: #2b2b2b;
                border-color: #2b2b2b;
                color: #ffffff;
            }

            .btn-pill-outline {
                background-color: var(--bg-surface);
                border: 1px solid var(--border-subtle);
                color: var(--ink-primary);
                border-radius: var(--radius-pill);
                padding: 5px 14px;
                font-size: 0.8rem;
                font-weight: 600;
                text-decoration: none;
                display: inline-block;
                transition: all 0.2s ease;
                white-space: nowrap;
            }

            .btn-pill-outline:hover {
                background-color: var(--ink-primary);
                border-color: var(--ink-primary);
                color: #ffffff;
            }

            .btn-pill-success {
                background-color: #f0fdf4;
                border: 1px solid #bbf7d0;
                color: #15803d;
                border-radius: var(--radius-pill);
                padding: 5px 14px;
                font-size: 0.8rem;
                font-weight: 600;
                text-decoration: none;
                display: inline-block;
                transition: all 0.2s ease;
                white-space: nowrap;
            }

            .btn-pill-success:hover {
                background-color: #15803d;
                border-color: #15803d;
                color: #ffffff;
            }

            .btn-pill-danger {
                background-color: #fef2f2;
                border: 1px solid #fecaca;
                color: #b91c1c;
                border-radius: var(--radius-pill);
                padding: 5px 14px;
                font-size: 0.8rem;
                font-weight: 600;
                transition: all 0.2s ease;
                white-space: nowrap;
            }

            .btn-pill-danger:hover {
                background-color: #dc2626;
                border-color: #dc2626;
                color: #ffffff;
            }

            /* --- MODAL --- */
            .modal-content {
                border: 1px solid var(--border-subtle);
                border-radius: 24px;
                overflow: hidden;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.14);
            }

            .modal-header {
                border-bottom: 1px solid var(--border-subtle);
                padding: 22px 26px;
                background: var(--bg-surface);
            }

            .modal-title {
                font-weight: 800;
                letter-spacing: -0.02em;
                font-size: 1.15rem;
                color: var(--ink-primary);
            }

            .modal-body {
                padding: 24px 26px;
            }

            .modal-footer {
                border-top: 1px solid var(--border-subtle);
                padding: 16px 26px 22px;
                gap: 10px;
            }

            /* Hiệu ứng loading cho nút bấm */
            .btn-loading {
                pointer-events: none;
                opacity: 0.7;
            }
        </style>
    </head>
    <body>
        <jsp:include page="/admin_layout/sidebar.jsp">
            <jsp:param name="active" value="orders" />
        </jsp:include>

        <div class="main-content">
            <div class="page-header">
                <div>
                    <span class="brand-eyebrow">Technomous Admin</span>
                    <h4 class="page-title"><i class="bi bi-cart-check"></i> Danh sách đơn hàng hệ thống</h4>
                </div>
                <div class="total-count-pill">
                    Tổng số: <strong>${listOrders.size()}</strong>
                </div>
            </div>

            <c:if test="${not empty message}">
                <div class="alert alert-custom-success alert-dismissible fade show mb-4" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i> ${message}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-custom-danger alert-dismissible fade show mb-4" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i> ${error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <div class="table-card">
                <div class="table-responsive">
                    <table class="table table-hover align-middle text-center">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Ngày đặt</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                                <th>Mã vận đơn</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listOrders}" var="o">
                                <tr>
                                    <td class="fw-bold text-dark">#${o.order_id}</td>
                                    <td class="text-muted"><fmt:formatDate value="${o.order_date}" pattern="dd/MM/yyyy HH:mm"/></td>
                                    <td class="text-dark fw-bold">
                                        <fmt:formatNumber value="${o.total_money}" type="number" pattern="###,###"/> đ
                                    </td>
                                    <td>
                                        <c:set var="status" value="${o.status_od}"/>
                                        <span class="badge-status
                                            <c:choose>
                                                <c:when test="${status == 'Đang chờ xử lý' || status == '0'}">status-pending</c:when>
                                                <c:when test="${status == 'Đang giao hàng'}">status-shipping</c:when>
                                                <c:when test="${status == 'Đã giao'}">status-delivered</c:when>
                                                <c:when test="${status == 'Đã hủy'}">status-cancelled</c:when>
                                                <c:otherwise>status-default</c:otherwise>
                                            </c:choose>">
                                            ${status == '0' ? 'Đang chờ xử lý' : status}
                                        </span>
                                        <c:if test="${status == 'Đã hủy' && not empty o.cancel_reason}">
                                            <div class="cancel-reason">Lý do: ${o.cancel_reason}</div>
                                        </c:if>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${empty o.tracking_number && status != 'Đã hủy' && status != 'Đã giao'}">
                                                <form action="admin-orders" method="post" class="d-flex gap-2 justify-content-center align-items-center shipping-form">
                                                    <input type="hidden" name="orderId" value="${o.order_id}">
                                                    <input type="text" name="trackingNum" class="form-control form-control-sm tracking-input" required placeholder="Mã vận đơn">
                                                    <button type="submit" class="btn-pill-dark">Giao</button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="fw-semibold text-dark">${o.tracking_number}</span>
                                                <c:if test="${empty o.tracking_number}"><span class="text-muted">---</span></c:if>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex justify-content-center align-items-center gap-2 flex-wrap">
                                            <a href="order_detail?id=${o.order_id}" class="btn-pill-outline">Chi tiết</a>
                                            <c:if test="${status != 'Đã giao' && status != 'Đã hủy'}">
                                                <a href="quick-update?id=${o.order_id}&status=delivered" class="btn-pill-success">Đã giao</a>
                                                <button type="button" class="btn-pill-danger" onclick="handleCancel('${o.order_id}')">Hủy</button>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="modal fade" id="adminCancelModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title"><i class="bi bi-exclamation-circle text-danger me-2"></i>Xác nhận hủy đơn hàng</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-3">Bạn muốn hủy đơn hàng <strong id="adminOrderIdDisplay" class="text-dark"></strong>?</p>
                        <div class="form-group">
                            <label for="adminCancelReason" class="form-label fw-bold small text-uppercase text-secondary">Lý do hủy (Yêu cầu nhập)</label>
                            <textarea class="form-control shadow-none" id="adminCancelReason" rows="3"
                                      style="border-radius: 14px; background: #f7f7f7; border: 1px solid #e5e5e7;"
                                      placeholder="Ví dụ: Hết hàng, Khách đổi ý..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn-pill-outline px-4 py-2" data-bs-dismiss="modal">Đóng</button>
                        <button type="button" onclick="submitAdminCancel()" class="btn-pill-danger px-4 py-2"
                                style="background-color: #dc2626; border-color: #dc2626; color: #fff;">Hủy ngay</button>
                    </div>
                </div>
            </div>
        </div>

        <script>
            let selectedOrderId = null;
            let cancelModal = null;

            document.addEventListener("DOMContentLoaded", function() {
                const modalElement = document.getElementById('adminCancelModal');
                if (modalElement) {
                    cancelModal = new bootstrap.Modal(modalElement);
                }

                // Hiệu ứng chờ khi gửi mail
                const shippingForms = document.querySelectorAll('.shipping-form');
                shippingForms.forEach(form => {
                    form.addEventListener('submit', function(e) {
                        const btn = this.querySelector('button[type="submit"]');
                        btn.classList.add('btn-loading');
                        btn.innerHTML = '<span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span>';
                    });
                });
            });

            function handleCancel(orderId) {
                selectedOrderId = orderId;
                document.getElementById('adminOrderIdDisplay').innerText = "#" + orderId;
                document.getElementById('adminCancelReason').value = "";
                if (cancelModal) cancelModal.show();
            }

            function submitAdminCancel() {
                const reason = document.getElementById('adminCancelReason').value.trim();
                if (reason === "") {
                    alert("Admin vui lòng nhập lý do hủy đơn!");
                    return;
                }
                window.location.href = "quick-update?id=" + selectedOrderId +
                                       "&status=canceled&reason=" + encodeURIComponent(reason);
            }
        </script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>