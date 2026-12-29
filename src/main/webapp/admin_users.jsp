<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Khách hàng & Tài khoản - Admin</title>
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
            --radius-pill: 999px;
        }

        body {
            min-height: 100vh;
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .main-content {
            margin-left: 250px;
            padding: 32px;
            min-height: 100vh;
            transition: all 0.3s;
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
        .alert-custom-danger {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: 14px;
            font-size: 0.9rem;
            font-weight: 500;
            padding: 14px 18px;
        }

        .alert-custom-warning {
            background-color: #fffbeb;
            border: 1px solid #fde68a;
            color: #b45309;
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
            padding: 16px;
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

        /* --- USER AVATAR --- */
        .user-avatar {
            width: 36px;
            height: 36px;
            background-color: var(--ink-primary);
            color: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            font-weight: 700;
            font-size: 0.85rem;
            margin-right: 12px;
            flex-shrink: 0;
        }

        /* --- ROLE SELECT --- */
        .role-select {
            border-radius: var(--radius-pill);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            font-size: 0.82rem;
            font-weight: 600;
            padding: 5px 28px 5px 12px;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .role-select:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }

        /* --- BADGES --- */
        .badge-pill-custom {
            padding: 5px 12px;
            border-radius: var(--radius-pill);
            font-weight: 600;
            font-size: 0.76rem;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            white-space: nowrap;
        }

        .badge-admin { background-color: var(--ink-primary); color: #ffffff; }
        .badge-manager { background-color: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .badge-customer { background-color: var(--bg-subtle); color: var(--ink-secondary); border: 1px solid var(--border-subtle); }

        .status-active { background-color: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }
        .status-blocked { background-color: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

        /* --- ACTION BUTTONS --- */
        .btn-pill-danger {
            background-color: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-pill);
            padding: 5px 14px;
            font-size: 0.8rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-pill-danger:hover {
            background-color: #dc2626;
            border-color: #dc2626;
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
            display: inline-flex;
            align-items: center;
            gap: 5px;
            transition: all 0.2s ease;
            white-space: nowrap;
        }

        .btn-pill-success:hover {
            background-color: #15803d;
            border-color: #15803d;
            color: #ffffff;
        }

        .empty-state {
            padding: 56px 24px;
            text-align: center;
            color: var(--ink-secondary);
        }

        .admin-footer {
            margin-top: 28px;
            text-align: center;
            color: var(--ink-muted);
            font-size: 0.82rem;
        }
    </style>
</head>
<body>

    <%-- SIDEBAR NHÚNG VÀO --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="users" />
    </jsp:include>

    <%-- NỘI DUNG CHÍNH --%>
    <div class="main-content">

        <div class="page-header">
            <div>
                <span class="brand-eyebrow">Technomous Admin</span>
                <h4 class="page-title">
                    <i class="bi bi-people"></i> Danh sách Khách hàng & Tài khoản
                </h4>
            </div>
            <div class="total-count-pill">
                Tổng số: <strong>${listU.size()}</strong>
            </div>
        </div>

        <%-- THÔNG BÁO LỖI / THÀNH CÔNG (NẾU CÓ) --%>
        <c:if test="${param.error == 'unauthorized'}">
            <div class="alert alert-custom-danger alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> <strong>Thất bại!</strong> Bạn không có đủ quyền hạn để thực hiện thao tác trên tài khoản này.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'self_action'}">
            <div class="alert alert-custom-warning alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-exclamation-diamond-fill me-2"></i> <strong>Không hợp lệ!</strong> Bạn không thể tự khóa hoặc mở khóa tài khoản của chính mình.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'self_role_change'}">
            <div class="alert alert-custom-warning alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-exclamation-diamond-fill me-2"></i> <strong>Không hợp lệ!</strong> Bạn không thể tự thay đổi vai trò (Role) của chính mình.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <div class="table-card">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="text-center">
                        <tr>
                            <th style="width: 70px;">ID</th>
                            <th class="text-start">Thông tin tài khoản</th>
                            <th>Họ Tên</th>
                            <th>Email</th>
                            <th>SĐT</th>
                            <th style="width: 155px;">Vai trò</th>
                            <th>Trạng thái</th>
                            <th>Hành động</th>
                        </tr>
                    </thead>
                    <tbody class="text-center">
                        <c:forEach items="${listU}" var="u">
                            <tr>
                                <td class="text-muted fw-bold">#${u.user_id}</td>
                                <td class="text-start">
                                    <div class="d-flex align-items-center">
                                        <div class="user-avatar">${u.username.substring(0,1).toUpperCase()}</div>
                                        <span class="fw-bold text-dark">${u.username}</span>
                                    </div>
                                </td>
                                <td class="fw-medium">${u.fullname}</td>
                                <td class="text-muted">${u.email}</td>
                                <td class="text-muted">${u.phone}</td>

                                <%-- 1. HIỂN THỊ / CẬP NHẬT VAI TRÒ (ROLE) --%>
                                <td>
                                    <c:choose>
                                        <c:when test="${sessionScope.acc.role_id == 1 && u.user_id != sessionScope.acc.user_id}">
                                            <form action="update-role" method="post" class="m-0">
                                                <input type="hidden" name="userId" value="${u.user_id}" />
                                                <select name="roleId" class="form-select form-select-sm role-select text-center shadow-none" onchange="this.form.submit()">
                                                    <option value="0" ${u.role_id == 0 ? 'selected' : ''}>Khách hàng</option>
                                                    <option value="2" ${u.role_id == 2 ? 'selected' : ''}>Quản lý</option>
                                                    <option value="1" ${u.role_id == 1 ? 'selected' : ''}>Admin</option>
                                                </select>
                                            </form>
                                        </c:when>

                                        <c:otherwise>
                                            <c:choose>
                                                <c:when test="${u.role_id == 1}">
                                                    <span class="badge-pill-custom badge-admin"><i class="bi bi-shield-lock-fill"></i> Admin</span>
                                                </c:when>
                                                <c:when test="${u.role_id == 2}">
                                                    <span class="badge-pill-custom badge-manager"><i class="bi bi-person-badge-fill"></i> Quản lý</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge-pill-custom badge-customer"><i class="bi bi-person-fill"></i> Khách hàng</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <%-- 2. TRẠNG THÁI TÀI KHOẢN --%>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.status_usr == 1}">
                                            <span class="badge-pill-custom status-active">
                                                <i class="bi bi-check-circle-fill"></i> Hoạt động
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge-pill-custom status-blocked">
                                                <i class="bi bi-slash-circle-fill"></i> Đã khóa
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <%-- 3. HÀNH ĐỘNG KHÓA / MỞ KHÓA (KIỂM TRA QUYỀN HẠN TỰ ĐỘNG) --%>
                                <td>
                                    <c:set var="canManage" value="false" />
                                    <c:if test="${sessionScope.acc.role_id == 1 && u.user_id != sessionScope.acc.user_id}">
                                        <c:set var="canManage" value="true" />
                                    </c:if>
                                    <c:if test="${sessionScope.acc.role_id == 2 && u.role_id == 0}">
                                        <c:set var="canManage" value="true" />
                                    </c:if>

                                    <c:choose>
                                        <c:when test="${canManage}">
                                            <c:if test="${u.status_usr == 1}">
                                                <a href="block-user?id=${u.user_id}&action=block"
                                                   class="btn-pill-danger"
                                                   onclick="return confirm('Bạn có chắc muốn KHÓA tài khoản [${u.username}]?');">
                                                    <i class="bi bi-lock-fill"></i> Khóa
                                                </a>
                                            </c:if>
                                            <c:if test="${u.status_usr == 0}">
                                                <a href="block-user?id=${u.user_id}&action=unblock"
                                                   class="btn-pill-success"
                                                   onclick="return confirm('Bạn có chắc muốn MỞ KHÓA tài khoản [${u.username}]?');">
                                                    <i class="bi bi-unlock-fill"></i> Mở khóa
                                                </a>
                                            </c:if>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small fst-italic"><i class="bi bi-shield-x me-1"></i>Không thể thao tác</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <c:if test="${empty listU}">
                <div class="empty-state">
                    <i class="bi bi-people opacity-25 d-block mb-3" style="font-size: 3.5rem;"></i>
                    <p class="mb-0 fw-medium">Hệ thống chưa có tài khoản nào.</p>
                </div>
            </c:if>
        </div>

        <div class="admin-footer">
            © 2026 Technomous Admin - Quản lý người dùng và bảo mật
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>