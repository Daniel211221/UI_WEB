<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>


<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Technomous - Thế giới đồ công nghệ</title>

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <!-- Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Swiper Slider -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.css" />

    <style>
        /* --- THIẾT LẬP CHUNG (TYPOGRAPHY & COLOR) --- */
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            font-size: 14px;
            background-color: #f4f7f6;
            margin: 0;
            padding: 0;
            color: #4a4a4a;
        }

        h1, h2, h3, h4, h5, h6, .card-title, .fw-bold {
            color: #333333 !important;
        }

        @media (min-width: 1200px) {
            .container { max-width: 1200px !important; }
        }

        /* --- MÀU CHỦ ĐẠO: XANH CÔNG NGHỆ --- */
        .text-primary, .text-danger { color: #007bff !important; }
        .bg-primary, .bg-danger { background-color: #007bff !important; }
        .border-primary, .border-danger { border-color: #007bff !important; }

        .btn-primary, .btn-danger {
            background-color: #007bff !important;
            border-color: #007bff !important;
            color: #ffffff !important;
        }
        .btn-primary:hover, .btn-danger:hover {
            background-color: #0056b3 !important;
            border-color: #0056b3 !important;
        }
        .btn-outline-primary, .btn-outline-danger {
            color: #007bff !important;
            border-color: #007bff !important;
        }
        .btn-outline-primary:hover, .btn-outline-danger:hover {
            background-color: #007bff !important;
            color: #ffffff !important;
        }

        /* --- TIÊU ĐỀ MỤC --- */
        .category-header h4, .section-title h4 {
            font-size: 0.95rem !important;
            letter-spacing: 0.5px;
        }
        .category-header { border-left: 4px solid #007bff; padding-left: 12px; }
        .section-title { border-left: 4px solid #007bff; padding-left: 12px; margin-top: 30px; margin-bottom: 15px; }

        /* --- DESIGN Ô SẢN PHẨM MỚI --- */
        .product-card-custom {
            cursor: pointer;
            font-size: 13px;
            border-radius: 8px !important;
            transition: transform 0.2s, box-shadow 0.2s, opacity 0.2s;
            background: #ffffff;
        }
        .product-card-custom:hover {
            transform: translateY(-3px);
            box-shadow: 0 .5rem 1rem rgba(0,0,0,.15) !important;
        }
        .product-price-custom {
            font-size: 14px !important;
            font-weight: 700;
            color: #007bff !important;
        }

        /* CLASS DÙNG CHO SẢN PHẨM HẾT HÀNG */
        .product-out-of-stock {
            opacity: 0.75;
        }

        /* GRID HỆ THỐNG SẢN PHẨM */
        .all-products-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 10px;
            padding: 10px 0;
        }
        @media (max-width: 1200px) { .all-products-grid { grid-template-columns: repeat(4, 1fr); } }
        @media (max-width: 768px) { .all-products-grid { grid-template-columns: repeat(2, 1fr); } }

        /* --- SLIDER CHÍNH & SWIPER CHUNG --- */
        .mainSwiper {
            width: 100%;
            max-width: 1200px;
            height: auto;
            margin: 15px auto;
            border-radius: 12px !important;
            overflow: hidden !important;
            background: #ffffff;
            position: relative;
        }
        .mainSwiper .swiper-slide img {
            width: 100%;
            height: auto;
            object-fit: contain;
            display: block;
        }
        @media (max-width: 768px) {
            .mainSwiper { width: 95%; aspect-ratio: 2.2 / 1; }
        }

        .swiper-container-common { position: relative !important; overflow: hidden !important; padding: 15px 35px !important; }
        .swiper-container-common .swiper-button-next,
        .swiper-container-common .swiper-button-prev,
        .mainSwiper .swiper-button-next,
        .mainSwiper .swiper-button-prev {
            width: 30px !important; height: 30px !important;
            background: #ffffff !important; border-radius: 50% !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1) !important;
            color: #007bff !important;
        }
        .swiper-button-next::after, .swiper-button-prev::after { font-size: 12px !important; }

        .swiper-button-next:hover, .swiper-button-prev:hover {
            background: #007bff !important;
            color: #ffffff !important;
        }

        /* --- HỆ THỐNG PHÂN TRANG --- */
        .pagination { display: flex; justify-content: center; align-items: center; gap: 8px; margin-top: 30px; padding-bottom: 20px; }
        .pagination a {
            display: flex; align-items: center; justify-content: center;
            width: 35px; height: 35px; color: #333333; text-decoration: none;
            border: 1px solid #dddddd; border-radius: 4px; font-weight: bold; transition: all 0.2s ease;
        }
        .pagination a.active { background-color: #007bff !important; color: #ffffff !important; border-color: #007bff !important; }
        .pagination a:hover:not(.active) { border-color: #007bff; color: #007bff; background-color: #f0f7ff; }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<%-- BREADCRUMB --%>
<c:if test="${empty txtSearch && (not empty param.cateID || not empty param.brandId || not empty param.attributeId)}">
    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0 m-0" style="font-size: 0.85rem; letter-spacing: 0.3px;">

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home" class="text-decoration-none text-secondary" style="color: #6c757d !important;">
                        Trang chủ
                    </a>
                </li>

                <c:if test="${not empty param.cateID}">
                    <c:set var="cateNameDisplay" value="" />
                    <c:forEach items="${listCC}" var="c">
                        <c:if test="${c.category_id == param.cateID}">
                            <c:set var="cateNameDisplay" value="${c.category_name}" />
                        </c:if>
                    </c:forEach>

                    <c:choose>
                        <c:when test="${empty param.brandId && empty param.attributeId}">
                            <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #212529 !important;">
                                    ${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li class="breadcrumb-item">
                                <a href="${pageContext.request.contextPath}/home?cateID=${param.cateID}" class="text-decoration-none text-secondary" style="color: #6c757d !important;">
                                        ${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}
                                </a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </c:if>

                <c:if test="${not empty param.brandId}">
                    <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #212529 !important;">
                        <c:set var="brandNameDisplay" value="" />
                        <c:forEach items="${listBB}" var="b">
                            <c:if test="${b.brand_id == param.brandId}">
                                <c:set var="brandNameDisplay" value="${b.brand_name}" />
                            </c:if>
                        </c:forEach>
                            ${not empty brandNameDisplay ? brandNameDisplay : 'Thương hiệu'}
                    </li>
                </c:if>

                <c:if test="${not empty param.attributeId}">
                    <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #212529 !important;">
                        <c:set var="attrValueDisplay" value="" />
                        <c:forEach items="${listAttribute}" var="a">
                            <c:if test="${a.attribute_id == param.attributeId}">
                                <c:set var="attrValueDisplay" value="${a.attribute_name}" />
                            </c:if>
                        </c:forEach>
                            ${not empty attrValueDisplay ? attrValueDisplay : 'Thuộc tính'}
                    </li>
                </c:if>

            </ol>
        </nav>
    </div>
</c:if>

<div class="container mt-3">
    <div class="row g-0 shadow-sm rounded bg-white border">
        <div class="col-md-12">
            <c:choose>
                <%-- TRƯỜNG HỢP 1: XEM THEO DANH MỤC --%>
                <c:when test="${not empty param.cateID}">
                    <div class="p-3 bg-white" style="min-height: 500px;">
                        <div class="category-header mb-3">
                            <h4 class="fw-bold text-uppercase m-0">${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}</h4>
                        </div>

                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="row row-cols-xl-5 row-cols-lg-4 row-cols-md-3 row-cols-2 g-2">
                                    <c:forEach items="${data}" var="p">
                                        <c:if test="${not empty p && not empty p.product_id}">
                                            <div class="col">
                                                <div class="card h-100 border-0 shadow-sm p-2 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                     onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                        <%-- Badge Khuyến Mãi --%>
                                                    <c:if test="${p.discount_percent > 0}">
                                                        <span class="badge bg-warning text-dark position-absolute" style="top:8px; left:8px; z-index:1; font-size: 11px;">
                                                            -${p.discount_percent}%
                                                        </span>
                                                    </c:if>

                                                        <%-- Badge Hết Hàng --%>
                                                    <c:if test="${p.quantity <= 0}">
                                                        <span class="badge bg-secondary text-white position-absolute" style="top:8px; right:8px; z-index:1; font-size: 11px;">
                                                            Hết hàng
                                                        </span>
                                                    </c:if>

                                                    <div class="text-center">
                                                        <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="card-img-top p-1"
                                                             style="height: 130px; object-fit: contain;" alt="${p.product_name}">
                                                    </div>

                                                    <div class="card-body p-0 mt-2 d-flex flex-column">
                                                        <h6 class="card-title text-truncate fw-normal mb-1" style="font-size: 13px;">${p.product_name}</h6>

                                                        <div class="mb-2 d-flex align-items-center gap-1 flex-wrap">
                                                            <c:choose>
                                                                <c:when test="${p.discount_percent > 0}">
                                                                    <span class="product-price-custom">
                                                                        <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                    </span>
                                                                    <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                                        <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span class="product-price-custom">
                                                                        <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                    </span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>

                                                        <div class="mt-auto">
                                                            <c:choose>
                                                                <c:when test="${p.quantity > 0}">
                                                                    <button type="button"
                                                                            onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')"
                                                                            class="btn btn-outline-primary w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                            style="font-size: 13px; font-weight: 500;">
                                                                        <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                                                    </button>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <button type="button" disabled
                                                                            class="btn btn-secondary opacity-75 w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                            style="font-size: 13px; font-weight: 500; cursor: not-allowed;">
                                                                        <i class="bi bi-x-circle me-1 fs-6"></i>Hết hàng
                                                                    </button>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:forEach>
                                </div>
                            </c:when>

                            <c:otherwise>
                                <div class="text-center py-5 my-3 bg-light rounded-4 border w-100 shadow-sm">
                                    <i class="bi bi-box-seam text-muted" style="font-size: 3rem;"></i>
                                    <h5 class="fw-bold text-dark mt-3 mb-1">Không có sản phẩm nào</h5>
                                    <p class="text-muted small mb-0">Rất tiếc, hiện tại không có sản phẩm nào phù hợp với bộ lọc này.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination mt-4">
						    <%-- Nút về trang đầu (index = 1) --%>
						    <c:if test="${tag > 1}">
						        <c:url var="firstPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="1" />
						        </c:url>
						        <a href="${firstPageUrl}" class="text-primary">&laquo;</a>
						
						        <c:url var="prevPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${tag - 1}" />
						        </c:url>
						        <a href="${prevPageUrl}" class="text-primary">&lsaquo;</a>
						    </c:if>
						
						    <%-- Danh sách các số trang --%>
						    <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}" end="${tag+2 < endP ? tag+2 : endP}" var="i">
						        <c:url var="pageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${i}" />
						        </c:url>
						        <a href="${pageUrl}" class="${tag == i ? 'active bg-primary text-white border-primary' : 'text-primary border-primary'}">
						            ${i}
						        </a>
						    </c:forEach>
						
						    <%-- Nút sang trang tiếp theo --%>
						    <c:if test="${tag < endP}">
						        <c:url var="nextPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${tag + 1}" />
						        </c:url>
						        <a href="${nextPageUrl}" class="text-primary">&rsaquo;</a>
						
						        <c:url var="lastPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${endP}" />
						        </c:url>
						        <a href="${lastPageUrl}" class="text-primary">&raquo;</a>
						    </c:if>
						</div>
                    </div>
                </c:when>

                <%-- TRƯỜNG HỢP 2: TRANG CHỦ HOẶC TÌM KIẾM --%>
                <c:otherwise>
                    <c:if test="${tag == 1 && empty txtSearch}">
                        <%-- SLIDER --%>
                        <div class="swiper mainSwiper shadow-sm mt-0 border-0 rounded-0">
                            <div class="swiper-wrapper">
                                <c:forEach items="${listSlider}" var="s">
                                    <c:if test="${not empty s && s.status_slider == 1}">
                                        <div class="swiper-slide"><img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}" class="w-100"></div>
                                    </c:if>
                                </c:forEach>
                            </div>
                            <div class="swiper-pagination"></div>
                            <div class="swiper-button-next text-primary"></div>
                            <div class="swiper-button-prev text-primary"></div>
                        </div>

                        <%-- SẢN PHẨM NỔI BẬT --%>
                        <c:if test="${showFeatured && not empty listFeatured}">
                            <div class="p-3 bg-white mt-2">
                                <div class="category-header mb-3">
                                    <h4 class="fw-bold text-uppercase m-0">Sản phẩm nổi bật</h4>
                                </div>
                                <div class="swiper swiper-container-common pb-2">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listFeatured}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card h-100 border-0 shadow-sm p-2 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                         onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                        <c:if test="${p.discount_percent > 0}">
                                                            <span class="badge bg-warning text-dark position-absolute" style="top:8px; left:8px; z-index:1; font-size: 11px;">
                                                                -${p.discount_percent}%
                                                            </span>
                                                        </c:if>

                                                        <c:if test="${p.quantity <= 0}">
                                                            <span class="badge bg-secondary text-white position-absolute" style="top:8px; right:8px; z-index:1; font-size: 11px;">
                                                                Hết hàng
                                                            </span>
                                                        </c:if>

                                                        <div class="text-center">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="card-img-top p-1"
                                                                 style="height: 130px; object-fit: contain;" alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 mt-2 d-flex flex-column">
                                                            <h6 class="card-title text-truncate fw-normal mb-1" style="font-size: 13px;">${p.product_name}</h6>

                                                            <div class="mb-2 d-flex align-items-center gap-1 flex-wrap">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        </span>
                                                                        <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                                            <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                        </span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                        </span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>

                                                            <div class="mt-auto">
                                                                <c:choose>
                                                                    <c:when test="${p.quantity > 0}">
                                                                        <button type="button"
                                                                                onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')"
                                                                                class="btn btn-outline-primary w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                                style="font-size: 13px; font-weight: 500;">
                                                                            <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled
                                                                                class="btn btn-secondary opacity-75 w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                                style="font-size: 13px; font-weight: 500; cursor: not-allowed;">
                                                                            <i class="bi bi-x-circle me-1 fs-6"></i>Hết hàng
                                                                        </button>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </c:forEach>
                                    </div>
                                    <div class="swiper-button-next text-primary"></div><div class="swiper-button-prev text-primary"></div>
                                </div>
                            </div>
                        </c:if>

                        <%-- KHUYẾN MÃI HOT --%>
                        <c:if test="${not empty listDiscounted}">
                            <div class="p-3 bg-white mt-2">
                                <div class="promo-header mb-3">
                                    <h4 class="fw-bold text-uppercase m-0"><i class="bi bi-lightning-fill me-1"></i>Khuyến mãi hot</h4>
                                </div>
                                <div class="swiper swiper-container-common pb-2">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listDiscounted}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card h-100 border-0 shadow-sm p-2 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                         onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                        <span class="badge bg-warning text-dark position-absolute" style="top:8px; left:8px; z-index:1; font-size: 11px;">
                                                            -${p.discount_percent}%
                                                        </span>

                                                        <c:if test="${p.quantity <= 0}">
                                                            <span class="badge bg-secondary text-white position-absolute" style="top:8px; right:8px; z-index:1; font-size: 11px;">
                                                                Hết hàng
                                                            </span>
                                                        </c:if>

                                                        <div class="text-center">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="card-img-top p-1"
                                                                 style="height: 130px; object-fit: contain;" alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 mt-2 d-flex flex-column">
                                                            <h6 class="card-title text-truncate fw-normal mb-1" style="font-size: 13px;">${p.product_name}</h6>

                                                            <div class="mb-2 d-flex align-items-center gap-1 flex-wrap">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        </span>
                                                                        <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                                            <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                        </span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                        </span>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>

                                                            <div class="mt-auto">
                                                                <c:choose>
                                                                    <c:when test="${p.quantity > 0}">
                                                                        <button type="button"
                                                                                onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')"
                                                                                class="btn btn-outline-primary w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                                style="font-size: 13px; font-weight: 500;">
                                                                            <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled
                                                                                class="btn btn-secondary opacity-75 w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                                style="font-size: 13px; font-weight: 500; cursor: not-allowed;">
                                                                            <i class="bi bi-x-circle me-1 fs-6"></i>Hết hàng
                                                                        </button>
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </c:forEach>
                                    </div>
                                    <div class="swiper-button-next text-primary"></div><div class="swiper-button-prev text-primary"></div>
                                </div>
                            </div>
                        </c:if>
                    </c:if>

                    <%-- TẤT CẢ SẢN PHẨM CHÍNH --%>
                    <div class="p-3 bg-white mt-2 mb-4">
                        <div class="section-title mb-3">
                            <h4 class="fw-bold text-uppercase m-0">
                                <c:choose>
                                    <c:when test="${not empty txtSearch}">Kết quả tìm kiếm cho: "${txtSearch}"</c:when>
                                    <c:otherwise>Tất cả sản phẩm</c:otherwise>
                                </c:choose>
                            </h4>
                        </div>
                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="all-products-grid">
                                    <c:forEach items="${data}" var="p">
                                        <c:if test="${not empty p && not empty p.product_id}">
                                            <div class="card h-100 border-0 shadow-sm p-2 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                 onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                <c:if test="${p.discount_percent > 0}">
                                                    <span class="badge bg-warning text-dark position-absolute" style="top:8px; left:8px; z-index:1; font-size: 11px;">
                                                        -${p.discount_percent}%
                                                    </span>
                                                </c:if>

                                                <c:if test="${p.quantity <= 0}">
                                                    <span class="badge bg-secondary text-white position-absolute" style="top:8px; right:8px; z-index:1; font-size: 11px;">
                                                        Hết hàng
                                                    </span>
                                                </c:if>

                                                <div class="text-center">
                                                    <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="card-img-top p-1"
                                                         style="height: 130px; object-fit: contain;" alt="${p.product_name}">
                                                </div>

                                                <div class="card-body p-0 mt-2 d-flex flex-column">
                                                    <h6 class="card-title text-truncate fw-normal mb-1" style="font-size: 13px;">${p.product_name}</h6>

                                                    <div class="mb-2 d-flex align-items-center gap-1 flex-wrap">
                                                        <c:choose>
                                                            <c:when test="${p.discount_percent > 0}">
                                                                <span class="product-price-custom">
                                                                    <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                </span>
                                                                <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                                    <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="product-price-custom">
                                                                    <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                </span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>

                                                    <div class="mt-auto">
                                                        <c:choose>
                                                            <c:when test="${p.quantity > 0}">
                                                                <button type="button"
                                                                        onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')"
                                                                        class="btn btn-outline-primary w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                        style="font-size: 13px; font-weight: 500;">
                                                                    <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                                                </button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" disabled
                                                                        class="btn btn-secondary opacity-75 w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                                        style="font-size: 13px; font-weight: 500; cursor: not-allowed;">
                                                                    <i class="bi bi-x-circle me-1 fs-6"></i>Hết hàng
                                                                </button>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:forEach>
                                </div>
                            </c:when>

                            <c:otherwise>
                                <div class="text-center py-5 my-3 bg-light rounded-4 border w-100 shadow-sm">
                                    <i class="bi bi-search text-muted" style="font-size: 3rem;"></i>
                                    <h5 class="fw-bold text-dark mt-3 mb-1">Không tìm thấy sản phẩm</h5>
                                    <p class="text-muted small mb-0">Rất tiếc, không có kết quả nào phù hợp với từ khóa hoặc bộ lọc của bạn.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination mt-4">
						    <%-- Nút về trang đầu (index = 1) --%>
						    <c:if test="${tag > 1}">
						        <c:url var="firstPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="1" />
						        </c:url>
						        <a href="${firstPageUrl}" class="text-primary">&laquo;</a>
						
						        <c:url var="prevPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${tag - 1}" />
						        </c:url>
						        <a href="${prevPageUrl}" class="text-primary">&lsaquo;</a>
						    </c:if>
						
						    <%-- Danh sách các số trang --%>
						    <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}" end="${tag+2 < endP ? tag+2 : endP}" var="i">
						        <c:url var="pageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${i}" />
						        </c:url>
						        <a href="${pageUrl}" class="${tag == i ? 'active bg-primary text-white border-primary' : 'text-primary border-primary'}">
						            ${i}
						        </a>
						    </c:forEach>
						
						    <%-- Nút sang trang tiếp theo --%>
						    <c:if test="${tag < endP}">
						        <c:url var="nextPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${tag + 1}" />
						        </c:url>
						        <a href="${nextPageUrl}" class="text-primary">&rsaquo;</a>
						
						        <c:url var="lastPageUrl" value="/home">
						            <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
						            <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
						            <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
						            <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
						            <c:param name="index" value="${endP}" />
						        </c:url>
						        <a href="${lastPageUrl}" class="text-primary">&raquo;</a>
						    </c:if>
						</div>

                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<script>
    function handleAddToCart(productId) {
        var loginStatus = "${not empty sessionScope.acc ? 'YES' : 'NO'}";

        if (loginStatus !== "YES") {
            Swal.fire({
                title: 'Thông báo',
                text: 'Bạn cần đăng nhập để thực hiện chức năng này.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Đăng nhập',
                cancelButtonText: 'Hủy',
                buttonsStyling: false,
                customClass: {
                    popup: 'rounded-4 p-4',
                    title: 'fw-bold text-dark fs-4 mb-2',
                    htmlContainer: 'text-muted fs-6 mb-4',
                    confirmButton: 'btn btn-primary px-4 py-2 me-2 fw-semibold rounded-3 shadow-sm',
                    cancelButton: 'btn btn-light px-4 py-2 text-secondary fw-semibold rounded-3 border'
                }
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "${pageContext.request.contextPath}/login.jsp";
                }
            });
        } else {
            if (typeof addToCartAsync === "function") {
                addToCartAsync(productId);
            } else {
                window.location.href = "${pageContext.request.contextPath}/addToCart?pid=" + productId;
            }
        }
    }

    document.addEventListener('DOMContentLoaded', function() {
        document.querySelectorAll('.swiper-container-common').forEach(el => {
            new Swiper(el, {
                slidesPerView: 5, spaceBetween: 15, loop: true,
                autoplay: { delay: 4000 },
                navigation: { nextEl: el.querySelector('.swiper-button-next'), prevEl: el.querySelector('.swiper-button-prev') },
                breakpoints: { 320: { slidesPerView: 2, spaceBetween: 10 }, 768: { slidesPerView: 3 }, 1024: { slidesPerView: 5 } }
            });
        });

        if (document.querySelector('.mainSwiper')) {
            new Swiper('.mainSwiper', {
                loop: true, speed: 800,
                autoplay: { delay: 3000 },
                autoHeight: true,
                navigation: { nextEl: '.swiper-button-next', prevEl: '.swiper-button-prev' },
                pagination: { el: '.swiper-pagination', clickable: true, dynamicBullets: true }
            });
        }
    });
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>