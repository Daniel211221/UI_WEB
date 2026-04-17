<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${detail.product_name} - Technomous</title>

    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        /* --- THUMBNAIL STYLE --- */
        .thumb-box { transition: all 0.2s ease; border: 2px solid #dee2e6; overflow: hidden; }
        .thumb-box:hover { border-color: #dc3545; transform: translateY(-2px); }
        .active-thumb { border-color: #dc3545 !important; border-width: 2px !important; }

        /* --- BREADCRUMB --- */
        .breadcrumb-item + .breadcrumb-item::before { content: ">"; }

        /* --- HIỆU ỨNG ZOOM --- */
        .img-zoom-container { position: relative; width: 100%; height: 450px; cursor: crosshair; }
        .img-zoom-lens { position: absolute; z-index: 10; width: 180px; height: 180px; background-color: rgba(255, 255, 255, 0.4); border: 1px solid #d4d4d4; display: none; pointer-events: none; }
        .img-zoom-result { position: absolute; top: 0; left: calc(100% + 15px); width: 500px; height: 500px; border: 1px solid #dee2e6; background-color: #fff; background-repeat: no-repeat; z-index: 1000; display: none; box-shadow: 0 10px 30px rgba(0,0,0,0.15); border-radius: 4px; }
        #mainProductImg { width: 100%; height: 100%; object-fit: contain; display: block; transition: opacity 0.3s ease-in-out; }

        /* --- LIGHTBOX STYLE --- */
        .lightbox { display: none; position: fixed; z-index: 9999; padding-top: 50px; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(0,0,0,0.9); justify-content: center; align-items: center; }
        .lightbox-content { margin: auto; display: block; max-width: 80%; max-height: 80vh; object-fit: contain; }
        .close-lightbox { position: absolute; top: 20px; right: 35px; color: #fff; font-size: 40px; font-weight: bold; cursor: pointer; }
        .prev-lightbox, .next-lightbox { cursor: pointer; position: absolute; top: 50%; width: auto; padding: 20px; color: white; font-weight: bold; font-size: 30px; text-decoration: none; user-select: none; }
        .next-lightbox { right: 50px; } .prev-lightbox { left: 50px; }
        .prev-lightbox:hover, .next-lightbox:hover { background-color: rgba(255,255,255,0.1); }

        /* --- SẢN PHẨM TƯƠNG TỰ CARD --- */
        .product-card-hover { transition: all 0.3s ease; }
        .product-card-hover:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1) !important; border: 1px solid #dc3545 !important; }

        .price-section {
            display: flex;
            align-items: baseline;
            flex-wrap: wrap;
            gap: 15px;
        }

        .new-price-detail {
            color: #d70018;
            font-weight: bold;
            margin-bottom: 0;
        }

        .old-price-detail {
            text-decoration: line-through;
            color: #999;
            font-size: 1.1rem;
            font-weight: normal;
        }

    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0" style="font-size: 0.9rem;">
                <li class="breadcrumb-item"><a href="home" class="text-decoration-none text-primary">Trang chủ</a></li>
                <c:forEach items="${breadcrumbList}" var="cat">
                    <li class="breadcrumb-item">
                        <a href="home?cateID=${cat.category_id}" class="text-decoration-none text-primary">
                            ${cat.category_name}
                        </a>
                    </li>
                </c:forEach>
                <li class="breadcrumb-item active text-dark">${detail.product_name}</li>
            </ol>
        </nav>
    </div>

    <div class="container my-4">
        <div class="row">
            <div class="col-md-5 position-relative">
                <div class="img-zoom-container border rounded bg-white mb-3 shadow-sm" id="zoomArea">
                    <div id="lens" class="img-zoom-lens"></div>
                    <img id="mainProductImg"
                         src="${pageContext.request.contextPath}/${detail.image_url}"
                         alt="${detail.product_name}"
                         onclick="openLightbox()">
                </div>
                <div id="myresult" class="img-zoom-result"></div>

                <c:if test="${not empty productImages}">
                    <div class="product-thumbnails d-flex flex-wrap gap-2 justify-content-start">
                        <c:forEach items="${productImages}" var="img" varStatus="status">
                            <div class="thumb-box border rounded p-1 ${status.first ? 'active-thumb' : ''}"
                                 style="width: 75px; height: 75px; cursor: pointer;">
                                <img src="${pageContext.request.contextPath}/${img}"
                                     class="img-fluid h-100 w-100" style="object-fit: cover;"
                                     onclick="changeImage('${pageContext.request.contextPath}/${img}', this, ${status.index})">
                            </div>
                        </c:forEach>
                    </div>
                </c:if>
            </div>

            <div class="col-md-7">
                <h1 class="fw-bold h2">${detail.product_name}</h1>
                <p class="text-muted">Mã sản phẩm: #PROD${detail.product_id}</p>
                <hr>

                <div class="price-section mb-3">
                    <c:choose>
                        <c:when test="${detail.discount_percent > 0}">
                            <div class="w-100"> <div class="sale-badge-detail">
                                    <i class="bi bi-lightning-fill"></i> GIẢM ${detail.discount_percent}%
                                </div>
                            </div>

                            <h3 class="new-price-detail fw-bold display-6">
                                <fmt:formatNumber value="${detail.price * (1 - detail.discount_percent/100)}" pattern="#,###"/>đ
                            </h3>

                            <span class="old-price-detail">
                                <fmt:formatNumber value="${detail.price}" pattern="#,###"/>đ
                            </span>
                        </c:when>
                        <c:otherwise>
                            <h3 class="text-danger fw-bold display-6">
                                <fmt:formatNumber value="${detail.price}" pattern="#,###"/>đ
                            </h3>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="my-4 p-4 bg-light rounded border-start border-danger border-4">
                    <p class="text-dark mb-2 small fw-bold">MÔ TẢ SẢN PHẨM:</p>
                    <p class="mb-0" style="white-space: pre-line; line-height: 1.6;">${detail.description}</p>
                </div>

                <div class="d-flex gap-3">
                    <%--Chỉ gọi tham số productId để đồng bộ với hàm trong header.jsp --%>
                    <a href="javascript:void(0);" onclick="addToCartAsync('${detail.product_id}')" class="btn btn-danger btn-lg px-5 shadow-sm">
                        Thêm vào giỏ hàng
                    </a>
                    <a href="add-to-cart?id=${detail.product_id}&action=buynow" class="btn btn-outline-dark btn-lg px-5">
                        Mua ngay
                    </a>
                </div>
            </div>
        </div>

        <%-- (Phần sản phẩm tương tự) --%>
        <c:if test="${not empty listRelated}">
            <div class="mt-5 pt-4">
                <h4 class="border-start border-danger border-4 ps-2 mb-4 fw-bold">SẢN PHẨM TƯƠNG TỰ</h4>
                <div class="row g-3">
                    <c:forEach items="${listRelated}" var="r">
                        <div class="col-md-3">
                            <div class="card h-100 border-0 shadow-sm p-2 product-card-hover position-relative">
                                <%-- Thêm badge sale nhỏ cho SP tương tự --%>
                                <c:if test="${r.discount_percent > 0}">
                                    <span class="badge bg-warning text-dark position-absolute" style="top:10px; left:10px; z-index:1;">
                                        -${r.discount_percent}%
                                    </span>
                                </c:if>

                                <a href="detail?pid=${r.product_id}">
                                    <img src="${pageContext.request.contextPath}/${r.image_url}" class="card-img-top p-3"
                                         style="height: 180px; object-fit: contain;" alt="${r.product_name}">
                                </a>
                                <div class="card-body text-center">
                                    <h6 class="card-title text-truncate">
                                        <a href="detail?pid=${r.product_id}" class="text-dark text-decoration-none">${r.product_name}</a>
                                    </h6>
                                    <p class="mb-3 d-flex align-items-center justify-content-center gap-2">
                                        <c:choose>
                                            <c:when test="${r.discount_percent > 0}">
                                                <span class="text-danger fw-bold">
                                                    <fmt:formatNumber value="${r.price * (1 - r.discount_percent/100)}" pattern="#,###" />đ
                                                </span>
                                                <span class="text-muted text-decoration-line-through" style="font-size: 0.8rem;">
                                                    <fmt:formatNumber value="${r.price}" pattern="#,###" />đ
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-danger fw-bold">
                                                    <fmt:formatNumber value="${r.price}" pattern="#,###" />đ
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </p>
                                    <a href="detail?pid=${r.product_id}" class="btn btn-sm btn-outline-danger w-100 rounded-pill">Xem chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </c:if>
    </div>

    <%-- (Phần Lightbox giữ nguyên) --%>
    <div id="productLightbox" class="lightbox">
        <span class="close-lightbox" onclick="closeLightbox()">&times;</span>
        <a class="prev-lightbox" onclick="changeLightboxImage(-1)">&#10094;</a>
        <a class="next-lightbox" onclick="changeLightboxImage(1)">&#10095;</a>
        <img class="lightbox-content" id="lightboxImg">
    </div>

<script>
    /* LƯU Ý: Hàm addToCartAsync ĐÃ BỊ XÓA vì đã có trong header.jsp để tránh xung đột */

    // Các script zoom/lightbox giữ nguyên như cũ
    let imageList = [];
    <c:forEach items="${productImages}" var="img">
        imageList.push('${pageContext.request.contextPath}/${img}');
    </c:forEach>
    if(imageList.length === 0) {
        imageList.push(document.getElementById("mainProductImg").src);
    }

    let currentIndex = 0;

    function initZoom() {
        const img = document.getElementById("mainProductImg");
        const lens = document.getElementById("lens");
        const result = document.getElementById("myresult");
        const zoomArea = document.getElementById("zoomArea");
        const zoomLevel = 2.5;

        const moveLens = (e) => {
            lens.style.display = "block";
            result.style.display = "block";
            const rect = img.getBoundingClientRect();
            lens.style.width = (result.offsetWidth / zoomLevel) + "px";
            lens.style.height = (result.offsetHeight / zoomLevel) + "px";
            const cx = result.offsetWidth / lens.offsetWidth;
            const cy = result.offsetHeight / lens.offsetHeight;
            result.style.backgroundImage = "url('" + img.src + "')";
            result.style.backgroundSize = (rect.width * cx) + "px " + (rect.height * cy) + "px";
            let x = e.clientX - rect.left;
            let y = e.clientY - rect.top;
            let lensX = x - (lens.offsetWidth / 2);
            let lensY = y - (lens.offsetHeight / 2);
            if (lensX < 0) lensX = 0;
            if (lensX > rect.width - lens.offsetWidth) lensX = rect.width - lens.offsetWidth;
            if (lensY < 0) lensY = 0;
            if (lensY > rect.height - lens.offsetHeight) lensY = rect.height - lens.offsetHeight;
            lens.style.left = lensX + "px";
            lens.style.top = lensY + "px";
            result.style.backgroundPosition = "-" + (lensX * cx) + "px -" + (lensY * cy) + "px";
        };

        zoomArea.addEventListener("mousemove", moveLens);
        zoomArea.addEventListener("mouseleave", () => {
            lens.style.display = "none";
            result.style.display = "none";
        });
    }

    function changeImage(newSrc, element, index) {
        currentIndex = index;
        const mainImg = document.getElementById('mainProductImg');
        mainImg.style.opacity = '0';
        setTimeout(() => {
            mainImg.src = newSrc;
            mainImg.style.opacity = '1';
        }, 200);
        document.querySelectorAll('.thumb-box').forEach(box => box.classList.remove('active-thumb'));
        element.parentElement.classList.add('active-thumb');
        document.getElementById("myresult").style.backgroundImage = "url('" + newSrc + "')";
    }

    function openLightbox() {
        document.getElementById("productLightbox").style.display = "flex";
        document.getElementById("lightboxImg").src = imageList[currentIndex];
    }

    function closeLightbox() {
        document.getElementById("productLightbox").style.display = "none";
    }

    function changeLightboxImage(step) {
        currentIndex = (currentIndex + step + imageList.length) % imageList.length;
        const newSrc = imageList[currentIndex];
        document.getElementById("lightboxImg").src = newSrc;
        document.getElementById('mainProductImg').src = newSrc;
        const thumbs = document.querySelectorAll('.thumb-box');
        thumbs.forEach(t => t.classList.remove('active-thumb'));
        if(thumbs[currentIndex]) thumbs[currentIndex].classList.add('active-thumb');
    }

    window.addEventListener("load", initZoom);
</script>
</body>
</html>