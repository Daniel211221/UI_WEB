<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý danh mục tổng hợp - Technomous Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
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
            --radius-input: 12px;
            --radius-pill: 999px;
        }

        body {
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

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 9px 22px;
            font-size: 0.88rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.25s ease;
        }

        .btn-brand:hover {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(0, 0, 0, 0.12);
        }

        .btn-pill-outline {
            background-color: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 4px 12px;
            font-size: 0.78rem;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.2s ease;
        }

        .btn-pill-outline:hover {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .btn-icon-edit {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: var(--bg-surface);
            color: var(--ink-primary);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 0.82rem;
            transition: all 0.2s ease;
        }

        .btn-icon-edit:hover {
            background: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .btn-icon-delete {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            border: 1px solid #fecaca;
            background: #fef2f2;
            color: #b91c1c;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 0.82rem;
            text-decoration: none;
            transition: all 0.2s ease;
        }

        .btn-icon-delete:hover {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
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
            padding: 15px 20px;
            white-space: nowrap;
        }

        .table tbody td {
            padding: 13px 20px;
            vertical-align: middle;
            border-bottom: 1px solid #f0f0f2;
            font-size: 0.9rem;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .row-root td {
            background-color: #fafafa;
            border-top: 1px solid var(--border-subtle);
            border-bottom: 1px solid var(--border-subtle);
            padding-top: 15px;
            padding-bottom: 15px;
        }

        /* Cấu trúc cây sơ đồ trực quan */
        .level-root {
            font-weight: 700;
            color: var(--ink-primary);
            font-size: 1rem;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .level-sub-title {
            padding-left: 22px;
            color: var(--ink-secondary);
            font-weight: 600;
            font-size: 0.88rem;
        }

        .level-item {
            padding-left: 48px;
            color: var(--ink-primary);
            font-weight: 500;
            font-size: 0.88rem;
        }

        /* --- BADGES --- */
        .badge-root {
            background: var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 4px 12px;
            font-size: 0.72rem;
            font-weight: 600;
            letter-spacing: 0.02em;
        }

        .badge-brand {
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            color: var(--ink-secondary);
            border-radius: var(--radius-pill);
            padding: 4px 11px;
            font-size: 0.72rem;
            font-weight: 600;
        }

        .badge-attr {
            background: var(--bg-surface);
            border: 1px solid #d1d1d6;
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 4px 11px;
            font-size: 0.72rem;
            font-weight: 600;
        }

        /* --- MODAL --- */
        .modal-content {
            border: 1px solid var(--border-subtle);
            border-radius: 24px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.14);
        }

        .modal-header {
            border-bottom: 1px solid var(--border-subtle);
            padding: 22px 26px;
            background: var(--bg-surface);
        }

        .modal-title {
            font-weight: 800;
            letter-spacing: -0.02em;
            font-size: 1.15rem;
            color: var(--ink-primary);
        }

        .modal-body {
            padding: 24px 26px;
        }

        .modal-footer {
            border-top: 1px solid var(--border-subtle);
            padding: 16px 26px 22px;
            gap: 10px;
        }

        .form-label-custom {
            font-size: 0.76rem;
            font-weight: 700;
            letter-spacing: 0.04em;
            text-transform: uppercase;
            color: var(--ink-primary);
            margin-bottom: 6px;
            display: block;
        }

        .modal .form-control {
            border-radius: var(--radius-input);
            padding: 11px 15px;
            font-size: 0.93rem;
            color: var(--ink-primary);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            transition: all 0.2s ease;
        }

        .modal .form-control:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }
    </style>
</head>
<body>

    <%-- Sidebar layout --%>
    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="category" />
    </jsp:include>

    <div class="main-content">
        <div class="page-header">
            <div>
                <span class="brand-eyebrow">Technomous Admin</span>
                <h3 class="page-title"><i class="bi bi-diagram-3"></i> Quản lý hệ thống danh mục</h3>
            </div>
            <button class="btn-brand" onclick="prepareAdd('category')">
                <i class="bi bi-plus-circle"></i> Thêm danh mục
            </button>
        </div>

        <div class="table-card">
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead>
                        <tr>
                            <th style="width: 15%">Mã định danh</th>
                            <th>Cấu trúc phân cấp thành phần</th>
                            <th style="width: 18%">Phân loại</th>
                            <th class="text-center" style="width: 20%">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${listC}" var="c">
                            <tr class="row-root">
                                <td><strong class="text-dark">CAT-${c.category_id}</strong></td>
                                <td><span class="level-root"><i class="bi bi-folder2-open"></i>${c.category_name}</span></td>
                                <td><span class="badge-root">Danh mục gốc</span></td>
                                <td class="text-center">
                                    <div class="d-inline-flex align-items-center gap-2">
                                        <button class="btn-icon-edit"
                                                onclick="prepareEdit('category', '${c.category_id}', '${c.category_name}')" title="Sửa danh mục">
                                            <i class="bi bi-pencil-square"></i>
                                        </button>
                                        <a href="category?action=delete&type=category&id=${c.category_id}" class="btn-icon-delete"
                                           onclick="return confirm('Xóa danh mục gốc sẽ xóa toàn bộ dữ liệu liên kết! Xác nhận xóa?')" title="Xóa danh mục">
                                            <i class="bi bi-trash"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>

                            <tr>
                                <td></td>
                                <td><span class="level-sub-title">├── <i class="bi bi-tags me-1"></i>Thương hiệu</span></td>
                                <td><span class="text-muted small">Nhóm liên kết</span></td>
                                <td class="text-center">
                                    <button class="btn-pill-outline"
                                            onclick="prepareAdd('brand', '${c.category_id}', '${c.category_name}')">
                                        <i class="bi bi-plus"></i> Thêm brand
                                    </button>
                                </td>
                            </tr>
                            <c:forEach items="${c.brands}" var="b">
                                <tr>
                                    <td><small class="text-muted fw-medium">BRD-${b.brand_id}</small></td>
                                    <td><span class="level-item">│   ├── ${b.brand_name}</span></td>
                                    <td><span class="badge-brand">Thương hiệu</span></td>
                                    <td class="text-center">
                                        <div class="d-inline-flex align-items-center gap-2">
                                            <button class="btn-icon-edit"
                                                    onclick="prepareEdit('brand', '${b.brand_id}', '${b.brand_name}', '${c.category_id}')" title="Sửa tên thương hiệu">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <a href="category?action=delete&type=brand&id=${b.brand_id}" class="btn-icon-delete"
                                               onclick="return confirm('Bạn có chắc chắn muốn xóa thương hiệu này khỏi danh mục?')" title="Xóa thương hiệu">
                                                <i class="bi bi-trash"></i>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>

                            <tr>
                                <td></td>
                                <td><span class="level-sub-title">└── <i class="bi bi-sliders me-1"></i>Nhu cầu sử dụng</span></td>
                                <td><span class="text-muted small">Nhóm liên kết</span></td>
                                <td class="text-center">
                                    <button class="btn-pill-outline"
                                            onclick="prepareAdd('attribute', '${c.category_id}', '${c.category_name}')">
                                        <i class="bi bi-plus"></i> Thêm nhu cầu
                                    </button>
                                </td>
                            </tr>
                            <c:forEach items="${c.attributes}" var="attr">
                                <tr>
                                    <td><small class="text-muted fw-medium">ATR-${attr.attribute_id}</small></td>
                                    <td><span class="level-item">      └── ${attr.attribute_name}</span></td>
                                    <td><span class="badge-attr">Thuộc tính</span></td>
                                    <td class="text-center">
                                        <div class="d-inline-flex align-items-center gap-2">
                                            <button class="btn-icon-edit"
                                                    onclick="prepareEdit('attribute', '${attr.attribute_id}', '${attr.attribute_name}', '${c.category_id}')" title="Sửa nhu cầu">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <a href="category?action=delete&type=attribute&id=${attr.attribute_id}" class="btn-icon-delete"
                                               onclick="return confirm('Bạn có chắc chắn muốn xóa nhu cầu sử dụng này?')" title="Xóa nhu cầu">
                                                <i class="bi bi-trash"></i>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>

                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="modal fade" id="universalModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <form action="category" method="post" class="modal-content">
                <input type="hidden" name="mode" id="targetMode" value="add">
                <input type="hidden" name="type" id="targetType" value="category">
                <input type="hidden" name="id" id="targetId">
                <input type="hidden" name="categoryId" id="targetCatId">

                <div class="modal-header">
                    <h5 class="modal-title" id="modalTitle">Thiết lập dữ liệu</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <div class="mb-3 d-none" id="parentContextDiv">
                        <label class="form-label-custom text-muted">Thuộc danh mục</label>
                        <input type="text" id="parentContextName" class="form-control-plaintext fw-bold text-dark py-0" readonly>
                    </div>

                    <div class="mb-2">
                        <label class="form-label-custom" id="inputLabel">Tên danh mục</label>
                        <input type="text" name="name" id="targetName" class="form-control" required placeholder="Nhập tên dữ liệu...">
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn-pill-outline px-4 py-2" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-brand px-4">Xác nhận lưu</button>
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