<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Khách hàng & Tài khoản - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        /* Đẩy nội dung sang phải chừa chỗ cho Sidebar */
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

        /* Avatar đại diện ngắn cho người dùng */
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

        <%-- THÔNG BÁO LỖI / THÀNH CÔNG (NẾU CÓ) --%>
        <c:if test="${param.error == 'unauthorized'}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> <strong>Thất bại!</strong> Bạn không có đủ quyền hạn để thực hiện thao tác trên tài khoản này.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'self_action'}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-diamond-fill me-2"></i> <strong>Không hợp lệ!</strong> Bạn không thể tự khóa hoặc mở khóa tài khoản của chính mình.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>
        <c:if test="${param.error == 'self_role_change'}">
            <div class="alert alert-warning alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-diamond-fill me-2"></i> <strong>Không hợp lệ!</strong> Bạn không thể tự thay đổi vai trò (Role) của chính mình.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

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
                            <th style="width: 145px;">Vai trò</th>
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

                                <%-- 1. HIỂN THỊ / CẬP NHẬT VAI TRÒ (ROLE) --%>
                                <td>
                                    <c:choose>
                                        <%-- Nếu người dùng hiện tại là ADMIN (role_id == 1) và DÒNG NÀY KHÔNG PHẢI LÀ CHÍNH HỌ --%>
                                        <c:when test="${sessionScope.acc.role_id == 1 && u.user_id != sessionScope.acc.user_id}">
                                            <form action="update-role" method="post" class="m-0">
                                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                <input type="hidden" name="userId" value="${u.user_id}" />
                                                <select name="roleId" class="form-select form-select-sm text-center fw-bold border-secondary-subtle" onchange="this.form.submit()">
                                                    <option value="0" ${u.role_id == 0 ? 'selected' : ''}>Khách hàng</option>
                                                    <option value="2" ${u.role_id == 2 ? 'selected' : ''}>Quản lý</option>
                                                    <option value="1" ${u.role_id == 1 ? 'selected' : ''}>Admin</option>
                                                </select>
                                            </form>
                                        </c:when>

                                        <%-- Ngược lại (Là Quản lý HOẶC là chính bản thân Admin): Chỉ hiển thị Badge tĩnh --%>
                                        <c:otherwise>
                                            <c:choose>
                                                <c:when test="${u.role_id == 1}">
                                                    <span class="badge bg-danger text-white"><i class="bi bi-shield-lock-fill me-1"></i> Admin</span>
                                                </c:when>
                                                <c:when test="${u.role_id == 2}">
                                                    <span class="badge bg-warning text-dark"><i class="bi bi-person-badge-fill me-1"></i> Quản lý</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary text-white"><i class="bi bi-person-fill me-1"></i> Khách hàng</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <%-- 2. TRẠNG THÁI TÀI KHOẢN --%>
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

                                <%-- 3. HÀNH ĐỘNG KHÓA / MỞ KHÓA (KIỂM TRA QUYỀN HẠN TỰ ĐỘNG) --%>
                                <td>
                                    <%-- Tính toán xem tài khoản đang đăng nhập có quyền thao tác trên dòng này không --%>
                                    <c:set var="canManage" value="false" />
                                    <%-- Admin (1) được quyền khóa/mở khóa mọi người trừ chính mình --%>
                                    <c:if test="${sessionScope.acc.role_id == 1 && u.user_id != sessionScope.acc.user_id}">
                                        <c:set var="canManage" value="true" />
                                    </c:if>
                                    <%-- Quản lý (2) chỉ được quyền khóa/mở khóa Khách hàng (0) --%>
                                    <c:if test="${sessionScope.acc.role_id == 2 && u.role_id == 0}">
                                        <c:set var="canManage" value="true" />
                                    </c:if>

                                    <c:choose>
                                        <c:when test="${canManage}">
                                            <c:if test="${u.status_usr == 1}">
                                                <form action="block-user" method="post" class="d-inline"
                                                      onsubmit="return confirm('Bạn có chắc muốn KHÓA tài khoản [${u.username}]?');">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.user_id}">
                                                    <input type="hidden" name="action" value="block">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger px-3"><i class="bi bi-lock-fill"></i> Khóa</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${u.status_usr == 0}">
                                                <form action="block-user" method="post" class="d-inline"
                                                      onsubmit="return confirm('Bạn có chắc muốn MỞ KHÓA tài khoản [${u.username}]?');">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="id" value="${u.user_id}">
                                                    <input type="hidden" name="action" value="unblock">
                                                    <button type="submit" class="btn btn-sm btn-success px-3"><i class="bi bi-unlock-fill"></i> Mở khóa</button>
                                                </form>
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
                    <div class="alert alert-light text-center m-3">Hệ thống chưa có tài khoản nào.</div>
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