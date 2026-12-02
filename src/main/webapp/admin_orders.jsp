<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <title>Quản lý đơn hàng - Technomous Admin</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
        <style>
            body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
            .sidebar {
                width: 250px; height: 100vh; position: fixed;
                background: #212529; color: white; padding-top: 20px;
            }
            .sidebar .nav-link {
                color: rgba(255,255,255,0.8); margin: 5px 15px; border-radius: 5px;
            }
            .sidebar .nav-link.active { background: #0d6efd; color: white; }
            .main-content { margin-left: 250px; padding: 20px; background: #f8f9fa; min-height: 100vh; }

            .table thead { background-color: #212529; color: white; }
            .table-vcenter td { vertical-align: middle; }
            .badge { font-size: 0.8rem; padding: 0.4em 0.7em; border-radius: 4px; }
            .cancel-reason { font-size: 0.7rem; color: #dc3545; font-style: italic; margin-top: 4px; }

            /* Tùy chỉnh Modal */
            .modal-content { border: none; border-radius: 12px; overflow: hidden; }
            .modal-header { border-bottom: none; }
            .modal-footer { border-top: none; }

            /* Hiệu ứng loading cho nút bấm */
            .btn-loading { pointer-events: none; opacity: 0.7; }
        </style>
    </head>
    <body>
        <jsp:include page="/admin_layout/sidebar.jsp">
            <jsp:param name="active" value="orders" />
        </jsp:include>

        <div class="main-content">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h4 class="fw-bold"><i class="bi bi-cart-check me-2"></i> Danh sách đơn hàng hệ thống</h4>
                <div class="text-muted">Tổng số: <strong>${listOrders.size()}</strong></div>
            </div>

            <c:if test="${not empty message}">
                <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i> ${message}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i> ${error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            </c:if>

            <div class="card shadow-sm border-0">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover table-vcenter mb-0 text-center">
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
                                        <td class="fw-bold">#${o.order_id}</td>
                                        <td><fmt:formatDate value="${o.order_date}" pattern="dd/MM/yyyy HH:mm"/></td>
                                        <td class="text-danger fw-bold">
                                            <fmt:formatNumber value="${o.total_money}" type="number" pattern="###,###"/> đ
                                        </td>
                                        <td>
                                            <c:set var="status" value="${o.status_od}"/>
                                            <span class="badge
                                                <c:choose>
                                                    <c:when test="${status == 'Đang chờ xử lý' || status == '0'}">bg-warning text-dark</c:when>
                                                    <c:when test="${status == 'Đang giao hàng'}">bg-primary</c:when>
                                                    <c:when test="${status == 'Đã giao'}">bg-success</c:when>
                                                    <c:when test="${status == 'Đã hủy'}">bg-danger</c:when>
                                                    <c:otherwise>bg-secondary</c:otherwise>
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
                                                    <form action="admin-orders" method="post" class="d-flex gap-1 px-2 justify-content-center shipping-form">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                        <input type="hidden" name="orderId" value="${o.order_id}">
                                                        <input type="text" name="trackingNum" class="form-control form-control-sm" style="width: 120px;" required placeholder="Mã vận đơn">
                                                        <button type="submit" class="btn btn-sm btn-dark">Giao</button>
                                                    </form>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-success fw-bold">${o.tracking_number}</span>
                                                    <c:if test="${empty o.tracking_number}"><span class="text-muted">---</span></c:if>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="d-flex justify-content-center gap-1">
                                                <a href="order_detail?id=${o.order_id}" class="btn btn-sm btn-outline-secondary">Chi tiết</a>
                                                <c:if test="${status != 'Đã giao' && status != 'Đã hủy'}">
                                                    <button type="button" class="btn btn-sm btn-success" onclick="submitQuickUpdate('${o.order_id}', 'delivered', '')">Đã giao</button>
                                                    <button type="button" class="btn btn-sm btn-danger" onclick="handleCancel('${o.order_id}')">Hủy</button>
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
        </div>

        <div class="modal fade" id="adminCancelModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content shadow">
                    <div class="modal-header bg-danger text-white">
                        <h5 class="modal-title fw-bold">Xác nhận hủy đơn hàng</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body py-4">
                        <p>Bạn muốn hủy đơn hàng <strong id="adminOrderIdDisplay" class="text-danger"></strong>?</p>
                        <div class="form-group">
                            <label for="adminCancelReason" class="form-label fw-bold small">Lý do hủy (Yêu cầu nhập):</label>
                            <textarea class="form-control" id="adminCancelReason" rows="3" placeholder="Ví dụ: Hết hàng, Khách đổi ý..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Đóng</button>
                        <button type="button" onclick="submitAdminCancel()" class="btn btn-danger px-4">Hủy ngay</button>
                    </div>
                </div>
            </div>
        </div>

        <form id="quickUpdateForm" action="${pageContext.request.contextPath}/quick-update" method="post" style="display:none;">
            <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
            <input type="hidden" name="id" id="quickUpdateOrderId">
            <input type="hidden" name="status" id="quickUpdateStatus">
            <input type="hidden" name="reason" id="quickUpdateReason">
        </form>

        <script>
            let selectedOrderId = null;
            let cancelModal = null;

            document.addEventListener("DOMContentLoaded", function() {
                const modalElement = document.getElementById('adminCancelModal');
                if (modalElement) {
                    cancelModal = new bootstrap.Modal(modalElement);
                }

                // HIỆU ỨNG CHỜ KHI GỬI MAIL (Quan trọng)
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

            function submitQuickUpdate(orderId, status, reason) {
                document.getElementById('quickUpdateOrderId').value = orderId;
                document.getElementById('quickUpdateStatus').value = status;
                document.getElementById('quickUpdateReason').value = reason || '';
                document.getElementById('quickUpdateForm').submit();
            }

            function submitAdminCancel() {
                const reason = document.getElementById('adminCancelReason').value.trim();
                if (reason === "") {
                    alert("Admin vui lòng nhập lý do hủy đơn!");
                    return;
                }
                submitQuickUpdate(selectedOrderId, 'canceled', reason);
            }
        </script>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>