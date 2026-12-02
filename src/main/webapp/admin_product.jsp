<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Sản phẩm - Technomous Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }
        .main-content { margin-left: 250px; padding: 30px; min-height: 100vh; }
        .product-img { width: 50px; height: 50px; object-fit: cover; border-radius: 8px; border: 1px solid #dee2e6; }
        .card { border: none; border-radius: 12px; }
        .page-header { background: white; padding: 20px 30px; margin: -30px -30px 30px -30px; border-bottom: 1px solid #dee2e6; }
        .table thead { background-color: #212529; color: white; }
        .sub-img-row { display: flex; gap: 10px; margin-bottom: 8px; align-items: center; }
        .preview-upload-img { width: 45px; height: 45px; object-fit: cover; border-radius: 5px; border: 1px solid #ddd; }
    </style>
</head>
<body>

<%-- Nạp Sidebar --%>
<jsp:include page="/admin_layout/sidebar.jsp">
    <jsp:param name="active" value="products" />
</jsp:include>

<div class="main-content">

    <div class="page-header d-flex justify-content-between align-items-center">
        <h4 class="m-0 fw-bold text-dark">
            <i class="bi bi-box-seam me-2 text-primary"></i>Quản lý Sản phẩm
        </h4>

        <div class="d-flex gap-3 align-items-center w-50 justify-content-end">
            <form action="${pageContext.request.contextPath}/admin/products" method="get" class="flex-grow-1" style="max-width: 400px;">
                <div class="input-group">
                    <input type="text" name="search" value="${txtS}" class="form-control" placeholder="Nhập tên sản phẩm cần tìm...">
                    <button class="btn btn-primary" type="submit"><i class="bi bi-search"></i></button>
                </div>
            </form>

            <button class="btn btn-success fw-bold text-nowrap" onclick="openAddModal()">
                <i class="bi bi-plus-lg me-1"></i> Thêm Sản Phẩm
            </button>
        </div>
    </div>

    <%-- Thông báo kết quả --%>
    <c:if test="${not empty param.msg}">
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="bi bi-check-circle-fill me-2"></i> Thao tác thành công!
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <%-- BẢNG DANH SÁCH --%>
    <div class="card shadow-sm">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle text-center mb-0">
                    <thead class="table-dark">
                    <tr>
                        <th style="width: 80px;">ID</th>
                        <th style="width: 100px;">Hình ảnh</th>
                        <th class="text-start">Tên sản phẩm</th>
                        <th>Giá gốc</th>
                        <th>Giảm giá</th>
                        <th>Giá thực tế</th>
                        <th>Kho</th>
                        <th style="width: 180px;">Hành động</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${listP}" var="p">
                        <tr>
                            <td class="text-muted fw-bold">#${p.product_id}</td>
                            <td>
                                <img src="${pageContext.request.contextPath}/${p.image_url}" alt="<c:out value='${p.product_name}'/>" class="product-img" onerror="this.src='${pageContext.request.contextPath}/images/products/default.png';">
                            </td>
                            <td class="text-start">
                                <div class="fw-bold text-primary"><c:out value="${p.product_name}"/></div>
                                <div class="text-muted small text-truncate" style="max-width: 300px;"><c:out value="${p.description}"/></div>
                            </td>
                            <td class="text-dark fw-bold">
                                <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true" />đ
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${p.discount_percent > 0}">
                                        <span class="badge bg-danger rounded-pill">-${p.discount_percent}%</span>
                                    </c:when>
                                    <c:otherwise><span class="text-muted">-</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-danger fw-bold">
                                <fmt:formatNumber value="${p.price - (p.price * p.discount_percent / 100)}" type="number" groupingUsed="true" />đ
                            </td>
                            <td>
                                <span class="badge ${p.quantity > 5 ? 'bg-light text-dark border' : 'bg-danger-subtle text-danger'}">
                                    ${p.quantity} chiếc
                                </span>
                            </td>
                            <td>
                                <div class="btn-group">
                                    <button class="btn btn-sm btn-outline-primary px-3 btn-edit-trigger"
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
                                    <form action="${pageContext.request.contextPath}/admin/products" method="post" class="d-inline"
                                          onsubmit="return confirm('Bạn có chắc chắn muốn xóa không?');">
                                        <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                                        <input type="hidden" name="mode" value="delete">
                                        <input type="hidden" name="id" value="${p.product_id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger px-3"><i class="bi bi-trash"></i> Xóa</button>
                                    </form>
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

<%-- MODAL THÊM SỬA --%>
<div class="modal fade" id="productModal" data-bs-backdrop="static" tabindex="-1" aria-labelledby="modalTitle" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                <input type="hidden" name="_csrf" value="${sessionScope.CSRF_TOKEN}">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="modalTitle">Thêm Sản Phẩm Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="mode" id="formMode" value="add">
                    <input type="hidden" name="id" id="productId">

                    <div class="row g-3">
                        <div class="col-md-12">
                            <label class="form-label fw-bold">Tên sản phẩm</label>
                            <input type="text" name="name" id="pName" class="form-control" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Giá bán (VND)</label>
                            <input type="number" id="pPrice" name="price" step="1000" class="form-control" required placeholder="Ví dụ: 35990000">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Giảm giá (%)</label>
                            <input type="number" name="discount" id="pDiscount" class="form-control" min="0" max="100" value="0">
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold">Số lượng kho</label>
                            <input type="number" name="quantity" id="pQuantity" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Danh mục</label>
                            <select name="categoryId" id="pCategory" class="form-select">
                                <c:forEach items="${listC}" var="c">
                                    <option value="${c.category_id}">${c.category_name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Thương hiệu</label>
                            <select name="brandId" id="pBrand" class="form-select" required></select>
                        </div>
                        <div class="col-md-12">
                            <label class="form-label fw-bold">Nhu cầu sử dụng (Thuộc tính)</label>
                            <select name="attributeId" id="pAttribute" class="form-select" required></select>
                        </div>

                        <%-- PHẦN ĐƯỜNG DẪN ẢNH CHÍNH --%>
                        <div class="col-md-12">
                            <label class="form-label fw-bold text-primary">Ảnh chính sản phẩm</label>
                            <div class="card p-2 bg-light border-dashed">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="text-center">
                                        <img src="${pageContext.request.contextPath}/images/products/default.png"
                                             id="pImgPreview"
                                             class="preview-upload-img style-thumbnail shadow-sm"
                                             style="width: 80px; height: 80px; object-fit: cover; border-radius: 8px;"
                                             alt="Preview">
                                        <div class="small text-muted mt-1">Ảnh hiện tại</div>
                                    </div>
                                    <div class="flex-grow-1">
                                        <input type="file" name="imageFile" id="pImgFile" class="form-control" accept="image/*" onchange="previewMainImage(this)">
                                        <small class="text-muted d-block mt-1">
                                            <i class="bi bi-info-circle-fill text-warning"></i> Nếu giữ nguyên ảnh cũ, bạn <strong>không cần</strong> chọn tệp tại đây.
                                        </small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <%-- PHẦN ĐƯỜNG DẪN ẢNH PHỤ ĐỘNG --%>
                        <div class="col-md-12 mt-3">
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <label class="form-label fw-bold text-success mb-0">Danh sách ảnh phụ (Bộ sưu tập)</label>
                                <button type="button" class="btn btn-sm btn-success" onclick="addSubImageInput()">
                                    <i class="bi bi-plus-circle-fill"></i> Thêm ô tải ảnh mới
                                </button>
                            </div>
                            <div id="subImageContainer" class="p-2 border rounded bg-white" style="min-height: 60px;"></div>
                        </div>

                        <div class="col-md-12">
                            <label class="form-label fw-bold">Mô tả sản phẩm</label>
                            <textarea name="description" id="pDesc" class="form-control" rows="3"></textarea>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary fw-bold">Lưu thay đổi</button>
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
        div.className = "sub-img-row d-flex align-items-center gap-2 mb-2 p-1 border rounded bg-light";

        if (existingUrl !== "") {

            let img = document.createElement("img");
            img.src = "/UI_WEB/" + existingUrl;
            img.className = "preview-upload-img";
            img.style.width = "50px";
            img.style.height = "50px";
            img.style.objectFit = "cover";
            img.style.borderRadius = "5px";

            let input = document.createElement("input");
            input.type = "text";
            input.name = "oldSubImages";
            input.value = existingUrl;
            input.readOnly = true;
            input.className = "form-control form-control-sm";

            let btn = document.createElement("button");
            btn.type = "button";
            btn.className = "btn btn-sm btn-danger";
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