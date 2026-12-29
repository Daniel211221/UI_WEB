<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Sản phẩm - Technomous Admin</title>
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
            --radius-input: 12px;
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
            gap: 16px;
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

        .search-pill-group {
            display: flex;
            align-items: center;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-pill);
            padding: 3px 4px 3px 16px;
            transition: all 0.2s ease;
        }

        .search-pill-group:focus-within {
            background: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }

        .search-pill-group .form-control {
            border: none;
            background: transparent;
            box-shadow: none;
            font-size: 0.88rem;
            padding: 6px 8px 6px 0;
            color: var(--ink-primary);
        }

        .search-pill-group .btn-search {
            background: var(--ink-primary);
            color: #ffffff;
            border: none;
            border-radius: 50%;
            width: 34px;
            height: 34px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            transition: background 0.2s ease;
        }

        .search-pill-group .btn-search:hover {
            background: #2b2b2b;
        }

        /* --- BUTTONS --- */
        .btn-brand {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 9px 20px;
            font-size: 0.88rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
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

        .btn-pill-outline:hover {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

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

        /* --- ALERT --- */
        .alert-custom-success {
            background-color: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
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

        .product-img-stage {
            width: 56px;
            height: 56px;
            border-radius: 12px;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            padding: 4px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .product-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 8px;
        }

        .badge-discount {
            background: var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 4px 10px;
            font-size: 0.74rem;
            font-weight: 700;
        }

        .badge-stock {
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            color: var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 4px 11px;
            font-size: 0.76rem;
            font-weight: 600;
            white-space: nowrap;
        }

        .badge-stock-low {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            border-radius: var(--radius-pill);
            padding: 4px 11px;
            font-size: 0.76rem;
            font-weight: 600;
            white-space: nowrap;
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
            padding: 22px 28px;
            background: var(--bg-surface);
        }

        .modal-title {
            font-weight: 800;
            letter-spacing: -0.02em;
            font-size: 1.2rem;
            color: var(--ink-primary);
        }

        .modal-body {
            padding: 24px 28px;
        }

        .modal-footer {
            border-top: 1px solid var(--border-subtle);
            padding: 16px 28px 22px;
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

        .modal .form-control,
        .modal .form-select {
            border-radius: var(--radius-input);
            padding: 10px 14px;
            font-size: 0.92rem;
            color: var(--ink-primary);
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            transition: all 0.2s ease;
        }

        .modal .form-control:focus,
        .modal .form-select:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }

        .upload-box {
            background: var(--bg-subtle);
            border: 1.5px dashed var(--border-subtle);
            border-radius: 16px;
            padding: 14px 16px;
        }

        .sub-img-row {
            display: flex;
            gap: 10px;
            margin-bottom: 8px;
            align-items: center;
        }

        .preview-upload-img {
            width: 48px;
            height: 48px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid var(--border-subtle);
        }
    </style>
</head>
<body>

<%-- Nạp Sidebar --%>
<jsp:include page="/admin_layout/sidebar.jsp">
    <jsp:param name="active" value="products" />
</jsp:include>

<div class="main-content">

    <div class="page-header">
        <div>
            <span class="brand-eyebrow">Technomous Admin</span>
            <h4 class="page-title"><i class="bi bi-box-seam"></i> Quản lý Sản phẩm</h4>
        </div>

        <div class="d-flex gap-3 align-items-center flex-wrap flex-grow-1 justify-content-end" style="max-width: 560px;">
            <form action="${pageContext.request.contextPath}/admin/products" method="get" class="flex-grow-1" style="min-width: 220px; max-width: 340px;">
                <div class="search-pill-group">
                    <input type="text" name="search" value="${txtS}" class="form-control" placeholder="Tìm tên sản phẩm...">
                    <button class="btn-search" type="submit" title="Tìm kiếm"><i class="bi bi-search"></i></button>
                </div>
            </form>

            <button class="btn-brand" onclick="openAddModal()">
                <i class="bi bi-plus-lg"></i> Thêm Sản Phẩm
            </button>
        </div>
    </div>

    <%-- Thông báo kết quả --%>
    <c:if test="${not empty param.msg}">
        <div class="alert alert-custom-success alert-dismissible fade show mb-4" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i> Thao tác thành công!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <%-- BẢNG DANH SÁCH --%>
    <div class="table-card">
        <div class="table-responsive">
            <table class="table table-hover align-middle text-center">
                <thead>
                    <tr>
                        <th style="width: 80px;">ID</th>
                        <th style="width: 96px;">Hình ảnh</th>
                        <th class="text-start">Tên sản phẩm</th>
                        <th>Giá gốc</th>
                        <th>Giảm giá</th>
                        <th>Giá thực tế</th>
                        <th>Kho</th>
                        <th style="width: 190px;">Hành động</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${listP}" var="p">
                        <tr>
                            <td class="text-muted fw-bold">#${p.product_id}</td>
                            <td>
                                <div class="product-img-stage">
                                    <img src="${pageContext.request.contextPath}/${p.image_url}"
                                         alt="<c:out value='${p.product_name}'/>"
                                         class="product-img"
                                         onerror="this.src='${pageContext.request.contextPath}/images/products/default.png';">
                                </div>
                            </td>
                            <td class="text-start">
                                <div class="fw-bold text-dark"><c:out value="${p.product_name}"/></div>
                                <div class="text-muted small text-truncate" style="max-width: 300px;"><c:out value="${p.description}"/></div>
                            </td>
                            <td class="text-muted fw-medium">
                                <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true" />đ
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${p.discount_percent > 0}">
                                        <span class="badge-discount">-${p.discount_percent}%</span>
                                    </c:when>
                                    <c:otherwise><span class="text-muted">—</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-dark fw-bold">
                                <fmt:formatNumber value="${p.price - (p.price * p.discount_percent / 100)}" type="number" groupingUsed="true" />đ
                            </td>
                            <td>
                                <span class="${p.quantity > 5 ? 'badge-stock' : 'badge-stock-low'}">
                                    ${p.quantity} chiếc
                                </span>
                            </td>
                            <td>
                                <div class="d-flex justify-content-center gap-2">
                                    <button type="button" class="btn-pill-outline btn-edit-trigger"
                                            data-id="${p.product_id}"
                                            data-name="<c:out value='${p.product_name}'/>"
                                            data-price="${p.price}"
                                            data-discount="${p.discount_percent}"
                                            data-quantity="${p.quantity}"
                                            data-image="${p.image_url}"
                                            data-description="<c:out value='${p.description}'/>"
                                            data-category="${p.category_id}"
                                            data-brand="${p.brand_id}"
                                            data-attribute="${p.attribute_id}"
                                            onclick="prepareAndOpenEditModal(this)">
                                        <i class="bi bi-pencil-square"></i> Sửa
                                    </button>
                                    <a href="${pageContext.request.contextPath}/admin/products?action=delete&id=${p.product_id}"
                                       class="btn-pill-danger" onclick="return confirm('Bạn có chắc chắn muốn xóa không?');">
                                        <i class="bi bi-trash"></i> Xóa
                                    </a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<%-- MODAL THÊM SỬA --%>
<div class="modal fade" id="productModal" data-bs-backdrop="static" tabindex="-1" aria-labelledby="modalTitle" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                <div class="modal-header">
                    <h5 class="modal-title" id="modalTitle">Thêm Sản Phẩm Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="mode" id="formMode" value="add">
                    <input type="hidden" name="id" id="productId">

                    <div class="row g-3">
                        <div class="col-md-12">
                            <label class="form-label-custom">Tên sản phẩm</label>
                            <input type="text" name="name" id="pName" class="form-control" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label-custom">Giá bán (VND)</label>
                            <input type="number" id="pPrice" name="price" step="1000" class="form-control" required placeholder="Ví dụ: 35990000">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label-custom">Giảm giá (%)</label>
                            <input type="number" name="discount" id="pDiscount" class="form-control" min="0" max="100" value="0">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label-custom">Số lượng kho</label>
                            <input type="number" name="quantity" id="pQuantity" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label-custom">Danh mục</label>
                            <select name="categoryId" id="pCategory" class="form-select">
                                <c:forEach items="${listC}" var="c">
                                    <option value="${c.category_id}">${c.category_name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label-custom">Thương hiệu</label>
                            <select name="brandId" id="pBrand" class="form-select" required></select>
                        </div>
                        <div class="col-md-12">
                            <label class="form-label-custom">Nhu cầu sử dụng (Thuộc tính)</label>
                            <select name="attributeId" id="pAttribute" class="form-select" required></select>
                        </div>

                        <%-- PHẦN ĐƯỜNG DẪN ẢNH CHÍNH --%>
                        <div class="col-md-12">
                            <label class="form-label-custom">Ảnh chính sản phẩm</label>
                            <div class="upload-box">
                                <div class="d-flex align-items-center gap-3 flex-wrap">
                                    <div class="text-center">
                                        <img src="${pageContext.request.contextPath}/images/products/default.png"
                                             id="pImgPreview"
                                             class="preview-upload-img"
                                             style="width: 76px; height: 76px; object-fit: cover; border-radius: 10px;"
                                             alt="Preview">
                                        <div class="text-muted mt-1" style="font-size: 0.72rem;">Ảnh hiện tại</div>
                                    </div>
                                    <div class="flex-grow-1" style="min-width: 220px;">
                                        <input type="file" name="imageFile" id="pImgFile" class="form-control" accept="image/*" onchange="previewMainImage(this)">
                                        <small class="text-muted d-block mt-2" style="font-size: 0.8rem;">
                                            <i class="bi bi-info-circle me-1"></i>Nếu giữ nguyên ảnh cũ, bạn <strong>không cần</strong> chọn tệp tại đây.
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <%-- PHẦN ĐƯỜNG DẪN ẢNH PHỤ ĐỘNG --%>
                        <div class="col-md-12 mt-2">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <label class="form-label-custom mb-0">Danh sách ảnh phụ (Bộ sưu tập)</label>
                                <button type="button" class="btn-pill-outline" onclick="addSubImageInput()">
                                    <i class="bi bi-plus-circle"></i> Thêm ô tải ảnh mới
                                </button>
                            </div>
                            <div id="subImageContainer" class="p-3 border rounded-4 bg-white" style="min-height: 60px; border-color: var(--border-subtle) !important;"></div>
                        </div>

                        <div class="col-md-12">
                            <label class="form-label-custom">Mô tả sản phẩm</label>
                            <textarea name="description" id="pDesc" class="form-control" rows="3"></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-pill-outline px-4 py-2" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-brand px-4">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    var myModal = new bootstrap.Modal(document.getElementById('productModal'));

    function loadCategoryData(targetBrandId = null, targetAttrId = null) {
        let cateId = document.getElementById("pCategory").value;
        let brandSelect = document.getElementById("pBrand");
        let attributeSelect = document.getElementById("pAttribute");

        if (!cateId) return;

        fetch(`${pageContext.request.contextPath}/load-brands?cid=` + cateId)
            .then(res => res.text())
            .then(htmlData => {
                brandSelect.innerHTML = htmlData;
                if (targetBrandId && targetBrandId !== 'undefined' && targetBrandId !== '') {
                    brandSelect.value = targetBrandId;
                }
            })
            .catch(err => console.error("Lỗi tải thương hiệu:", err));

        fetch(`${pageContext.request.contextPath}/load-attributes?cid=` + cateId)
            .then(res => res.text())
            .then(htmlData => {
                attributeSelect.innerHTML = htmlData;
                if (targetAttrId && targetAttrId !== 'undefined' && targetAttrId !== '') {
                    attributeSelect.value = targetAttrId;
                }
            })
            .catch(err => console.error("Lỗi tải thuộc tính:", err));
    }

    document.getElementById("pCategory").addEventListener("change", function() {
        loadCategoryData();
    });

    function openAddModal() {
        document.getElementById('modalTitle').innerText = "Thêm Sản Phẩm Mới";
        document.getElementById('formMode').value = "add";
        document.getElementById('productId').value = "";
        document.getElementById('pName').value = "";
        document.getElementById('pPrice').value = "";
        document.getElementById('pDiscount').value = "0";
        document.getElementById('pQuantity').value = "";
        document.getElementById('pDesc').value = "";
        document.getElementById("subImageContainer").innerHTML = "";

        let preview = document.getElementById('pImgPreview');
        preview.src = "";
        preview.classList.add('d-none');
        document.getElementById('pImgFile').required = true;

        if(document.getElementById('pCategory').options.length > 0) {
            document.getElementById('pCategory').selectedIndex = 0;
        }
        loadCategoryData();
        myModal.show();
    }

    function prepareAndOpenEditModal(buttonElement) {

        console.log("Button =", buttonElement);

        let id = buttonElement.getAttribute("data-id");
        console.log("ID =", id);

        let name = buttonElement.getAttribute("data-name");
        let price = buttonElement.getAttribute("data-price");
        let discount = buttonElement.getAttribute("data-discount");
        let quantity = buttonElement.getAttribute("data-quantity");
        let img = buttonElement.getAttribute("data-image");
        let desc = buttonElement.getAttribute("data-description");
        let catId = buttonElement.getAttribute("data-category");
        let brandId = buttonElement.getAttribute("data-brand");
        let attrId = buttonElement.getAttribute("data-attribute");

        openEditModal(
            id,
            name,
            price,
            discount,
            quantity,
            img,
            desc,
            catId,
            brandId,
            attrId
        );
    }

    function addSubImageInput(existingUrl = "") {
        let container = document.getElementById("subImageContainer");

        let div = document.createElement("div");
        div.className = "sub-img-row d-flex align-items-center gap-2 mb-2 p-2 border rounded-3 bg-light";

        if (existingUrl !== "") {

            let img = document.createElement("img");
            img.src = "/UI_WEB/" + existingUrl;
            img.className = "preview-upload-img";
            img.style.width = "50px";
            img.style.height = "50px";
            img.style.objectFit = "cover";
            img.style.borderRadius = "8px";

            let input = document.createElement("input");
            input.type = "text";
            input.name = "oldSubImages";
            input.value = existingUrl;
            input.readOnly = true;
            input.className = "form-control form-control-sm";

            let btn = document.createElement("button");
            btn.type = "button";
            btn.className = "btn-pill-danger";
            btn.innerHTML = "Gỡ";
            btn.onclick = function () {
                div.remove();
            };

            div.appendChild(img);
            div.appendChild(input);
            div.appendChild(btn);
        }

        container.appendChild(div);
    }

    function openEditModal(id, name, price, discount, quantity, img, desc, catId, brandId, attrId) {
        console.log("===== OPEN EDIT =====");
        console.log("id =", id);
        document.getElementById('modalTitle').innerText = "Cập Nhật Sản Phẩm #" + id;
        document.getElementById('formMode').value = "edit";
        document.getElementById('productId').value = id;
        document.getElementById('pName').value = name;
        document.getElementById('pPrice').value = Math.round(Number(price));
        document.getElementById('pDiscount').value = discount;
        document.getElementById('pQuantity').value = quantity;
        document.getElementById('pDesc').value = desc;
        document.getElementById('pCategory').value = catId;

        document.getElementById('pImgFile').required = false;
        document.getElementById('pImgFile').value = ""; // Reset trạng thái ô chọn file cũ của lần bấm trước

        let preview = document.getElementById('pImgPreview');
        preview.classList.remove('d-none');
        if (img && img.trim() !== "") {
            preview.src = "${pageContext.request.contextPath}/" + img;
        } else {
            preview.src = "${pageContext.request.contextPath}/images/products/default.png";
        }

        loadCategoryData(brandId, attrId);

        let container = document.getElementById("subImageContainer");
        container.innerHTML = "<div class='text-muted small text-center p-2'><span class='spinner-border spinner-border-sm me-2'></span>Đang tải bộ sưu tập ảnh phụ...</div>";

        fetch(`${pageContext.request.contextPath}/admin/products?action=getSubImages&id=` + id)
            .then(res => res.json())
            .then(images => {
                container.innerHTML = ""; // Xóa dòng chữ Loading đi
                if (images && images.length > 0) {
                    images.forEach(imgUrl => {
                        addSubImageInput(imgUrl);
                    });
                } else {
                    container.innerHTML = "<div class='text-muted small text-center py-2'>Sản phẩm này chưa có ảnh phụ nào.</div>";
                }
            })
            .catch(err => {
                console.error("Lỗi fetch ảnh phụ:", err);
                container.innerHTML = "<div class='text-danger small text-center py-2'>Không thể tải ảnh phụ hoặc phiên làm việc hết hạn.</div>";
            });

        myModal.show();
    }
</script>
</body>
</html>