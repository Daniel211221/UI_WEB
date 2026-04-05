<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý danh mục - Technomous Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }
        .main-content { margin-left: 250px; padding: 20px; transition: all 0.3s; }
        .card { border: none; border-radius: 10px; }
        .table thead th { border-top: none; background-color: #f1f3f5; color: #495057; text-transform: uppercase; font-size: 0.8rem; }
        /* CSS hỗ trợ phân cấp bảng */
        .cat-level-1 { font-weight: bold; color: #0d6efd; }
        .cat-level-2 { padding-left: 25px !important; color: #495057; font-weight: 500; }
        .cat-level-3 { padding-left: 50px !important; font-style: italic; color: #6c757d; font-size: 0.9rem; }
        .badge-group { background-color: #e9ecef; color: #495057; font-weight: 500; }
    </style>
</head>
<body>

    <%-- Sidebar --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="category" />
    </jsp:include>

    <div class="main-content">
        <div class="container-fluid">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h3 class="fw-bold text-dark">Quản lý danh mục</h3>
                <button class="btn btn-primary shadow-sm" onclick="prepareAdd()">
                    <i class="bi bi-plus-circle me-2"></i>Thêm danh mục mới
                </button>
            </div>

            <div class="card shadow-sm">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover mb-0">
                            <thead>
                                <tr>
                                    <th class="ps-4">Mã ID</th>
                                    <th>Tên danh mục</th>
                                    <th>ID Cha</th>
                                    <th>Nhóm hiển thị</th>
                                    <th class="text-center">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listC}" var="c">
                                    <tr>
                                        <td class="ps-4 text-muted small">${c.category_id}</td>
                                        <td>
                                            <c:choose>
                                                <%-- Cấp 1: Laptop, Điện thoại... --%>
                                                <c:when test="${c.parent_id == 0 || c.parent_id == null}">
                                                    <span class="cat-level-1">${c.category_name}</span>
                                                </c:when>
                                                <%-- Cấp 2: Laptop Gaming, Điện thoại... (ID < 100) --%>
                                                <c:when test="${c.category_id < 100}">
                                                    <span class="cat-level-2">└─ ${c.category_name}</span>
                                                </c:when>
                                                <%-- Cấp 3: Thương hiệu (ID >= 100) --%>
                                                <c:otherwise>
                                                    <span class="cat-level-3">└─── ${c.category_name}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <small class="text-secondary">
                                                ${c.parent_id == 0 || c.parent_id == null ? "---" : c.parent_id}
                                            </small>
                                        </td>
                                        <td>
                                            <span class="badge badge-group text-dark">
                                                ${c.group_name != null && c.group_name != "" ? c.group_name : "---"}
                                            </span>
                                        </td>
                                        <td class="text-center">
                                            <button class="btn btn-sm btn-outline-info me-1"
                                                    onclick="prepareEdit('${c.category_id}', '${c.category_name}', '${c.parent_id}', '${c.group_name}', '${c.description}')">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>
                                            <a href="category?action=delete&id=${c.category_id}"
                                               class="btn btn-sm btn-outline-danger"
                                               onclick="return confirm('Bạn có chắc chắn muốn xóa danh mục này? Lưu ý: Sản phẩm thuộc danh mục sẽ bị ảnh hưởng!')">
                                                <i class="bi bi-trash"></i>
                                            </a>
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

    <div class="modal fade" id="categoryModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <form action="category" method="post" class="modal-content">
                <input type="hidden" name="mode" id="modalMode" value="add">
                <div class="modal-header border-0">
                    <h5 class="modal-title fw-bold" id="modalTitle">Cập nhật danh mục</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Mã danh mục (ID)</label>
                        <input type="number" name="id" id="catId" class="form-control" required placeholder="Ví dụ: 61">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Tên danh mục</label>
                        <input type="text" name="name" id="catName" class="form-control" required placeholder="Nhập tên danh mục...">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Thuộc danh mục cha</label>
                        <select name="parentId" id="catParent" class="form-select">
                            <option value="0">--- Là danh mục gốc (Cấp 1) ---</option>
                            <c:forEach items="${listC}" var="parentOpt">
                                <%-- Chỉ cho phép chọn Cha là Cấp 1 hoặc Cấp 2 (ID < 100) --%>
                                <c:if test="${parentOpt.category_id < 100}">
                                    <option value="${parentOpt.category_id}">
                                        <c:choose>
                                            <c:when test="${parentOpt.parent_id == 0 || parentOpt.parent_id == null}">
                                                ${parentOpt.category_name} (Cấp 1)
                                            </c:when>
                                            <c:otherwise>
                                                &nbsp;&nbsp;&nbsp;└─ ${parentOpt.category_name} (Cấp 2)
                                            </c:otherwise>
                                        </c:choose>
                                    </option>
                                </c:if>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Tên nhóm hiển thị</label>
                        <input type="text" name="groupName" id="catGroup" class="form-control" placeholder="Ví dụ: LAPTOP">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-bold">Mô tả chi tiết</label>
                        <textarea name="description" id="catDesc" class="form-control" rows="2"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-0">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary px-4">Lưu dữ liệu</button>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const myModal = new bootstrap.Modal(document.getElementById('categoryModal'));

        function prepareAdd() {
            document.getElementById('modalTitle').innerText = "Thêm danh mục mới";
            document.getElementById('modalMode').value = "add";
            document.getElementById('catId').readOnly = false;
            document.getElementById('catId').value = "";
            document.getElementById('catName').value = "";
            document.getElementById('catParent').value = "0";
            document.getElementById('catGroup').value = "";
            document.getElementById('catDesc').value = "";
            myModal.show();
        }

        function prepareEdit(id, name, parent, group, desc) {
            document.getElementById('modalTitle').innerText = "Cập nhật danh mục #" + id;
            document.getElementById('modalMode').value = "edit";
            document.getElementById('catId').value = id;
            document.getElementById('catId').readOnly = true;
            document.getElementById('catName').value = name;

            // Xử lý logic chọn parent_id
            let pVal = (parent === "null" || parent === "" || parent === "0") ? "0" : parent;
            document.getElementById('catParent').value = pVal;

            document.getElementById('catGroup').value = (group === "null" || group === "undefined") ? "" : group;
            document.getElementById('catDesc').value = (desc === "null" || desc === "undefined") ? "" : desc;
            myModal.show();
        }
    </script>
</body>
</html>