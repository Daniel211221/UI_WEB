<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html>
<head>
    <title>Tài khoản của tôi</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        .badge { font-weight: 500; padding: 0.5em 0.8em; }
        .btn-sm { font-size: 0.8rem; }
        .modal-header { border-bottom: none; }
        .modal-footer { border-top: none; }
    </style>
</head>
<body class="bg-light">
    <jsp:include page="layout/header.jsp"></jsp:include>

    <div class="container mt-5">
        <div class="row">
            <div class="col-md-4">
                <div class="card shadow-sm border-0">
                    <div class="card-body text-center">
                        <img src="https://ui-avatars.com/api/?name=${sessionScope.acc.fullname}&background=random" class="rounded-circle mb-3" width="100">
                        <h4 class="fw-bold">${sessionScope.acc.fullname}</h4>
                        <p class="text-muted">@${sessionScope.acc.username}</p>
                        <hr>
                        <div class="text-start">
                            <p><strong><i class="bi bi-envelope"></i> Email:</strong> ${sessionScope.acc.email}</p>
                            <p><strong><i class="bi bi-telephone"></i> Số điện thoại:</strong> ${sessionScope.acc.phone}</p>
                            <p><strong><i class="bi bi-geo-alt"></i> Địa chỉ:</strong> ${sessionScope.acc.address}</p>
                        </div>
                        <a href="edit_profile.jsp" class="btn btn-primary w-100">Chỉnh sửa thông tin</a>
                    </div>
                </div>
            </div>

            <div class="col-md-8">
                <div class="card shadow-sm border-0">
                    <div class="card-header bg-white py-3">
                        <h5 class="mb-0 fw-bold"><i class="bi bi-bag-check"></i> Lịch sử đơn hàng</h5>
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle">
                                <thead class="table-light">
                                    <tr>
                                        <th>Mã ĐH</th>
                                        <th>Ngày đặt</th>
                                        <th>Tổng tiền</th>
                                        <th>Trạng thái</th>
                                        <th class="text-center">Hành động</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${listOrders}" var="o">
                                        <tr>
                                            <td class="fw-bold">#${o.order_id}</td>
                                            <td>${o.order_date}</td>
                                            <td class="text-danger fw-bold">
                                                <fmt:formatNumber value="${o.total_money}" type="number"/>đ
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${o.status_od == 'Đang chờ xử lý'}">
                                                        <span class="badge bg-warning text-dark"><i class="bi bi-clock"></i> Đang chờ xử lý</span>
                                                    </c:when>
                                                    <c:when test="${o.status_od == 'Đang giao hàng'}">
                                                        <span class="badge bg-primary"><i class="bi bi-truck"></i> Đang giao hàng</span>
                                                    </c:when>
                                                    <c:when test="${o.status_od == 'Đã giao'}">
                                                        <span class="badge bg-success"><i class="bi bi-check-circle"></i> Đã giao</span>
                                                    </c:when>
                                                    <c:when test="${o.status_od == 'Đã hủy'}">
                                                        <span class="badge bg-danger"><i class="bi bi-x-circle"></i> Đã hủy</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary">${o.status_od}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="d-flex flex-column gap-1">
                                                    <a href="order_detail?id=${o.order_id}" class="btn btn-outline-primary btn-sm py-1">Chi tiết</a>
                                                    <c:if test="${o.status_od == 'Đang chờ xử lý'}">
                                                        <button onclick="openCancelModal('${o.order_id}')" class="btn btn-outline-danger btn-sm py-1">Hủy đơn</button>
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
        </div>
    </div>

    <div class="modal fade" id="cancelModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header bg-danger text-white">
                    <h5 class="modal-title fw-bold">Xác nhận hủy đơn hàng</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body py-4">
                    <p class="mb-3">Bạn đang yêu cầu hủy đơn hàng <strong id="modalOrderId" class="text-danger"></strong>.</p>
                    <div class="form-group">
                        <label for="cancelReason" class="form-label small fw-bold">Lý do hủy đơn:</label>
                        <textarea class="form-control" id="cancelReason" rows="3">Không còn nhu cầu</textarea>
                        <div class="form-text mt-2 small text-muted">
                            Lý do mặc định là "Không còn nhu cầu". Bạn có thể nhập lý do khác nếu muốn.
                        </div>
                    </div>
                </div>
                <div class="modal-footer px-4 pb-4">
                    <button type="button" class="btn btn-light px-4" data-bs-dismiss="modal">Quay lại</button>
                    <button type="button" onclick="submitCancelOrder()" class="btn btn-danger px-4 shadow-sm">Xác nhận hủy</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        let currentOrderId = null;
        const bsCancelModal = new bootstrap.Modal(document.getElementById('cancelModal'));

        function openCancelModal(orderId) {
            currentOrderId = orderId;
            document.getElementById('modalOrderId').innerText = "#" + orderId;
            document.getElementById('cancelReason').value = "Không còn nhu cầu"; // Reset về giá trị mặc định
            bsCancelModal.show();
        }

        function submitCancelOrder() {
            let reasonInput = document.getElementById('cancelReason').value.trim();
            // Nếu người dùng xóa trắng, gán lại mặc định
            let finalReason = reasonInput === "" ? "Không còn nhu cầu" : reasonInput;

            // Chuyển hướng đến Servlet
            window.location.href = "cancel-order?id=" + currentOrderId + "&reason=" + encodeURIComponent(finalReason);
        }
    </script>

    <jsp:include page="layout/footer.jsp" />

</body>
</html>