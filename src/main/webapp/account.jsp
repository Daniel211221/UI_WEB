<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html>
<head>
    <title>Tài khoản của tôi</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
</head>
<body class="bg-light">
    <jsp:include page="header.jsp"></jsp:include>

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
                            <p><strong>Email:</strong> ${sessionScope.acc.email}</p>
                            <p><strong>Số điện thoại:</strong> ${sessionScope.acc.phone}</p>
                            <p><strong>Địa chỉ:</strong> ${sessionScope.acc.address}</p>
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
                            <table class="table table-hover">
                                <thead class="table-light">
                                    <tr>
                                        <th>Mã ĐH</th>
                                        <th>Ngày đặt</th>
                                        <th>Tổng tiền</th>
                                        <th>Trạng thái</th>
                                        <th>Hành động</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${listOrders}" var="o">
                                        <tr>
                                            <td class="fw-bold">#${o.order_id}</td> <td>${o.order_date}</td> <td class="text-danger fw-bold">
                                                <fmt:formatNumber value="${o.total_money}" type="number"/>đ
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${o.status_od == 'Đang chờ xử lý'}">
                                                        <span class="badge bg-warning text-dark">Đang chờ xử lý</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary">${o.status_od}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-center">
                                                <div class="d-flex flex-column gap-1">
                                                    <a href="order_detail?id=${o.order_id}" class="btn btn-outline-primary btn-sm">Chi tiết</a>

                                                    <c:if test="${o.status_od == 'Đang chờ xử lý'}">
                                                        <button onclick="confirmCancel('${o.order_id}')" class="btn btn-outline-danger btn-sm">
                                                            Hủy đơn
                                                        </button>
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
    <script>
    function confirmCancel(orderId) {
        if (confirm("Bạn có chắc chắn muốn hủy đơn hàng #" + orderId + " không?")) {
            // Chuyển hướng đến Servlet xử lý hủy đơn
            window.location.href = "cancel-order?id=" + orderId;
        }
    }
    </script>
</body>
</html>