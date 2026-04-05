<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Khách hàng - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        /* FIX LỖI HIỂN THỊ: Đẩy nội dung sang phải chừa chỗ cho Sidebar */
        .main-content {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
        }

        .card { border: none; border-radius: 12px; }

        .page-header {
            background: white;
            padding: 20px 30px;
            margin: -30px -30px 30px -30px;
            border-bottom: 1px solid #dee2e6;
            box-shadow: 0 2px 4px rgba(0,0,0,0.02);
        }

        .table thead { background-color: #212529; color: white; }
        .badge { font-weight: 500; padding: 0.5em 0.8em; }

        /* Avatar giả lập cho khách hàng */
        .user-avatar {
            width: 35px;
            height: 35px;
            background-color: #e9ecef;
            color: #495057;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            font-weight: bold;
            margin-right: 10px;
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
            <h4 class="m-0 fw-bold text-dark">
                <i class="bi bi-people-fill text-primary me-2"></i>Danh sách Khách hàng & Tài khoản
            </h4>
        </div>

        <div class="card shadow-sm">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-dark text-center">
                        <tr>
                            <th style="width: 70px;">ID</th>
                            <th class="text-start">Thông tin tài khoản</th>
                            <th>Họ Tên</th>
                            <th>Email</th>
                            <th>SĐT</th>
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
                                        <span class="fw-bold">${u.username}</span>
                                    </div>
                                </td>
                                <td>${u.fullname}</td>
                                <td>${u.email}</td>
                                <td>${u.phone}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${u.status_usr == 1}">
                                            <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                <i class="bi bi-check-circle-fill me-1"></i> Hoạt động
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle">
                                                <i class="bi bi-slash-circle-fill me-1"></i> Đã khóa
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:if test="${u.status_usr == 1}">
                                        <a href="block-user?id=${u.user_id}&action=block"
                                           class="btn btn-sm btn-outline-danger px-3"
                                           onclick="return confirm('Bạn có chắc muốn KHÓA tài khoản [${u.username}]?');">
                                            <i class="bi bi-lock-fill"></i> Khóa
                                        </a>
                                    </c:if>
                                    <c:if test="${u.status_usr == 0}">
                                        <a href="block-user?id=${u.user_id}&action=unblock"
                                           class="btn btn-sm btn-success px-3">
                                            <i class="bi bi-unlock-fill"></i> Mở khóa
                                        </a>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>

                <c:if test="${empty listU}">
                    <div class="alert alert-light text-center m-3">Hệ thống chưa có khách hàng nào đăng ký.</div>
                </c:if>
            </div>
        </div>

        <div class="mt-4 text-center text-muted small">
            © 2026 Technomous Admin - Quản lý người dùng và bảo mật
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>