<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý danh mục tổng hợp - Technomous Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }
        .main-content { margin-left: 250px; padding: 20px; transition: all 0.3s; }
        .card { border: none; border-radius: 10px; }
        .table thead th { border-top: none; background-color: #f1f3f5; color: #495057; text-transform: uppercase; font-size: 0.8rem; }

        /* Cấu trúc cây sơ đồ trực quan */
        .level-root { font-weight: bold; color: #0d6efd; font-size: 1.05rem; }
        .level-sub-title { padding-left: 25px; color: #6c757d; font-weight: 500; font-size: 0.95rem; }
        .level-item { padding-left: 50px; color: #212529; font-weight: 400; font-size: 0.9rem; }

        .badge-type { font-size: 0.75rem; padding: 3px 8px; }
        .btn-action-group .btn { padding: 2px 6px; font-size: 0.8rem; }
    </style>
</head>
<body>

    <%-- Sidebar layout --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="category" />
    </jsp:include>

    <div class="main-content">
        <div class="container-fluid">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <h3 class="fw-bold text-dark">Quản lý hệ thống danh mục</h3>
                <div class="btn-group">
                    <button class="btn btn-primary shadow-sm" onclick="prepareAdd('category')">
                        <i class="bi bi-plus-circle me-2"></i>Thêm danh mục
                    </button>
                </div>
            </div>

            <div class="card shadow-sm">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead>
                                <tr>
                                    <th style="width: 15%">Mã định danh</th>
                                    <th>Cấu trúc phân cấp thành phần</th>
                                    <th style="width: 20%">Phân loại</th>
                                    <th class="text-center" style="width: 20%">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listC}" var="c">
                                    <tr class="table-light">
                                        <td><strong class="text-primary">CAT-${c.category_id}</strong></td>
                                        <td><span class="level-root"><i class="bi bi-folder2-open me-2"></i>${c.category_name}</span></td>
                                        <td><span class="badge bg-primary badge-type">Danh mục gốc</span></td>
                                        <td class="text-center btn-action-group">
                                            <button class="btn btn-sm btn-outline-info me-1"
                                                    onclick="prepareEdit('category', '${c.category_id}', '${c.category_name}')" title="Sửa danh mục">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>
                                            <form action="category" method="post" class="d-inline"
                                                  onsubmit="return confirm('Xóa danh mục gốc sẽ xóa toàn bộ dữ liệu liên kết! Xác nhận xóa?')">
                                                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                <input type="hidden" name="mode" value="delete">
                                                <input type="hidden" name="type" value="category">
                                                <input type="hidden" name="id" value="${c.category_id}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                                            </form>
                                        </td>
                                    </tr>

                                    <tr>
                                        <td></td>
                                        <td><span class="level-sub-title">├── <i class="bi bi-tags me-1"></i>Thương hiệu</span></td>
                                        <td><span class="text-muted small">Nhóm liên kết</span></td>
                                        <td class="text-center">
                                            <button class="btn btn-xs btn-link text-primary p-0 text-decoration-none"
                                                    onclick="prepareAdd('brand', '${c.category_id}', '${c.category_name}')">
                                                <i class="bi bi-plus-sm"></i> Thêm brand
                                            </button>
                                        </td>
                                    </tr>
                                    <c:forEach items="${c.brands}" var="b">
                                        <tr>
                                            <td><small class="text-secondary">BRD-${b.brand_id}</small></td>
                                            <td><span class="level-item">│&nbsp;&nbsp;&nbsp;├── ${b.brand_name}</span></td>
                                            <td><span class="badge bg-outline-secondary border text-secondary badge-type">Thương hiệu</span></td>
                                            <td class="text-center btn-action-group">
                                                <button class="btn btn-sm btn-outline-info me-1"
                                                        onclick="prepareEdit('brand', '${b.brand_id}', '${b.brand_name}', '${c.category_id}')" title="Sửa tên thương hiệu">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <form action="category" method="post" class="d-inline"
                                                      onsubmit="return confirm('Bạn có chắc chắn muốn xóa thương hiệu này khỏi danh mục?')">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="mode" value="delete">
                                                    <input type="hidden" name="type" value="brand">
                                                    <input type="hidden" name="id" value="${b.brand_id}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:forEach>

                                    <tr>
                                        <td></td>
                                        <td><span class="level-sub-title">└── <i class="bi bi-sliders me-1"></i>Nhu cầu sử dụng</span></td>
                                        <td><span class="text-muted small">Nhóm liên kết</span></td>
                                        <td class="text-center">
                                            <button class="btn btn-xs btn-link text-primary p-0 text-decoration-none"
                                                    onclick="prepareAdd('attribute', '${c.category_id}', '${c.category_name}')">
                                                <i class="bi bi-plus-sm"></i> Thêm nhu cầu
                                            </button>
                                        </td>
                                    </tr>
                                    <c:forEach items="${c.attributes}" var="attr">
                                        <tr>
                                            <td><small class="text-secondary">ATR-${attr.attribute_id}</small></td>
                                            <td><span class="level-item">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;└── ${attr.attribute_name}</span></td>
                                            <td><span class="badge bg-light text-dark border badge-type">Thuộc tính</span></td>
                                            <td class="text-center btn-action-group">
                                                <button class="btn btn-sm btn-outline-info me-1"
                                                        onclick="prepareEdit('attribute', '${attr.attribute_id}', '${attr.attribute_name}', '${c.category_id}')" title="Sửa nhu cầu">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <form action="category" method="post" class="d-inline"
                                                      onsubmit="return confirm('Bạn có chắc chắn muốn xóa nhu cầu sử dụng này?')">
                                                    <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                                    <input type="hidden" name="mode" value="delete">
                                                    <input type="hidden" name="type" value="attribute">
                                                    <input type="hidden" name="id" value="${attr.attribute_id}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:forEach>

                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="universalModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <form action="category" method="post" class="modal-content">
                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                <input type="hidden" name="mode" id="targetMode" value="add">
                <input type="hidden" name="type" id="targetType" value="category">
                <input type="hidden" name="id" id="targetId">
                <input type="hidden" name="categoryId" id="targetCatId">

                <div class="modal-header border-0">
                    <h5 class="modal-title fw-bold" id="modalTitle">Thiết lập dữ liệu</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <div class="mb-3 d-none" id="parentContextDiv">
                        <label class="form-label small text-muted">Thuộc danh mục:</label>
                        <input type="text" id="parentContextName" class="form-control-plaintext fw-bold text-primary padding-0" readonly>
                    </div>

                    <div class="mb-2">
                        <label class="form-label small fw-bold" id="inputLabel">Tên danh mục</label>
                        <input type="text" name="name" id="targetName" class="form-control" required placeholder="Nhập tên dữ liệu...">
                    </div>
                </div>

                <div class="modal-footer border-0">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary px-4">Xác nhận lưu</button>
                </div>
            </form>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const uModal = new bootstrap.Modal(document.getElementById('universalModal'));

        // Hàm bật form Thêm mới dữ liệu linh hoạt dựa vào biến `type`
        function prepareAdd(type, catId = '', catName = '') {
            document.getElementById('targetMode').value = "add";
            document.getElementById('targetType').value = type;
            document.getElementById('targetId').value = "";
            document.getElementById('targetName').value = "";

            if (type === 'category') {
                document.getElementById('modalTitle').innerText = "Thêm danh mục gốc mới";
                document.getElementById('inputLabel').innerText = "Tên danh mục";
                document.getElementById('parentContextDiv').classList.add('d-none');
            } else if (type === 'brand') {
                document.getElementById('modalTitle').innerText = "Thêm Thương hiệu mới";
                document.getElementById('inputLabel').innerText = "Tên thương hiệu (Brand)";
                document.getElementById('targetCatId').value = catId;
                document.getElementById('parentContextName').value = catName;
                document.getElementById('parentContextDiv').classList.remove('d-none');
            } else if (type === 'attribute') {
                document.getElementById('modalTitle').innerText = "Thêm Nhu cầu sử dụng";
                document.getElementById('inputLabel').innerText = "Tên nhu cầu (Attribute)";
                document.getElementById('targetCatId').value = catId;
                document.getElementById('parentContextName').value = catName;
                document.getElementById('parentContextDiv').classList.remove('d-none');
            }
            uModal.show();
        }

        // Hàm bật form Sửa dữ liệu không lo bị lỗi 404 URL
        function prepareEdit(type, id, name, catId = '') {
            document.getElementById('targetMode').value = "edit";
            document.getElementById('targetType').value = type;
            document.getElementById('targetId').value = id;
            document.getElementById('targetName').value = name;
            document.getElementById('targetCatId').value = catId;
            document.getElementById('parentContextDiv').classList.add('d-none');

            if (type === 'category') {
                document.getElementById('modalTitle').innerText = "Cập nhật danh mục gốc #" + id;
                document.getElementById('inputLabel').innerText = "Tên danh mục";
            } else if (type === 'brand') {
                document.getElementById('modalTitle').innerText = "Cập nhật thương hiệu #" + id;
                document.getElementById('inputLabel').innerText = "Tên thương hiệu";
            } else if (type === 'attribute') {
                document.getElementById('modalTitle').innerText = "Cập nhật nhu cầu sử dụng #" + id;
                document.getElementById('inputLabel').innerText = "Tên nhu cầu";
            }
            uModal.show();
        }
    </script>
</body>
</html>