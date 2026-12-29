<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tài khoản của tôi - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Tích hợp thư viện SweetAlert2 -->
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
            --radius-card: 24px;
            --radius-pill: 999px;
        }

        body {
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            background-color: var(--bg-body);
            color: var(--ink-primary);
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .account-wrapper {
            flex: 1 0 auto;
            max-width: 1240px !important;
            padding-top: 40px;
            padding-bottom: 64px;
        }

        .page-header {
            margin-bottom: 28px;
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
            margin-bottom: 10px;
        }

        .page-title {
            font-size: 1.9rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin: 0;
        }

        /* --- CARDS --- */
        .profile-card, .history-card {
            background: var(--bg-surface);
            border-radius: var(--radius-card);
            border: 1px solid var(--border-subtle);
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
            overflow: hidden;
            animation: fadeUp 0.5s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .profile-card {
            padding: 36px 28px;
            text-align: center;
        }

        /* --- PROFILE DETAILS --- */
        .avatar-ring {
            width: 112px;
            height: 112px;
            border-radius: 50%;
            padding: 4px;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            margin: 0 auto 18px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .avatar-img {
            border-radius: 50%;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .user-name {
            font-size: 1.35rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            margin-bottom: 4px;
            color: var(--ink-primary);
        }

        .user-handle {
            color: var(--ink-secondary);
            font-size: 0.9rem;
            font-weight: 500;
            margin-bottom: 24px;
        }

        .info-list {
            text-align: left;
            margin-bottom: 26px;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: 16px;
            padding: 6px 18px;
        }

        .info-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 13px 0;
            border-bottom: 1px solid var(--border-subtle);
            font-size: 0.9rem;
            color: var(--ink-primary);
        }

        .info-item:last-child {
            border-bottom: none;
        }

        .info-icon-wrap {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--ink-primary);
            font-size: 0.95rem;
            flex-shrink: 0;
        }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--ink-primary);
            color: #ffffff;
            border: 1px solid var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 12px 24px;
            font-size: 0.92rem;
            font-weight: 600;
            letter-spacing: 0.01em;
            transition: all 0.25s ease;
            width: 100%;
            text-decoration: none;
            display: inline-block;
        }

        .btn-brand:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
        }

        .btn-outline-custom {
            border: 1px solid var(--border-subtle);
            background-color: var(--bg-surface);
            border-radius: var(--radius-pill);
            color: var(--ink-primary);
            font-weight: 600;
            font-size: 0.8rem;
            padding: 6px 16px;
            transition: all 0.2s ease;
            text-decoration: none;
            display: inline-block;
            white-space: nowrap;
        }

        .btn-outline-custom:hover {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .btn-outline-danger-custom {
            border: 1px solid #fecaca;
            background-color: #fef2f2;
            color: #b91c1c;
            border-radius: var(--radius-pill);
            font-weight: 600;
            font-size: 0.8rem;
            padding: 6px 16px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-outline-danger-custom:hover {
            background-color: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }

        /* --- HISTORY HEADER --- */
        .history-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 22px 28px;
            border-bottom: 1px solid var(--border-subtle);
        }

        .history-title {
            font-size: 1.15rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            color: var(--ink-primary);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* --- TABLE --- */
        .table {
            margin-bottom: 0;
        }

        .table thead th {
            font-weight: 700;
            color: var(--ink-secondary);
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 14px 20px;
            font-size: 0.72rem;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            background-color: var(--bg-subtle);
        }

        .table tbody td {
            padding: 18px 20px;
            vertical-align: middle;
            border-bottom: 1px solid var(--border-subtle);
            font-size: 0.92rem;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .table-hover tbody tr:hover td {
            background-color: #fafafa;
        }

        /* --- BADGES --- */
        .badge-status {
            padding: 5px 12px;
            border-radius: var(--radius-pill);
            font-weight: 600;
            font-size: 0.76rem;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
        }

        .status-pending { background-color: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .status-shipping { background-color: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .status-delivered { background-color: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }
        .status-cancelled { background-color: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }
        .status-default { background-color: var(--bg-subtle); color: var(--ink-secondary); border: 1px solid var(--border-subtle); }

        .empty-orders-box {
            padding: 64px 24px;
            text-align: center;
            color: var(--ink-secondary);
        }

        footer {
            flex-shrink: 0;
        }

        /* Tùy chỉnh Swal */
        .swal2-styled.swal2-confirm { background-color: #dc2626 !important; }
        .swal2-styled.swal2-cancel { background-color: #6e6e73 !important; }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(14px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <jsp:include page="layout/header.jsp"></jsp:include>

    <div class="container account-wrapper">
        <div class="page-header">
            <span class="brand-eyebrow">Technomous</span>
            <h2 class="page-title">Tài khoản của tôi</h2>
        </div>

        <div class="row g-4">

            <!-- CỘT THÔNG TIN CÁ NHÂN -->
            <div class="col-lg-4">
                <div class="profile-card">
                    <div class="avatar-ring">
                        <img src="https://ui-avatars.com/api/?name=${sessionScope.acc.fullname}&background=111111&color=ffffff" class="avatar-img" alt="Avatar">
                    </div>
                    <h4 class="user-name">${sessionScope.acc.fullname}</h4>
                    <p class="user-handle">@${sessionScope.acc.username}</p>

                    <div class="info-list">
                        <div class="info-item">
                            <span class="info-icon-wrap"><i class="bi bi-envelope"></i></span>
                            <span class="text-truncate">${sessionScope.acc.email}</span>
                        </div>
                        <div class="info-item">
                            <span class="info-icon-wrap"><i class="bi bi-telephone"></i></span>
                            <span>${sessionScope.acc.phone}</span>
                        </div>
                        <div class="info-item">
                            <span class="info-icon-wrap"><i class="bi bi-geo-alt"></i></span>
                            <span>${sessionScope.acc.address}</span>
                        </div>
                    </div>

                    <a href="edit_profile.jsp" class="btn-brand">Chỉnh sửa thông tin</a>
                </div>
            </div>

            <!-- CỘT LỊCH SỬ ĐƠN HÀNG -->
            <div class="col-lg-8">
                <div class="history-card">
                    <div class="history-header">
                        <h5 class="history-title">
                            <i class="bi bi-bag-check"></i> Lịch sử đơn hàng
                        </h5>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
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
                                        <td class="fw-bold text-dark">#${o.order_id}</td>
                                        <td class="text-muted">${o.order_date}</td>
                                        <td class="fw-bold text-dark">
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
                                                <a href="order_detail?id=${o.order_id}" class="btn-outline-custom text-center">Chi tiết</a>
                                                <c:if test="${o.status_od == 'Đang chờ xử lý'}">
                                                    <button type="button" onclick="openCancelModal('${o.order_id}')" class="btn-outline-danger-custom">Hủy đơn</button>
                                                </c:if>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>

                                <c:if test="${empty listOrders}">
                                    <tr>
                                        <td colspan="5" class="empty-orders-box">
                                            <i class="bi bi-inbox fs-1 d-block mb-3 opacity-50"></i>
                                            <p class="mb-0 fw-medium">Bạn chưa có đơn hàng nào.</p>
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

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // Sử dụng SweetAlert2 thay cho Bootstrap Modal
        function openCancelModal(orderId) {
            Swal.fire({
                title: 'Xác nhận hủy đơn',
                html: `
                    <p class="mb-3 text-start" style="font-size: 15px;">Bạn đang yêu cầu hủy đơn hàng <strong class="text-dark">#` + orderId + `</strong>.</p>
                    <div class="text-start">
                        <label for="swalCancelReason" class="form-label fw-bold" style="font-size: 14px;">Lý do hủy đơn:</label>
                        <textarea class="form-control shadow-none" id="swalCancelReason" rows="3" style="border-radius: 12px; border: 1px solid #e5e5e7;">Không còn nhu cầu</textarea>
                    </div>
                `,
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#dc2626',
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
                    window.location.href = "cancel-order?id=" + orderId + "&reason=" + encodeURIComponent(finalReason);
                }
            });
        }
    </script>

    <jsp:include page="layout/footer.jsp" />

</body>
</html>