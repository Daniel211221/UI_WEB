<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${detail.product_name} - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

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
            --radius-panel: 20px;
            --radius-pill: 999px;
        }

        body {
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            background-color: var(--bg-body);
            color: var(--ink-primary);
            -webkit-font-smoothing: antialiased;
        }

        .custom-wrapper-1200 {
            max-width: 1240px !important;
            margin-left: auto !important;
            margin-right: auto !important;
            font-size: 13.5px;
            color: var(--ink-secondary);
        }

        /* --- ĐỒNG BỘ MÀU CHỦ ĐẠO ĐEN / TRẮNG / XÁM --- */
        .text-primary { color: var(--ink-primary) !important; }
        .bg-primary { background-color: var(--ink-primary) !important; }
        .border-primary { border-color: var(--ink-primary) !important; }

        .btn-primary {
            background-color: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
            border-radius: var(--radius-pill) !important;
            font-weight: 600;
            transition: all 0.25s ease;
        }
        .btn-primary:hover {
            background-color: #2b2b2b !important;
            border-color: #2b2b2b !important;
            transform: translateY(-1px);
        }

        .btn-outline-primary {
            color: var(--ink-primary) !important;
            border-color: var(--border-subtle) !important;
            background-color: transparent !important;
            border-radius: var(--radius-pill) !important;
            font-weight: 600;
            transition: all 0.25s ease;
        }
        .btn-outline-primary:hover {
            background-color: var(--ink-primary) !important;
            border-color: var(--ink-primary) !important;
            color: #ffffff !important;
        }

        /* --- BREADCRUMB --- */
        .breadcrumb-bar {
            background-color: var(--bg-surface);
            border-bottom: 1px solid var(--border-subtle);
            padding: 14px 0;
            margin-bottom: 24px;
        }
        .breadcrumb {
            font-size: 0.82rem;
            letter-spacing: 0.02em;
        }
        .breadcrumb-item a {
            color: var(--ink-secondary) !important;
            transition: color 0.2s ease;
        }
        .breadcrumb-item a:hover {
            color: var(--ink-primary) !important;
        }
        .breadcrumb-item.active {
            color: var(--ink-primary) !important;
        }

        /* --- MAIN PRODUCT PANEL --- */
        .product-main-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-panel);
            padding: 36px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }
        @media (max-width: 768px) {
            .product-main-panel {
                padding: 20px;
                border-radius: 16px;
            }
        }

        .main-product-title {
            font-size: 26px !important;
            font-weight: 700;
            letter-spacing: -0.02em;
            color: var(--ink-primary) !important;
            line-height: 1.3;
        }

        .section-title-custom {
            font-size: 1.05rem !important;
            font-weight: 700 !important;
            letter-spacing: 0.06em;
            color: var(--ink-primary) !important;
        }

        .price-stage {
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 18px 22px;
        }

        .main-product-price {
            font-size: 32px !important;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary) !important;
        }

        .discount-pill-dark {
            background-color: var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 5px 12px;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 0.02em;
        }

        .text-content-custom, .product-description, .feedback-text-content {
            font-size: 13.5px !important;
            color: var(--ink-secondary) !important;
            line-height: 1.7;
        }

        .related-price-text {
            font-size: 14.5px !important;
            font-weight: 700;
            color: var(--ink-primary) !important;
            letter-spacing: -0.01em;
        }

        .btn-action-main {
            height: 48px !important;
            font-size: 14px !important;
            border-radius: var(--radius-pill) !important;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            letter-spacing: 0.01em;
            transition: all 0.25s ease;
        }

        .btn-action-primary {
            background-color: var(--ink-primary) !important;
            border: 1px solid var(--ink-primary) !important;
            color: #ffffff !important;
        }
        .btn-action-primary:hover {
            background-color: #2b2b2b !important;
            border-color: #2b2b2b !important;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.12);
        }
        .btn-action-outline {
            color: var(--ink-primary) !important;
            border: 1px solid var(--ink-primary) !important;
            background-color: transparent !important;
        }
        .btn-action-outline:hover {
            background-color: var(--ink-primary) !important;
            color: #ffffff !important;
            transform: translateY(-2px);
        }

        /* --- ZOOM AREA --- */
        #zoomArea {
            position: relative;
            cursor: crosshair;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            width: 100%;
            overflow: visible;
            padding: 16px;
        }
        #mainProductImg {
            width: 100%;
            height: 400px;
            object-fit: contain;
            display: block;
            transition: opacity 0.2s ease;
        }
        #lens {
            position: absolute;
            border: 1px solid var(--ink-primary);
            background-color: rgba(17, 17, 17, 0.08);
            width: 150px;
            height: 150px;
            display: none;
            pointer-events: none;
            z-index: 10;
            border-radius: 8px;
        }
        #myresult {
            position: absolute;
            top: 0;
            left: 102%;
            width: 100%;
            height: 100%;
            background-repeat: no-repeat;
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.12);
            display: none;
            z-index: 999;
            background-color: #fff;
        }

        .thumb-box {
            width: 72px;
            height: 72px;
            border: 1.5px solid var(--border-subtle);
            border-radius: 12px;
            padding: 6px;
            cursor: pointer;
            background: var(--bg-subtle);
            transition: all 0.2s ease;
        }
        .thumb-box:hover, .active-thumb {
            border-color: var(--ink-primary);
            background: #ffffff;
        }
        .thumb-box img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        #productLightbox {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(10, 10, 10, 0.92);
            backdrop-filter: blur(8px);
            z-index: 10000;
            display: none;
            align-items: center;
            justify-content: center;
        }

        .star-rating-orange { color: #f59e0b; }
        .star-rating-gray { color: #e5e5e7; }
        .progress {
            background-color: #ececef;
            border-radius: var(--radius-pill);
            overflow: hidden;
        }
        .progress-bar-primary-custom {
            background-color: var(--ink-primary) !important;
            border-radius: var(--radius-pill);
        }

        /* --- RELATED PRODUCTS --- */
        .related-section-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-panel);
            padding: 28px;
            margin-top: 28px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        .related-product-card {
            transition: transform 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        box-shadow 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        border-color 0.25s ease;
            border-radius: var(--radius-card);
            border: 1px solid var(--border-subtle) !important;
            background: var(--bg-surface);
            overflow: hidden;
            padding: 14px !important;
        }
        .related-product-card:hover {
            transform: translateY(-6px);
            border-color: var(--ink-primary) !important;
            box-shadow: 0 14px 30px rgba(0, 0, 0, 0.08) !important;
        }
        .related-img-stage {
            background: var(--bg-subtle);
            border-radius: 12px;
            padding: 12px;
            height: 152px;
            overflow: hidden;
        }
        .related-product-card .card-img-top {
            transition: transform 0.4s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .related-product-card:hover .card-img-top {
            transform: scale(1.06);
        }

        /* --- FEEDBACK PANELS --- */
        .feedback-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle) !important;
            border-radius: var(--radius-panel) !important;
            padding: 28px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        /* --- SENTIMENT ANALYSIS & FEEDBACK SUMMARY (SVM) --- */
        .sentiment-summary-card {
            background-color: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 20px 22px;
            margin-bottom: 24px;
        }
        .sentiment-summary-card .header-title {
            font-size: 14.5px;
            font-weight: 700;
            color: var(--ink-primary);
        }
        .sentiment-summary-card .header-badge {
            background: #ffffff;
            color: var(--ink-primary);
            border: 1px solid var(--border-subtle);
            font-size: 11px;
            font-weight: 600;
            padding: 3px 10px;
            border-radius: var(--radius-pill);
            display: inline-flex;
            align-items: center;
        }
        .sentiment-summary-card .satisfaction-pill {
            background: #ecfdf5;
            color: #059669;
            border: 1px solid #a7f3d0;
            font-size: 12.5px;
            font-weight: 700;
            padding: 4px 12px;
            border-radius: var(--radius-pill);
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }
        .sentiment-progress-bar {
            height: 8px;
            border-radius: var(--radius-pill);
            background-color: #e5e5e7;
            overflow: hidden;
            display: flex;
            margin: 14px 0;
        }
        .sentiment-color-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
            flex-shrink: 0;
        }
        .sentiment-stats-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            font-size: 12.5px;
            color: var(--ink-secondary);
        }
        .sentiment-aspects-section {
            border-top: 1px solid var(--border-subtle);
            margin-top: 16px;
            padding-top: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .aspect-highlight-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #ffffff;
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-pill);
            padding: 4px 12px;
            font-size: 12px;
            color: var(--ink-primary);
            transition: all 0.15s ease-in-out;
            white-space: nowrap;
        }
        .aspect-highlight-pill:hover {
            border-color: var(--ink-primary);
        }

        .feedback-card-item {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 18px 20px;
            margin-bottom: 14px;
            transition: border-color 0.2s ease;
        }
        .feedback-card-item:hover {
            border-color: #c7c7cc;
        }
        .user-avatar-circle {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background-color: var(--ink-primary);
            color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 14px;
            flex-shrink: 0;
        }
        .badge-sentiment-pos {
            background-color: #f0fdf4;
            color: #15803d;
            border: 1px solid #bbf7d0;
            font-size: 11px;
            font-weight: 600;
            padding: 2px 9px;
            border-radius: var(--radius-pill);
        }
        .badge-sentiment-neg {
            background-color: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
            font-size: 11px;
            font-weight: 600;
            padding: 2px 9px;
            border-radius: var(--radius-pill);
        }
        .badge-sentiment-neu {
            background-color: #f8fafc;
            color: #475569;
            border: 1px solid #e2e8f0;
            font-size: 11px;
            font-weight: 600;
            padding: 2px 9px;
            border-radius: var(--radius-pill);
        }

        .reaction-btn {
            border-radius: var(--radius-pill) !important;
            font-weight: 500;
        }
        .form-control, .form-select {
            border-radius: 12px;
            border-color: var(--border-subtle);
            padding: 10px 14px;
        }
        .form-control:focus, .form-select:focus {
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<!-- BREADCRUMB -->
<div class="breadcrumb-bar">
    <div class="container custom-wrapper-1200">
        <nav aria-label="breadcrumb" class="m-0">
            <ol class="breadcrumb m-0">
                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home" class="text-decoration-none">
                        Trang chủ
                    </a>
                </li>

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home?cateID=${currCate.category_id}" class="text-decoration-none">
                        ${not empty currCate.category_name ? currCate.category_name : 'Danh mục'}
                    </a>
                </li>

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home?cateID=${currCate.category_id}&brandId=${detail.brand_id}" class="text-decoration-none">
                        ${not empty detailBrandName ? detailBrandName : 'Thương hiệu'}
                    </a>
                </li>

                <li class="breadcrumb-item active fw-bold text-truncate" style="max-width: 400px;" aria-current="page">
                    ${detail.product_name}
                </li>
            </ol>
        </nav>
    </div>
</div>

<!-- THÔNG TIN SẢN PHẨM CHÍNH -->
<div class="container my-4 custom-wrapper-1200">
    <div class="row g-4 product-main-panel">

        <!-- ẢNH SẢN PHẨM -->
        <div class="col-md-5">
            <div id="zoomArea">
                <img id="mainProductImg" src="${pageContext.request.contextPath}/${detail.image_url}" alt="${detail.product_name}" onclick="openLightbox()">
                <div id="lens"></div>
                <div id="myresult"></div>
            </div>

            <div class="d-flex gap-2 justify-content-center mt-3 flex-wrap">
                <c:forEach items="${productImages}" var="img" varStatus="status">
                    <div class="thumb-box ${status.first ? 'active-thumb' : ''}">
                        <img src="${pageContext.request.contextPath}/${img}" onclick="changeImage(this.src, this, ${status.index})">
                    </div>
                </c:forEach>
            </div>
        </div>

        <!-- CHI TIẾT SẢN PHẨM -->
        <div class="col-md-7 d-flex flex-column justify-content-between">
            <div>
                <h2 class="main-product-title mb-3">${detail.product_name}</h2>

                <div class="d-flex align-items-center flex-wrap gap-3 mb-4 text-content-custom">
                    <div class="text-nowrap">
                        <c:forEach var="i" begin="1" end="5">
                            <i class="bi bi-star-fill ${i <= avgRating ? 'star-rating-orange' : 'star-rating-gray'}"></i>
                        </c:forEach>
                        <span class="ms-1 fw-bold text-dark">${avgRating > 0 ? avgRating : '5.0'}</span>
                    </div>
                    <span class="text-muted opacity-50">|</span>
                    <span class="text-muted"><i class="bi bi-chat-left-text me-1"></i>${totalFb} Đánh giá</span>
                    <span class="text-muted opacity-50">|</span>

                    <span class="text-muted">Trạng thái:
                        <c:choose>
                            <c:when test="${detail.quantity > 0}">
                                <strong class="text-dark">Kho còn: ${detail.quantity}</strong>
                            </c:when>
                            <c:otherwise>
                                <strong class="text-secondary opacity-75">Hết hàng</strong>
                            </c:otherwise>
                        </c:choose>
                    </span>
                </div>

                <div class="price-stage mb-4">
                    <c:choose>
                        <c:when test="${detail.discount_percent > 0}">
                            <div class="d-flex align-items-baseline gap-3 flex-wrap">
                                <span class="main-product-price">
                                    <fmt:formatNumber value="${detail.price * (1 - detail.discount_percent/100)}" pattern="#,###"/>đ
                                </span>
                                <span class="text-muted text-decoration-line-through fs-5">
                                    <fmt:formatNumber value="${detail.price}" pattern="#,###"/>đ
                                </span>
                                <span class="discount-pill-dark">
                                    Giảm ${detail.discount_percent}%
                                </span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <span class="main-product-price">
                                <fmt:formatNumber value="${detail.price}" pattern="#,###"/>đ
                            </span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="product-description mb-4">
                    <h6 class="fw-bold text-dark mb-2" style="font-size: 13px; text-transform: uppercase; letter-spacing: 0.05em;">Mô tả sản phẩm</h6>
                    <div class="text-muted">${detail.description}</div>
                </div>
            </div>

            <c:set var="isLoggedIn" value="${not empty sessionScope.acc ? 'true' : 'false'}" />

            <c:choose>
                <c:when test="${detail.quantity > 0}">
                    <div class="d-flex gap-3 mt-3">
                        <button type="button" onclick="checkLoginBeforeAction('${isLoggedIn}', 'cart')" class="btn btn-action-outline btn-action-main px-4 flex-grow-1">
                            <i class="bi bi-cart-plus me-2 fs-5"></i>Thêm vào giỏ hàng
                        </button>
                        <button type="button" onclick="checkLoginBeforeAction('${isLoggedIn}', 'buy')" class="btn btn-action-primary btn-action-main px-5 flex-grow-1">
                            Mua ngay
                        </button>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="mt-3">
                        <button type="button" class="btn btn-secondary disabled w-100 py-3 fw-bold opacity-50 rounded-pill" style="font-size: 14px; cursor: not-allowed;">
                            <i class="bi bi-x-circle me-2"></i>SẢN PHẨM TẠM HẾT HÀNG
                        </button>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- SẢN PHẨM TƯƠNG TỰ -->
    <c:if test="${not empty listRelated}">
        <div class="related-section-panel">
            <div class="d-flex align-items-center justify-content-between mb-4">
                <h5 class="section-title-custom border-start border-primary border-3 ps-3 m-0 text-uppercase">
                    Sản phẩm tương tự
                </h5>
            </div>

            <div class="row g-3 row-cols-2 row-cols-md-4 row-cols-lg-5">
                <c:forEach items="${listRelated}" var="r">
                    <div class="col">
                        <div class="card h-100 position-relative related-product-card"
                             style="cursor: pointer; font-size: 13px;"
                             onclick="window.location.href='detail?pid=${r.product_id}'">

                            <c:if test="${r.discount_percent > 0}">
                                <span class="badge position-absolute discount-pill-dark"
                                      style="top:12px; left:12px; z-index:2; font-size: 11px;">
                                    -${r.discount_percent}%
                                </span>
                            </c:if>

                            <div class="text-center related-img-stage">
                                <img src="${pageContext.request.contextPath}/${r.image_url}"
                                     class="card-img-top w-100 h-100"
                                     style="object-fit: contain;"
                                     alt="${r.product_name}">
                            </div>

                            <div class="card-body p-0 mt-3 d-flex flex-column">
                                <h6 class="card-title text-dark fw-semibold mb-1"
                                    style="font-size: 13px; line-height: 1.4; height: 36px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;"
                                    title="${r.product_name}">
                                    ${r.product_name}
                                </h6>

                                <div class="my-2 d-flex align-items-baseline gap-2 flex-wrap">
                                    <c:choose>
                                        <c:when test="${r.discount_percent > 0}">
                                            <span class="related-price-text">
                                                <fmt:formatNumber value="${r.price * (1 - r.discount_percent/100)}" pattern="#,###" />đ
                                            </span>
                                            <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                <fmt:formatNumber value="${r.price}" pattern="#,###" />đ
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="related-price-text">
                                                <fmt:formatNumber value="${r.price}" pattern="#,###" />đ
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="mt-auto">
                                    <c:choose>
                                        <c:when test="${r.quantity > 0}">
                                            <button type="button"
                                                    onclick="event.stopPropagation(); checkLoginBeforeAction('${isLoggedIn}', 'cart_related', '${r.product_id}')"
                                                    class="btn btn-outline-primary w-100 py-2 d-flex align-items-center justify-content-center"
                                                    style="font-size: 12px; font-weight: 600;">
                                                <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                            </button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button" disabled
                                                    class="btn btn-secondary w-100 py-2 opacity-50 rounded-pill"
                                                    style="font-size: 12px; font-weight: 600;">
                                                Hết hàng
                                            </button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <!-- ĐÁNH GIÁ & PHẢN HỒI -->
    <div class="row g-4 mt-2 mb-5" id="feedback-section">
        <div class="col-md-4">
            <div class="feedback-panel sticky-md-top" style="top: 92px; z-index: 100;">
                <h5 class="fw-bold text-dark mb-3" style="font-size: 16px;">Tổng quan đánh giá</h5>

                <div class="text-center py-4 rounded-4 mb-4" style="background-color: var(--bg-subtle); border: 1px solid var(--border-subtle);">
                    <h1 class="display-4 fw-bold text-dark mb-0" style="letter-spacing: -0.03em;">${totalFb > 0 ? String.format("%.1f", avgRating) : "5.0"}</h1>
                    <div class="my-2">
                        <c:forEach var="i" begin="1" end="5">
                            <i class="bi bi-star-fill ${i <= avgRating ? 'star-rating-orange' : 'star-rating-gray'} fs-5"></i>
                        </c:forEach>
                    </div>
                    <p class="text-muted mb-0 small">(${totalFb} nhận xét từ khách hàng)</p>
                </div>

                <div class="mb-4">
                    <c:forEach var="star" begin="1" end="5">
                        <c:set var="starIdx" value="${6 - star}"/>
                        <c:set var="starCount" value="${starIdx == 5 ? star5 : (starIdx == 4 ? star4 : (starIdx == 3 ? star3 : (starIdx == 2 ? star2 : star1)))}"/>
                        <c:set var="percent" value="${totalFb > 0 ? (starCount * 100 / totalFb) : 0}"/>
                        <div class="d-flex align-items-center mb-2 text-content-custom">
                            <span style="width: 45px;" class="fw-semibold text-dark">${starIdx} sao</span>
                            <div class="progress flex-grow-1 mx-2" style="height: 8px;">
                                <div class="progress-bar progress-bar-primary-custom" style="width: ${percent}%"></div>
                            </div>
                            <span style="width: 35px;" class="text-end text-muted small">${starCount}</span>
                        </div>
                    </c:forEach>
                </div>

                <div class="border-top pt-3">
                    <h6 class="fw-bold text-dark mb-2" style="font-size: 13px;">Bộ lọc theo số sao:</h6>
                    <div class="d-flex flex-wrap gap-2">
                        <a href="detail?pid=${detail.product_id}#feedback-section" class="btn btn-sm ${empty param.star ? 'btn-primary' : 'btn-outline-secondary'} py-1 px-3 rounded-pill small">Tất cả</a>
                        <c:forEach var="s" begin="1" end="5">
                            <c:set var="sIdx" value="${6 - s}"/>
                            <a href="detail?pid=${detail.product_id}&star=${sIdx}#feedback-section" class="btn btn-sm ${param.star == sIdx ? 'btn-primary' : 'btn-outline-secondary'} py-1 px-3 rounded-pill small">
                                ${sIdx} <i class="bi bi-star-fill small"></i>
                            </a>
                        </c:forEach>
                    </div>
                </div>

                <div class="border-top pt-4 mt-4 text-center">
                    <h4 class="fw-bold text-dark mb-2" style="font-size: 16px;">Đã mua sản phẩm này?</h4>
                    <p class="text-muted mb-3 small">Hãy chia sẻ trải nghiệm thực tế của bạn để giúp đỡ những người mua sau.</p>
                    <button class="btn btn-primary px-4 py-2 fw-semibold w-100 text-content-custom" onclick="toggleFeedbackForm()">
                        Viết đánh giá của bạn
                    </button>
                </div>
            </div>
        </div>

        <div class="col-md-8">
            <div class="feedback-panel mb-4">
                <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                    <h5 class="fw-bold text-dark mb-0" style="font-size: 16px;">Đánh giá từ khách hàng</h5>
                </div>

                <%-- Hộp tổng hợp đánh giá khách hàng bằng mô hình SVM --%>
                <c:if test="${sentimentAnalyzedTotal > 0}">
                    <div class="sentiment-summary-card">
                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <div class="d-flex align-items-center gap-2">
                                <span class="header-title">Tổng hợp cảm xúc đánh giá</span>
                                <span class="header-badge"><i class="bi bi-cpu me-1"></i>Mô hình SVM</span>
                            </div>
                            <span class="satisfaction-pill">
                                <i class="bi bi-shield-check me-1"></i>${sentimentPositiveRate}% hài lòng
                            </span>
                        </div>

                        <div class="sentiment-progress-bar">
                            <div class="bg-success" role="progressbar"
                                 style="width: ${(sentimentStats['POSITIVE'] * 100.0) / sentimentAnalyzedTotal}%;"
                                 title="Tích cực: ${sentimentStats['POSITIVE']}"></div>
                            <div class="bg-secondary opacity-50" role="progressbar"
                                 style="width: ${(sentimentStats['NEUTRAL'] * 100.0) / sentimentAnalyzedTotal}%;"
                                 title="Trung lập: ${sentimentStats['NEUTRAL']}"></div>
                            <div class="bg-danger" role="progressbar"
                                 style="width: ${(sentimentStats['NEGATIVE'] * 100.0) / sentimentAnalyzedTotal}%;"
                                 title="Tiêu cực: ${sentimentStats['NEGATIVE']}"></div>
                        </div>

                        <div class="sentiment-stats-row">
                            <div class="d-flex align-items-center" style="gap: 6px;">
                                <span class="sentiment-color-dot bg-success"></span>
                                <span>Tích cực: <strong class="text-success">${sentimentStats['POSITIVE']}</strong></span>
                            </div>
                            <div class="d-flex align-items-center" style="gap: 6px;">
                                <span class="sentiment-color-dot bg-secondary"></span>
                                <span>Trung lập: <strong class="text-secondary">${sentimentStats['NEUTRAL']}</strong></span>
                            </div>
                            <div class="d-flex align-items-center" style="gap: 6px;">
                                <span class="sentiment-color-dot bg-danger"></span>
                                <span>Tiêu cực: <strong class="text-danger">${sentimentStats['NEGATIVE']}</strong></span>
                            </div>
                            <div class="d-flex align-items-center" style="gap: 6px;">
                                <span class="sentiment-color-dot bg-dark"></span>
                                <span>Tổng cộng: <strong class="text-dark">${sentimentAnalyzedTotal}</strong></span>
                            </div>
                        </div>

                        <c:if test="${not empty aspectHighlights}">
                            <div class="sentiment-aspects-section">
                                <span class="text-muted fw-semibold" style="font-size: 12px; margin-right: 2px;"><i class="bi bi-tags me-1"></i>Khía cạnh:</span>
                                <c:forEach var="ah" items="${aspectHighlights}">
                                    <div class="aspect-highlight-pill">
                                        <span>${ah.aspectName}</span>
                                        <c:if test="${ah.positiveCount > 0}">
                                            <span class="text-success fw-bold">+${ah.positiveCount}</span>
                                        </c:if>
                                        <c:if test="${ah.negativeCount > 0}">
                                            <span class="text-danger fw-bold">-${ah.negativeCount}</span>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:if>
                    </div>
                </c:if>

                <c:choose>
                    <c:when test="${empty feedbackList}">
                        <div class="text-center py-5 text-muted">
                            <i class="bi bi-chat-square-dots display-3 opacity-25 d-block mb-3"></i>
                            Chưa có đánh giá nào phù hợp với bộ lọc hiện tại.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="fb" items="${feedbackList}">
                            <div class="feedback-card-item">
                                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                    <div class="d-flex align-items-center gap-3">
                                        <div class="user-avatar-circle">
                                            ${not empty fb.fullname ? fn:substring(fb.fullname, 0, 1) : 'U'}
                                        </div>
                                        <div>
                                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                                <span class="fw-semibold text-dark" style="font-size: 13.5px;">${fb.fullname}</span>
                                                <c:choose>
                                                    <c:when test="${fb.purchased}">
                                                        <span class="badge bg-light text-success border rounded-pill px-2 py-1" style="font-size: 10.5px; font-weight: 500;">Đã mua hàng</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-light text-muted border rounded-pill px-2 py-1" style="font-size: 10.5px; font-weight: 500;">Chưa mua hàng</span>
                                                    </c:otherwise>
                                                </c:choose>

                                                <c:if test="${fb.analysis != null}">
                                                    <c:set var="svmLabel" value="${not empty fb.analysis.finalLabel ? fb.analysis.finalLabel : fb.analysis.predictedLabel}"/>
                                                    <c:choose>
                                                        <c:when test="${svmLabel == 'POSITIVE'}">
                                                            <span class="badge-sentiment-pos" title="Mô hình SVM: Tích cực">Tích cực</span>
                                                        </c:when>
                                                        <c:when test="${svmLabel == 'NEGATIVE'}">
                                                            <span class="badge-sentiment-neg" title="Mô hình SVM: Tiêu cực">Tiêu cực</span>
                                                        </c:when>
                                                        <c:when test="${svmLabel == 'NEUTRAL'}">
                                                            <span class="badge-sentiment-neu" title="Mô hình SVM: Trung lập">Trung lập</span>
                                                        </c:when>
                                                    </c:choose>
                                                </c:if>
                                            </div>

                                            <div class="d-flex align-items-center gap-2 mt-1">
                                                <div class="d-inline-flex">
                                                    <c:forEach var="i" begin="1" end="5">
                                                        <i class="bi bi-star-fill ${i <= fb.rating ? 'star-rating-orange' : 'star-rating-gray'}" style="font-size: 11.5px;"></i>
                                                    </c:forEach>
                                                </div>
                                                <small class="text-muted" style="font-size: 11px;">• <fmt:formatDate value="${fb.created_at}" pattern="dd/MM/yyyy HH:mm"/></small>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <p class="text-dark my-2" style="word-break: break-word; white-space: pre-line; font-size: 13.5px; line-height: 1.6;">${fb.comment}</p>

                                <c:set var="mediaList" value="${mediaMap[fb.feedback_id]}"/>
                                <c:if test="${not empty mediaList}">
                                    <div class="d-flex gap-2 flex-wrap my-2">
                                        <c:forEach var="media" items="${mediaList}">
                                            <div class="position-relative border rounded-3 overflow-hidden bg-light"
                                                 style="width: 72px; height: 72px; cursor: pointer;"
                                                 onclick="viewMediaFull('${pageContext.request.contextPath}/${media.media_url}', '${media.media_type}')">
                                                <c:choose>
                                                    <c:when test="${media.media_type == 'image'}">
                                                        <img src="${pageContext.request.contextPath}/${media.media_url}" class="w-100 h-100" style="object-fit: cover;">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="w-100 h-100 d-flex align-items-center justify-content-center position-relative">
                                                            <video src="${pageContext.request.contextPath}/${media.media_url}" class="w-100 h-100" style="object-fit: cover;"></video>
                                                            <i class="bi bi-play-circle-fill text-white position-absolute fs-5"></i>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>

                                <c:set var="reply" value="${replyMap[fb.feedback_id]}"/>
                                <c:if test="${not empty reply}">
                                    <div class="p-3 bg-light border-start border-primary border-3 rounded-end my-2 small text-muted">
                                        <div class="fw-semibold text-dark mb-1">Phản hồi từ cửa hàng:</div>
                                        <div style="white-space: pre-line;">${reply.reply_text}</div>
                                        <div class="text-end text-muted opacity-75 mt-1" style="font-size: 11px;"><fmt:formatDate value="${reply.replied_at}" pattern="dd/MM/yyyy HH:mm"/></div>
                                    </div>
                                </c:if>

                                <div class="d-flex align-items-center gap-2 mt-3 pt-2 border-top">
                                    <button type="button"
                                            class="btn btn-sm py-1 px-3 reaction-btn like-btn ${fb.userReaction == 1 ? 'btn-primary text-white' : 'btn-outline-secondary'}"
                                            data-id="${fb.feedback_id}"
                                            onclick="handleReaction(this, 1)"
                                            style="font-size: 12px;">
                                        <i class="bi ${fb.userReaction == 1 ? 'bi-hand-thumbs-up-fill' : 'bi-hand-thumbs-up'}"></i>
                                        Thích (<span class="like-count">${fb.likes}</span>)
                                    </button>

                                    <button type="button"
                                            class="btn btn-sm py-1 px-3 reaction-btn dislike-btn ${fb.userReaction == -1 ? 'btn-danger text-white' : 'btn-outline-secondary'}"
                                            data-id="${fb.feedback_id}"
                                            onclick="handleReaction(this, -1)"
                                            style="font-size: 12px;">
                                        <i class="bi ${fb.userReaction == -1 ? 'bi-hand-thumbs-down-fill' : 'bi-hand-thumbs-down'}"></i>
                                        Không thích (<span class="dislike-count">${fb.dislikes}</span>)
                                    </button>

                                    <c:if test="${sessionScope.acc != null && sessionScope.acc.user_id == fb.user_id}">
                                        <button class="btn btn-sm btn-outline-warning py-1 px-3 ms-auto rounded-pill"
                                                data-id="${fb.feedback_id}" data-rating="${fb.rating}" data-comment="${fb.comment}"
                                                onclick="openEditModalWithData(this)"
                                                style="font-size: 12px;">
                                            Sửa
                                        </button>
                                    </c:if>
                                </div>
                            </div>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="feedback-panel" id="form-feedback-container" style="display: none;">
                <h5 class="fw-bold text-dark mb-3" style="font-size: 16px;">Gửi đánh giá của bạn</h5>

                <c:choose>
                    <c:when test="${empty sessionScope.acc}">
                        <div class="alert alert-light border rounded-4 m-0 text-center py-4 text-content-custom">
                            <i class="bi bi-exclamation-triangle-fill fs-4 d-block mb-2 text-dark"></i>
                            Vui lòng <a href="${pageContext.request.contextPath}/login?url=detail%3Fpid%3D${detail.product_id}" class="fw-bold text-decoration-underline text-dark">đăng nhập</a> tài khoản của bạn để có thể viết bình luận bình chọn cho sản phẩm này.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <form action="add-feedback" method="post" enctype="multipart/form-data" class="text-content-custom">
                            <input type="hidden" name="productId" value="${detail.product_id}">

                            <div class="mb-3">
                                <label class="form-label fw-bold text-dark">1. Chọn số sao đánh giá sản phẩm: <span class="text-danger">*</span></label>
                                <div class="d-flex gap-2 fs-4">
                                    <select class="form-select w-auto" name="rating" required style="font-size: 14px;">
                                        <option value="5">⭐⭐⭐⭐⭐ 5 Sao (Rất tốt)</option>
                                        <option value="4">⭐⭐⭐⭐ 4 Sao (Tốt)</option>
                                        <option value="3">⭐⭐⭐ 3 Sao (Bình thường)</option>
                                        <option value="2">⭐⭐ 2 Sao (Tệ)</option>
                                        <option value="1">⭐ 1 Sao (Quá tệ)</option>
                                    </select>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="fbCommentText" class="form-label fw-bold text-dark">2. Viết nội dung nhận xét chi tiết: <span class="text-danger">*</span></label>
                                <textarea class="form-control" name="comment" id="fbCommentText" rows="4"
                                          placeholder="Nhập cảm nhận thực tế khi sử dụng sản phẩm (Tối thiểu 10 ký tự)..." required style="font-size: 13.5px;"></textarea>
                            </div>

                            <div class="row g-3 mb-4">
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold text-dark small">Đính kèm hình ảnh (Tối đa 3 ảnh):</label>
                                    <input type="file" class="form-control" name="imageFiles" id="imageFilesInput" accept="image/*" multiple style="font-size: 13px;">
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-semibold text-dark small">Đính kèm Clip ngắn (Tối đa 1 video):</label>
                                    <input type="file" class="form-control" name="videoFile" id="videoFileInput" accept="video/*" style="font-size: 13px;">
                                </div>
                            </div>

                            <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold" style="font-size: 14px;">Gửi nhận xét</button>
                        </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<!-- MODAL SỬA FEEDBACK -->
<div class="modal fade" id="editFeedbackModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg rounded-4">
            <form action="edit-feedback" method="post">
                <input type="hidden" name="productId" value="${detail.product_id}">
                <input type="hidden" name="feedbackId" id="editFbId">

                <div class="modal-header border-bottom py-3 px-4">
                    <h5 class="modal-title fw-bold text-dark" style="font-size: 15px;">Chỉnh sửa đánh giá</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body px-4 py-3 text-content-custom">
                    <div class="mb-3">
                        <label class="form-label fw-bold text-dark">Thay đổi số sao bình chọn:</label>
                        <select class="form-select" name="rating" id="editFbRating" style="font-size: 13.5px;">
                            <option value="5">⭐⭐⭐⭐⭐ 5 Sao</option>
                            <option value="4">⭐⭐⭐⭐ 4 Sao</option>
                            <option value="3">⭐⭐⭐ 3 Sao</option>
                            <option value="2">⭐⭐ 2 Sao</option>
                            <option value="1">⭐ 1 Sao</option>
                        </select>
                    </div>
                    <div class="mb-2">
                        <label class="form-label fw-bold text-dark">Chỉnh sửa chữ bình luận:</label>
                        <textarea class="form-control" name="comment" id="editFbComment" rows="4" required style="font-size: 13.5px;"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top py-3 px-4">
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-4" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-sm btn-primary rounded-pill px-4 fw-semibold">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- LIGHTBOX XEM ẢNH -->
<div id="productLightbox" onclick="closeLightbox()">
    <button class="btn btn-light btn-sm position-absolute rounded-circle p-2" style="top:24px; right:24px; width:42px; height:42px;" onclick="closeLightbox()"><i class="bi bi-x-lg"></i></button>
    <button class="btn btn-light btn-lg position-absolute rounded-circle p-2" style="left:24px; top:50%; transform:translateY(-50%); width:50px; height:50px;" onclick="event.stopPropagation(); changeLightboxImage(-1)"><i class="bi bi-chevron-left"></i></button>
    <img id="lightboxImg" src="" style="max-width: 85%; max-height: 85%; object-fit: contain; border-radius: 12px; box-shadow: 0 10px 40px rgba(0,0,0,0.5);" onclick="event.stopPropagation()">
    <button class="btn btn-light btn-lg position-absolute rounded-circle p-2" style="right:24px; top:50%; transform:translateY(-50%); width:50px; height:50px;" onclick="event.stopPropagation(); changeLightboxImage(1)"><i class="bi bi-chevron-right"></i></button>
</div>

<!-- SCRIPTS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<script>
    function toggleFeedbackForm() {
        const formContainer = document.getElementById('form-feedback-container');
        if (formContainer.style.display === 'none') {
            formContainer.style.display = 'block';
            formContainer.scrollIntoView({ behavior: 'smooth' });
        } else {
            formContainer.style.display = 'none';
        }
    }

    document.addEventListener("DOMContentLoaded", function() {
        const imgInput = document.getElementById('imageFilesInput');
        const vidInput = document.getElementById('videoFileInput');

        if(imgInput) {
            imgInput.addEventListener('change', function() {
                if (this.files.length > 3) {
                    Swal.fire({ icon: 'warning', title: 'Quá số lượng ảnh', text: 'Bạn chỉ được chọn tối đa 3 hình ảnh. Vui lòng chọn lại!', confirmButtonColor: '#111111' });
                    this.value = '';
                }
            });
        }

        if(vidInput) {
            vidInput.addEventListener('change', function() {
                if (this.files.length > 1) {
                    Swal.fire({ icon: 'warning', title: 'Quá số lượng video', text: 'Bạn chỉ được chọn tối đa 1 video clip!', confirmButtonColor: '#111111' });
                    this.value = '';
                }
            });
        }

        setTimeout(initZoom, 300);
    });

    function handleReaction(button, type) {
        const feedbackId = button.getAttribute('data-id');
        const container = button.parentElement;

        const likeBtn = container.querySelector('.like-btn');
        const dislikeBtn = container.querySelector('.dislike-btn');

        const likeCountSpan = likeBtn.querySelector('.like-count');
        const dislikeCountSpan = dislikeBtn.querySelector('.dislike-count');

        $.ajax({
            url: '${pageContext.request.contextPath}/reaction-feedback',
            type: 'POST',
            data: {
                feedbackId: feedbackId,
                type: type
            },
            success: function(response) {
                if (response === 'login_required') {
                    Swal.fire({
                        icon: 'warning',
                        title: 'Yêu cầu đăng nhập',
                        text: 'Vui lòng đăng nhập tài khoản để thực hiện tính năng tương tác!',
                        confirmButtonColor: '#111111'
                    });
                    return;
                }

                if (response === 'error') {
                    Swal.fire({ icon: 'error', title: 'Lỗi', text: 'Thao tác không thành công!' });
                    return;
                }

                let likes = parseInt(likeCountSpan.innerText);
                let dislikes = parseInt(dislikeCountSpan.innerText);

                const wasLikeActive = likeBtn.classList.contains('btn-primary');
                const wasDislikeActive = dislikeBtn.classList.contains('btn-danger');

                likeBtn.className = "btn btn-sm py-1 px-3 reaction-btn like-btn btn-outline-secondary";
                likeBtn.querySelector('i').className = "bi bi-hand-thumbs-up";

                dislikeBtn.className = "btn btn-sm py-1 px-3 reaction-btn dislike-btn btn-outline-secondary";
                dislikeBtn.querySelector('i').className = "bi bi-hand-thumbs-down";

                if (response === 'liked') {
                    likeBtn.classList.remove('btn-outline-secondary');
                    likeBtn.classList.add('btn-primary', 'text-white');
                    likeBtn.querySelector('i').className = "bi bi-hand-thumbs-up-fill";

                    likeCountSpan.innerText = likes + 1;
                    if (wasDislikeActive && dislikes > 0) {
                        dislikeCountSpan.innerText = dislikes - 1;
                    }
                }
                else if (response === 'disliked') {
                    dislikeBtn.classList.remove('btn-outline-secondary');
                    dislikeBtn.classList.add('btn-danger', 'text-white');
                    dislikeBtn.querySelector('i').className = "bi bi-hand-thumbs-down-fill";

                    dislikeCountSpan.innerText = dislikes + 1;
                    if (wasLikeActive && likes > 0) {
                        likeCountSpan.innerText = likes - 1;
                    }
                }
                else if (response === 'cleared') {
                    if (type === 1) {
                        likeCountSpan.innerText = Math.max(0, likes - 1);
                    } else {
                        dislikeCountSpan.innerText = Math.max(0, dislikes - 1);
                    }
                }
            },
            error: function() {
                Swal.fire({ icon: 'error', title: 'Lỗi', text: 'Mất kết nối tới máy chủ!' });
            }
        });
    }

    // HÀM THÊM VÀO GIỎ HÀNG KHÔNG RELOAD TRANG (AJAX)
    function addToCartAsync(productId) {
        $.ajax({
            url: '${pageContext.request.contextPath}/add-to-cart',
            type: 'GET',
            data: {
                id: productId,
                action: 'ajax'
            },
            success: function(response) {
                Swal.fire({
                    icon: 'success',
                    title: 'Đã thêm vào giỏ hàng!',
                    text: 'Sản phẩm đã được thêm vào giỏ hàng thành công.',
                    showConfirmButton: false,
                    timer: 1500
                });
            },
            error: function() {
                window.location.href = '${pageContext.request.contextPath}/add-to-cart?id=' + productId;
            }
        });
    }

    function checkLoginBeforeAction(isLoggedIn, actionType, relatedProductId) {
        if (isLoggedIn === 'true') {
            if (actionType === 'cart') {
                addToCartAsync('${detail.product_id}');
            } else if (actionType === 'cart_related') {
                addToCartAsync(relatedProductId);
            } else if (actionType === 'buy') {
                window.location.href = 'add-to-cart?id=${detail.product_id}&action=buynow';
            }
        } else {
            let pid = (actionType === 'cart_related') ? relatedProductId : '${detail.product_id}';
            const currentUrl = encodeURIComponent("detail?pid=" + pid);

            Swal.fire({
                title: 'Yêu cầu đăng nhập',
                text: 'Bạn cần đăng nhập tài khoản để thực hiện chức năng mua sắm này!',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#111111',
                cancelButtonColor: '#6c757d',
                confirmButtonText: 'Đăng nhập ngay',
                cancelButtonText: 'Hủy bỏ'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "${pageContext.request.contextPath}/login?url=" + currentUrl;
                }
            });
        }
    }

    function openEditModalWithData(element) {
        var id = element.getAttribute('data-id');
        var rating = element.getAttribute('data-rating');
        var comment = element.getAttribute('data-comment');

        document.getElementById('editFbId').value = id;
        document.getElementById('editFbRating').value = rating;
        document.getElementById('editFbComment').value = comment;

        var myModal = new bootstrap.Modal(document.getElementById('editFeedbackModal'));
        myModal.show();
    }

    function viewMediaFull(url, type) {
        if (type === 'image') {
            Swal.fire({
                imageUrl: url,
                imageAlt: 'Feedback Image',
                showConfirmButton: false,
                showCloseButton: true,
                customClass: { popup: 'bg-transparent border-0' }
            });
        } else if (type === 'video') {
            Swal.fire({
                html: `<video controls autoplay class="w-100 rounded shadow-lg"><source src="${url}" type="video/mp4"></video>`,
                showConfirmButton: false,
                showCloseButton: true,
                customClass: { popup: 'bg-transparent border-0' }
            });
        }
    }

    let imageList = [];
    <c:forEach items="${productImages}" var="img">
    imageList.push('${pageContext.request.contextPath}/${img}');
    </c:forEach>

    let currentIndex = 0;

    function initZoom() {
        const img = document.getElementById("mainProductImg");
        const lens = document.getElementById("lens");
        const result = document.getElementById("myresult");
        const zoomArea = document.getElementById("zoomArea");
        if(!img || !lens || !result || !zoomArea) return;

        const moveLens = (e) => {
            lens.style.display = "block";
            result.style.display = "block";

            const rect = img.getBoundingClientRect();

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

        zoomArea.removeEventListener("mousemove", moveLens);
        zoomArea.addEventListener("mousemove", moveLens);

        zoomArea.addEventListener("mouseleave", () => {
            lens.style.display = "none";
            result.style.display = "none";
        });
    }

    function changeImage(newSrc, element, index) {
        currentIndex = index;
        const mainImg = document.getElementById('mainProductImg');
        if(!mainImg) return;
        mainImg.style.opacity = '0';
        setTimeout(() => {
            mainImg.src = newSrc;
            mainImg.style.opacity = '1';
            initZoom();
        }, 200);
        document.querySelectorAll('.thumb-box').forEach(box => box.classList.remove('active-thumb'));
        element.parentElement.classList.add('active-thumb');
        const resEl = document.getElementById("myresult");
        if(resEl) resEl.style.backgroundImage = "url('" + newSrc + "')";
    }

    function openLightbox() {
        document.getElementById("productLightbox").style.display = "flex";
        document.getElementById("lightboxImg").src = imageList[currentIndex];
    }

    function closeLightbox() {
        document.getElementById("productLightbox").style.display = "none";
    }

    function changeLightboxImage(step) {
        if(imageList.length === 0) return;
        currentIndex = (currentIndex + step + imageList.length) % imageList.length;
        const newSrc = imageList[currentIndex];
        document.getElementById("lightboxImg").src = newSrc;
        const mainImg = document.getElementById('mainProductImg');
        if(mainImg) mainImg.src = newSrc;
        const thumbs = document.querySelectorAll('.thumb-box');
        thumbs.forEach(t => t.classList.remove('active-thumb'));
        if(thumbs[currentIndex]) thumbs[currentIndex].classList.add('active-thumb');
        initZoom();
    }

    window.addEventListener("load", initZoom);
    window.addEventListener("resize", initZoom);

    document.addEventListener("DOMContentLoaded", function() {
        <c:if test="${not empty sessionScope.errorFb}">
        Swal.fire({ icon: 'error', title: 'Thao tác thất bại', text: '${sessionScope.errorFb}', confirmButtonColor: '#dc3545' });
        <c:remove var="errorFb" scope="session" />
        </c:if>
        <c:if test="${not empty sessionScope.successFb}">
        Swal.fire({ icon: 'success', title: 'Thành công', text: '${sessionScope.successFb}', confirmButtonColor: '#198754' });
        <c:remove var="successFb" scope="session" />
        </c:if>
    });
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>
```[cite: 5]

*(Các thay đổi chính: Tách rõ các khối **Sản phẩm chính**, **Sản phẩm tương tự**, **Tổng quan đánh giá**, **Danh sách nhận xét** và **Form đánh giá** thành các panel bo góc `20px` với viền mảnh `#e5e5e7`, đóng khung ảnh zoom và ảnh tương tự trên nền `#f7f7f7`, chuyển toàn bộ nút hành động, bộ lọc sao, badge giảm giá, reaction và avatar sang tông Đen/Trắng/Xám dạng pill bo tròn).*[cite: 5]