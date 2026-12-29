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
        /* --- HỆ THỐNG MÀU & TYPOGRAPHY (NIKE / CINEMATIC MINIMALIST) --- */
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --border-hover: #111111;
            --radius-card: 16px;
            --radius-section: 20px;
            --radius-pill: 999px;
        }

        body {
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            font-size: 14px;
            background-color: var(--bg-body);
            margin: 0;
            padding: 0;
            color: var(--ink-primary);
            -webkit-font-smoothing: antialiased;
        }

        h1, h2, h3, h4, h5, h6, .card-title, .fw-bold {
            color: var(--ink-primary) !important;
        }

        @media (min-width: 1200px) {
            .container { max-width: 1240px !important; }
        }

        /* --- ĐỒNG BỘ MÀU CHỦ ĐẠO ĐEN / TRẮNG / XÁM --- */
        .text-primary, .text-danger { color: var(--ink-primary) !important; }
        .bg-primary, .bg-danger { background-color: var(--ink-primary) !important; }
        .border-primary, .border-danger { border-color: var(--ink-primary) !important; }

        .btn-primary, .btn-danger {
            background-color: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
            border-radius: var(--radius-pill) !important;
            font-weight: 600;
            letter-spacing: 0.01em;
            transition: transform 0.2s ease, background-color 0.2s ease;
        }
        .btn-primary:hover, .btn-danger:hover {
            background-color: #2b2b2b !important;
            border-color: #2b2b2b !important;
            transform: translateY(-1px);
        }

        .btn-outline-primary, .btn-outline-danger {
            color: var(--ink-primary) !important;
            border-color: var(--border-subtle) !important;
            background-color: transparent !important;
            border-radius: var(--radius-pill) !important;
            font-weight: 600;
            transition: all 0.25s ease;
        }
        .btn-outline-primary:hover, .btn-outline-danger:hover {
            background-color: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
        }

        /* --- BREADCRUMB --- */
        .breadcrumb-wrap {
            padding: 16px 0 4px;
        }
        .breadcrumb {
            font-size: 0.82rem;
            letter-spacing: 0.02em;
        }
        .breadcrumb-item + .breadcrumb-item::before {
            color: var(--ink-muted);
        }

        /* --- KHUNG NỘI DUNG & SECTION --- */
        .main-shell {
            background: transparent;
            border: none;
            box-shadow: none;
        }

        .section-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-section);
            padding: 28px 28px 24px;
            margin-bottom: 24px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        @media (max-width: 768px) {
            .section-panel {
                padding: 20px 16px;
                border-radius: 16px;
            }
        }

        .category-header,
        .promo-header,
        .section-title {
            display: flex;
            align-items: center;
            justify-content: space-between;
            border-left: 3px solid var(--ink-primary);
            padding-left: 14px;
            margin-bottom: 22px;
        }

        .category-header h4,
        .promo-header h4,
        .section-title h4 {
            font-size: 1.05rem !important;
            font-weight: 700 !important;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            margin: 0;
        }

        /* --- THẺ SẢN PHẨM (MINIMALIST PRODUCT CARD) --- */
        .product-card-custom {
            cursor: pointer;
            font-size: 13px;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle) !important;
            border-radius: var(--radius-card) !important;
            padding: 14px !important;
            transition: transform 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        box-shadow 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        border-color 0.25s ease;
        }
        .product-card-custom:hover {
            transform: translateY(-6px);
            border-color: var(--ink-primary) !important;
            box-shadow: 0 14px 30px rgba(0, 0, 0, 0.08) !important;
        }

        .product-img-stage {
            background: var(--bg-subtle);
            border-radius: 12px;
            padding: 12px;
            height: 156px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-bottom: 12px;
        }
        .product-img-stage img {
            max-height: 100%;
            max-width: 100%;
            object-fit: contain;
            transition: transform 0.45s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .product-card-custom:hover .product-img-stage img {
            transform: scale(1.06);
        }

        .product-badge-discount {
            background-color: var(--ink-primary) !important;
            color: #ffffff !important;
            border-radius: var(--radius-pill);
            padding: 4px 10px;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 0.02em;
            top: 10px;
            left: 10px;
            z-index: 2;
        }

        .product-badge-oos {
            background-color: #e5e5e7 !important;
            color: #3a3a3c !important;
            border-radius: var(--radius-pill);
            padding: 4px 10px;
            font-size: 11px;
            font-weight: 600;
            top: 10px;
            right: 10px;
            z-index: 2;
        }

        .product-title-custom {
            font-size: 13.5px;
            font-weight: 600;
            color: var(--ink-primary);
            line-height: 1.4;
            margin-bottom: 6px;
        }

        .product-price-custom {
            font-size: 14.5px !important;
            font-weight: 700;
            color: var(--ink-primary) !important;
            letter-spacing: -0.01em;
        }

        .product-price-old {
            font-size: 11.5px;
            color: var(--ink-muted);
            text-decoration: line-through;
        }

        .btn-add-cart {
            font-size: 12.5px;
            font-weight: 600;
            padding: 8px 12px;
            border-radius: var(--radius-pill) !important;
            border: 1px solid var(--border-subtle) !important;
            background: var(--bg-surface) !important;
            color: var(--ink-primary) !important;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            width: 100%;
            transition: all 0.25s ease;
        }
        .btn-add-cart:hover {
            background: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
        }

        .btn-oos {
            font-size: 12.5px;
            font-weight: 600;
            padding: 8px 12px;
            border-radius: var(--radius-pill) !important;
            border: 1px solid var(--border-subtle) !important;
            background: var(--bg-subtle) !important;
            color: var(--ink-muted) !important;
            cursor: not-allowed;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
        }

        .product-out-of-stock {
            opacity: 0.72;
        }

        /* --- GRID HỆ THỐNG SẢN PHẨM --- */
        .all-products-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 14px;
            padding: 4px 0;
        }
        @media (max-width: 1200px) { .all-products-grid { grid-template-columns: repeat(4, 1fr); } }
        @media (max-width: 992px) { .all-products-grid { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 768px) { .all-products-grid { grid-template-columns: repeat(2, 1fr); gap: 10px; } }

        /* --- SLIDER CHÍNH & SWIPER --- */
        .mainSwiper {
            width: 100%;
            max-width: 1240px;
            height: auto;
            margin: 0 auto 24px;
            border-radius: var(--radius-section) !important;
            overflow: hidden !important;
            background: #0a0a0a;
            border: 1px solid var(--border-subtle);
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.08);
            position: relative;
        }
        .mainSwiper .swiper-slide img {
            width: 100%;
            height: auto;
            object-fit: contain;
            display: block;
        }
        @media (max-width: 768px) {
            .mainSwiper { border-radius: 14px !important; }
        }

        .swiper-container-common {
            position: relative !important;
            overflow: hidden !important;
            padding: 8px 4px 16px !important;
        }

        .swiper-container-common .swiper-button-next,
        .swiper-container-common .swiper-button-prev,
        .mainSwiper .swiper-button-next,
        .mainSwiper .swiper-button-prev {
            width: 38px !important;
            height: 38px !important;
            background: rgba(255, 255, 255, 0.92) !important;
            backdrop-filter: blur(8px);
            border: 1px solid var(--border-subtle);
            border-radius: 50% !important;
            box-shadow: 0 4px 14px rgba(0, 0, 0, 0.12) !important;
            color: var(--ink-primary) !important;
            transition: all 0.25s ease;
        }
        .swiper-button-next::after, .swiper-button-prev::after {
            font-size: 13px !important;
            font-weight: 700;
        }
        .swiper-button-next:hover, .swiper-button-prev:hover {
            background: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
            transform: scale(1.06);
        }

        .mainSwiper .swiper-pagination-bullet {
            background: rgba(255, 255, 255, 0.65);
            opacity: 1;
        }
        .mainSwiper .swiper-pagination-bullet-active {
            background: #ffffff;
        }

        /* --- EMPTY STATE --- */
        .empty-state-box {
            text-align: center;
            padding: 64px 24px;
            background: var(--bg-subtle);
            border: 1px dashed #d1d1d6;
            border-radius: var(--radius-card);
            margin: 12px 0;
        }

        /* --- PHÂN TRANG DẠNG PILL --- */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 8px;
            margin-top: 32px;
            padding-bottom: 4px;
        }
        .pagination a {
            display: flex;
            align-items: center;
            justify-content: center;
            min-width: 38px;
            height: 38px;
            padding: 0 12px;
            color: var(--ink-primary) !important;
            text-decoration: none;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle) !important;
            border-radius: var(--radius-pill);
            font-weight: 600;
            font-size: 13px;
            transition: all 0.2s ease;
        }
        .pagination a.active {
            background-color: var(--ink-primary) !important;
            color: #ffffff !important;
            border-color: var(--ink-primary) !important;
        }
        .pagination a:hover:not(.active) {
            border-color: var(--ink-primary) !important;
            background-color: var(--bg-subtle);
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<%-- BREADCRUMB --%>
<c:if test="${empty txtSearch && (not empty param.cateID || not empty param.brandId || not empty param.attributeId)}">
    <div class="container breadcrumb-wrap">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0 m-0">

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home" class="text-decoration-none" style="color: #6e6e73;">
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
                            <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #111111;">
                                ${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li class="breadcrumb-item">
                                <a href="${pageContext.request.contextPath}/home?cateID=${param.cateID}" class="text-decoration-none" style="color: #6e6e73;">
                                    ${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}
                                </a>
                            </li>
                        </c:otherwise>
                    </c:choose>
                </c:if>

                <c:if test="${not empty param.brandId}">
                    <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #111111;">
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
                    <li class="breadcrumb-item active fw-bold" aria-current="page" style="color: #111111;">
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

<div class="container mt-3 mb-5">
    <div class="row g-0 main-shell">
        <div class="col-md-12">
            <c:choose>
                <%-- TRƯỜNG HỢP 1: XEM THEO DANH MỤC --%>
                <c:when test="${not empty param.cateID}">
                    <div class="section-panel" style="min-height: 500px;">
                        <div class="category-header">
                            <h4>${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}</h4>
                        </div>

                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="row row-cols-xl-5 row-cols-lg-4 row-cols-md-3 row-cols-2 g-3">
                                    <c:forEach items="${data}" var="p">
                                        <c:if test="${not empty p && not empty p.product_id}">
                                            <div class="col">
                                                <div class="card h-100 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                     onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                    <%-- Badge Khuyến Mãi --%>
                                                    <c:if test="${p.discount_percent > 0}">
                                                        <span class="badge position-absolute product-badge-discount">
                                                            -${p.discount_percent}%
                                                        </span>
                                                    </c:if>

                                                    <%-- Badge Hết Hàng --%>
                                                    <c:if test="${p.quantity <= 0}">
                                                        <span class="badge position-absolute product-badge-oos">
                                                            Hết hàng
                                                        </span>
                                                    </c:if>

                                                    <div class="product-img-stage">
                                                        <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}"
                                                             alt="${p.product_name}">
                                                    </div>

                                                    <div class="card-body p-0 d-flex flex-column">
                                                        <h6 class="card-title text-truncate product-title-custom">${p.product_name}</h6>

                                                        <div class="mb-3 d-flex align-items-baseline gap-2 flex-wrap">
                                                            <c:choose>
                                                                <c:when test="${p.discount_percent > 0}">
                                                                    <span class="product-price-custom">
                                                                        <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                    </span>
                                                                    <span class="product-price-old">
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
                                                                            class="btn-add-cart">
                                                                        <i class="bi bi-cart-plus"></i>Thêm vào giỏ
                                                                    </button>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <button type="button" disabled class="btn-oos">
                                                                        <i class="bi bi-x-circle"></i>Hết hàng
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
                                <div class="empty-state-box">
                                    <i class="bi bi-box-seam text-muted" style="font-size: 3rem;"></i>
                                    <h5 class="fw-bold mt-3 mb-1">Không có sản phẩm nào</h5>
                                    <p class="text-muted small mb-0">Rất tiếc, hiện tại không có sản phẩm nào phù hợp với bộ lọc này.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination">
                            <%-- Nút về trang đầu (index = 1) --%>
                            <c:if test="${tag > 1}">
                                <c:url var="firstPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="1" />
                                </c:url>
                                <a href="${firstPageUrl}">«</a>

                                <c:url var="prevPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag - 1}" />
                                </c:url>
                                <a href="${prevPageUrl}">‹</a>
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
                                <a href="${pageUrl}" class="${tag == i ? 'active' : ''}">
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
                                <a href="${nextPageUrl}">›</a>

                                <c:url var="lastPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${endP}" />
                                </c:url>
                                <a href="${lastPageUrl}">»</a>
                            </c:if>
                        </div>
                    </div>
                </c:when>

                <%-- TRƯỜNG HỢP 2: TRANG CHỦ HOẶC TÌM KIẾM --%>
                <c:otherwise>
                    <c:if test="${tag == 1 && empty txtSearch}">
                        <%-- SLIDER --%>
                        <div class="swiper mainSwiper">
                            <div class="swiper-wrapper">
                                <c:forEach items="${listSlider}" var="s">
                                    <c:if test="${not empty s && s.status_slider == 1}">
                                        <div class="swiper-slide"><img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}" class="w-100"></div>
                                    </c:if>
                                </c:forEach>
                            </div>
                            <div class="swiper-pagination"></div>
                            <div class="swiper-button-next"></div>
                            <div class="swiper-button-prev"></div>
                        </div>

                        <%-- SẢN PHẨM NỔI BẬT --%>
                        <c:if test="${showFeatured && not empty listFeatured}">
                            <div class="section-panel">
                                <div class="category-header">
                                    <h4>Sản phẩm nổi bật</h4>
                                </div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listFeatured}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide h-auto">
                                                    <div class="card h-100 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                         onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                        <c:if test="${p.discount_percent > 0}">
                                                            <span class="badge position-absolute product-badge-discount">
                                                                -${p.discount_percent}%
                                                            </span>
                                                        </c:if>

                                                        <c:if test="${p.quantity <= 0}">
                                                            <span class="badge position-absolute product-badge-oos">
                                                                Hết hàng
                                                            </span>
                                                        </c:if>

                                                        <div class="product-img-stage">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}"
                                                                 alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 d-flex flex-column">
                                                            <h6 class="card-title text-truncate product-title-custom">${p.product_name}</h6>

                                                            <div class="mb-3 d-flex align-items-baseline gap-2 flex-wrap">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        </span>
                                                                        <span class="product-price-old">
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
                                                                                class="btn-add-cart">
                                                                            <i class="bi bi-cart-plus"></i>Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled class="btn-oos">
                                                                            <i class="bi bi-x-circle"></i>Hết hàng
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
                                    <div class="swiper-button-next"></div>
                                    <div class="swiper-button-prev"></div>
                                </div>
                            </div>
                        </c:if>

                        <%-- KHUYẾN MÃI HOT --%>
                        <c:if test="${not empty listDiscounted}">
                            <div class="section-panel">
                                <div class="promo-header">
                                    <h4><i class="bi bi-lightning-fill me-1"></i>Khuyến mãi hot</h4>
                                </div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listDiscounted}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide h-auto">
                                                    <div class="card h-100 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                         onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                        <span class="badge position-absolute product-badge-discount">
                                                            -${p.discount_percent}%
                                                        </span>

                                                        <c:if test="${p.quantity <= 0}">
                                                            <span class="badge position-absolute product-badge-oos">
                                                                Hết hàng
                                                            </span>
                                                        </c:if>

                                                        <div class="product-img-stage">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}"
                                                                 alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 d-flex flex-column">
                                                            <h6 class="card-title text-truncate product-title-custom">${p.product_name}</h6>

                                                            <div class="mb-3 d-flex align-items-baseline gap-2 flex-wrap">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <span class="product-price-custom">
                                                                            <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        </span>
                                                                        <span class="product-price-old">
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
                                                                                class="btn-add-cart">
                                                                            <i class="bi bi-cart-plus"></i>Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled class="btn-oos">
                                                                            <i class="bi bi-x-circle"></i>Hết hàng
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
                                    <div class="swiper-button-next"></div>
                                    <div class="swiper-button-prev"></div>
                                </div>
                            </div>
                        </c:if>
                    </c:if>

                    <%-- TẤT CẢ SẢN PHẨM CHÍNH --%>
                    <div class="section-panel">
                        <div class="section-title">
                            <h4>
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
                                            <div class="card h-100 position-relative product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}"
                                                 onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">

                                                <c:if test="${p.discount_percent > 0}">
                                                    <span class="badge position-absolute product-badge-discount">
                                                        -${p.discount_percent}%
                                                    </span>
                                                </c:if>

                                                <c:if test="${p.quantity <= 0}">
                                                    <span class="badge position-absolute product-badge-oos">
                                                        Hết hàng
                                                    </span>
                                                </c:if>

                                                <div class="product-img-stage">
                                                    <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}"
                                                         alt="${p.product_name}">
                                                </div>

                                                <div class="card-body p-0 d-flex flex-column">
                                                    <h6 class="card-title text-truncate product-title-custom">${p.product_name}</h6>

                                                    <div class="mb-3 d-flex align-items-baseline gap-2 flex-wrap">
                                                        <c:choose>
                                                            <c:when test="${p.discount_percent > 0}">
                                                                <span class="product-price-custom">
                                                                    <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                </span>
                                                                <span class="product-price-old">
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
                                                                        class="btn-add-cart">
                                                                    <i class="bi bi-cart-plus"></i>Thêm vào giỏ
                                                                </button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" disabled class="btn-oos">
                                                                    <i class="bi bi-x-circle"></i>Hết hàng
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
                                <div class="empty-state-box">
                                    <i class="bi bi-search text-muted" style="font-size: 3rem;"></i>
                                    <h5 class="fw-bold mt-3 mb-1">Không tìm thấy sản phẩm</h5>
                                    <p class="text-muted small mb-0">Rất tiếc, không có kết quả nào phù hợp với từ khóa hoặc bộ lọc của bạn.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination">
                            <%-- Nút về trang đầu (index = 1) --%>
                            <c:if test="${tag > 1}">
                                <c:url var="firstPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="1" />
                                </c:url>
                                <a href="${firstPageUrl}">«</a>

                                <c:url var="prevPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag - 1}" />
                                </c:url>
                                <a href="${prevPageUrl}">‹</a>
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
                                <a href="${pageUrl}" class="${tag == i ? 'active' : ''}">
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
                                <a href="${nextPageUrl}">›</a>

                                <c:url var="lastPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${endP}" />
                                </c:url>
                                <a href="${lastPageUrl}">»</a>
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
                    confirmButton: 'btn btn-primary px-4 py-2 me-2 fw-semibold rounded-pill',
                    cancelButton: 'btn btn-light px-4 py-2 text-secondary fw-semibold rounded-pill border'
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
                slidesPerView: 5, spaceBetween: 14, loop: true,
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