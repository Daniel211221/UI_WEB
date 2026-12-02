<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="utils.CsrfTokenUtil" %>
<%
    String cancelOrderCsrfToken = CsrfTokenUtil.ensureToken(session);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Tài khoản của tôi - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;600;700&display=swap" rel="stylesheet">

    <!-- Tích hợp thư viện SweetAlert2 -->
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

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

        /* --- CARDS --- */
        .profile-card, .history-card {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-color);
            box-shadow: 0 4px 20px rgba(0,0,0,0.03);
            overflow: hidden;
        }

        .profile-card {
            padding: 30px 24px;
            text-align: center;
        }

        /* --- PROFILE DETAILS --- */
        .avatar-img {
            border-radius: 50%;
            width: 110px;
            height: 110px;
            object-fit: cover;
            border: 3px solid #fff;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            margin-bottom: 16px;
        }
        .user-name {
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 4px;
        }
        .user-handle {
            color: var(--text-muted);
            font-size: 15px;
            margin-bottom: 24px;
        }
        .info-list {
            text-align: left;
            margin-bottom: 24px;
        }
        .info-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 0;
            border-bottom: 1px solid #f0f0f0;
            font-size: 15px;
        }
        .info-item:last-child {
            border-bottom: none;
        }
        .info-icon {
            color: var(--text-muted);
            font-size: 18px;
        }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--brand-color);
            color: #fff;
            border: none;
            border-radius: 30px;
            padding: 12px 24px;
            font-weight: 600;
            transition: all 0.2s;
            width: 100%;
        }
        .btn-brand:hover {
            background-color: #333;
            color: #fff;
        }
        .btn-outline-custom {
            border: 1px solid var(--border-color);
            border-radius: 20px;
            color: var(--brand-color);
            font-weight: 500;
            font-size: 13px;
            padding: 6px 16px;
            transition: all 0.2s;
            text-decoration: none;
            display: inline-block;
        }
        .btn-outline-custom:hover {
            background-color: var(--bg-body);
            border-color: #ccc;
        }
        .btn-outline-danger-custom {
            border: 1px solid #ffcdcd;
            background-color: #fff4f4;
            color: #d10000;
            border-radius: 20px;
            font-weight: 500;
            font-size: 13px;
            padding: 6px 16px;
            transition: all 0.2s;
        }
        .btn-outline-danger-custom:hover {
            background-color: #ffe1e1;
            color: #b30000;
        }

        /* --- TABLE --- */
        .table {
            margin-bottom: 0;
        }
        .table th {
            font-weight: 600;
            color: var(--text-muted);
            border-bottom: 1px solid var(--border-color);
            padding: 16px;
            font-size: 14px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            background-color: #fafafa;
        }
        .table td {
            padding: 16px;
            vertical-align: middle;
            border-bottom: 1px solid #f5f5f5;
        }
        .table tr:last-child td {
            border-bottom: none;
        }

        /* --- BADGES --- */
        .badge-status {
            padding: 6px 12px;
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

        /* Tùy chỉnh Swal */
        .swal2-styled.swal2-confirm { background-color: #d10000 !important; }
        .swal2-styled.swal2-cancel { background-color: #6e6e73 !important; }
    </style>
</head>
<body>
    <jsp:include page="layout/header.jsp"></jsp:include>

    <div class="container mt-5 mb-5" style="max-width: 1200px;">
        <div class="row g-4">

            <!-- CỘT THÔNG TIN CÁ NHÂN -->
            <div class="col-lg-4">
                <div class="profile-card">
                    <img src="https://ui-avatars.com/api/?name=${sessionScope.acc.fullname}&background=random" class="avatar-img" alt="Avatar">
                    <h4 class="user-name">${sessionScope.acc.fullname}</h4>
                    <p class="user-handle">@${sessionScope.acc.username}</p>

                    <div class="info-list">
                        <div class="info-item">
                            <i class="bi bi-envelope info-icon"></i>
                            <span class="text-truncate">${sessionScope.acc.email}</span>
                        </div>
                        <div class="info-item">
                            <i class="bi bi-telephone info-icon"></i>
                            <span>${sessionScope.acc.phone}</span>
                        </div>
                        <div class="info-item">
                            <i class="bi bi-geo-alt info-icon"></i>
                            <span>${sessionScope.acc.address}</span>
                        </div>
                    </div>

                    <a href="edit_profile.jsp" class="btn btn-brand">Chỉnh sửa thông tin</a>
                </div>
            </div>

            <!-- CỘT LỊCH SỬ ĐƠN HÀNG -->
            <div class="col-lg-8">
                <div class="history-card">
                    <div class="d-flex align-items-center justify-content-between px-4 py-3 border-bottom">
                        <h5 class="mb-0 fw-bold"><i class="bi bi-bag-check me-2"></i> Lịch sử đơn hàng</h5>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>Mã ĐH</th>
                                    <th>Ngày đặt</th>
                                    <th>Tổng tiền</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listOrders}" var="o">
                                    <tr>
                                        <td class="fw-bold">#${o.order_id}</td>
                                        <td class="text-muted">${o.order_date}</td>
                                        <td class="fw-bold" style="color: #d10000;">
                                            <fmt:formatNumber value="${o.total_money}" type="number"/>đ
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${o.status_od == 'Đang chờ xử lý'}">
                                                    <span class="badge-status status-pending"><i class="bi bi-clock"></i> Đang chờ xử lý</span>
                                                </c:when>
                                                <c:when test="${o.status_od == 'Đang giao hàng'}">
                                                    <span class="badge-status status-shipping"><i class="bi bi-truck"></i> Đang giao hàng</span>
                                                </c:when>
                                                <c:when test="${o.status_od == 'Đã giao'}">
                                                    <span class="badge-status status-delivered"><i class="bi bi-check-circle"></i> Đã giao</span>
                                                </c:when>
                                                <c:when test="${o.status_od == 'Đã hủy'}">
                                                    <span class="badge-status status-cancelled"><i class="bi bi-x-circle"></i> Đã hủy</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-status status-default">${o.status_od}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="d-flex flex-column gap-2 align-items-end">
                                                <a href="order_detail?id=${o.order_id}" class="btn btn-outline-custom w-100 text-center">Chi tiết</a>
                                                <c:if test="${o.status_od == 'Đang chờ xử lý'}">
                                                    <button onclick="openCancelModal('${o.order_id}')" class="btn btn-outline-danger-custom w-100">Hủy đơn</button>
                                                </c:if>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>

                                <c:if test="${empty listOrders}">
                                    <tr>
                                        <td colspan="5" class="text-center py-5 text-muted">
                                            <i class="bi bi-inbox fs-1 d-block mb-3"></i>
                                            Bạn chưa có đơn hàng nào.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <form id="cancelOrderForm" action="cancel-order" method="post" style="display:none;">
        <input type="hidden" name="_csrf" value="<%= cancelOrderCsrfToken %>">
        <input type="hidden" name="id" id="cancelOrderId">
        <input type="hidden" name="reason" id="cancelOrderReason">
    </form>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // Sử dụng SweetAlert2 thay cho Bootstrap Modal
        function openCancelModal(orderId) {
            Swal.fire({
                title: 'Xác nhận hủy đơn',
                html: `
                    <p class="mb-3 text-start" style="font-size: 15px;">Bạn đang yêu cầu hủy đơn hàng <strong class="text-danger">#` + orderId + `</strong>.</p>
                    <div class="text-start">
                        <label for="swalCancelReason" class="form-label fw-bold" style="font-size: 14px;">Lý do hủy đơn:</label>
                        <textarea class="form-control shadow-none" id="swalCancelReason" rows="3" style="border-radius: 8px; border: 1px solid #e5e5e5;">Không còn nhu cầu</textarea>
                    </div>
                `,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#d10000',
                cancelButtonColor: '#6e6e73',
                confirmButtonText: 'Xác nhận hủy',
                cancelButtonText: 'Quay lại',
                customClass: {
                    confirmButton: 'rounded-pill px-4 py-2 fw-medium',
                    cancelButton: 'rounded-pill px-4 py-2 fw-medium'
                },
                preConfirm: () => {
                    const reasonInput = document.getElementById('swalCancelReason').value.trim();
                    return reasonInput === "" ? "Không còn nhu cầu" : reasonInput;
                }
            }).then((result) => {
                if (result.isConfirmed) {
                    const finalReason = result.value;
                    // Chuyển hướng đến Servlet xử lý hủy đơn
                    const cancelForm = document.getElementById('cancelOrderForm');
                    document.getElementById('cancelOrderId').value = orderId;
                    document.getElementById('cancelOrderReason').value = finalReason;
                    cancelForm.submit();
                }
            });
        }
    </script>

    <jsp:include page="layout/footer.jsp" />

</body>
</html>