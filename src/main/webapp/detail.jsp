<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>${detail.product_name} - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">

    <style>
        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f8f9fa;
            color: #4a4a4a;
        }

        .custom-wrapper-1200 {
            max-width: 1200px !important;
            margin-left: auto !important;
            margin-right: auto !important;
            font-size: 13px;
            color: #4a4a4a;
        }

        .main-product-title {
            font-size: 24px !important;
            font-weight: 700;
            color: #333333 !important;
        }

        .section-title-custom {
            font-size: 20px !important;
            font-weight: 700;
            color: #333333 !important;
        }

        .main-product-price {
            font-size: 32px !important;
            font-weight: 700;
            color: #007bff !important;
        }

        .text-content-custom, .product-description, .feedback-text-content {
            font-size: 13px !important;
            color: #4a4a4a !important;
            line-height: 1.6;
        }

        .related-price-text {
            font-size: 14px !important;
            font-weight: 700;
            color: #007bff !important;
        }

        .btn-action-main {
            height: 39px !important;
            font-size: 14px !important;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 500;
        }

        .btn-action-primary {
            background-color: #007bff !important;
            border-color: #007bff !important;
            color: #ffffff !important;
        }
        .btn-action-primary:hover {
            background-color: #0056b3 !important;
            border-color: #0056b3 !important;
        }
        .btn-action-outline {
            color: #333333 !important;
            border-color: #333333 !important;
            background-color: transparent !important;
        }
        .btn-action-outline:hover {
            background-color: #333333 !important;
            color: #ffffff !important;
        }

        /* --- ZOOM AREA RE-FIXED --- */
        #zoomArea {
            position: relative;
            cursor: crosshair;
            background: #fff;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            width: 100%;
        }
        #mainProductImg {
            width: 100%;
            height: 400px;
            object-fit: contain;
            display: block;
        }
        #lens {
            position: absolute;
            border: 1px solid #007bff;
            background-color: rgba(0, 123, 255, 0.15);
            width: 150px;
            height: 150px;
            display: none;
            pointer-events: none;
            z-index: 10;
        }
        #myresult {
            position: absolute;
            top: 0;
            left: 102%;
            width: 100%;
            height: 100%;
            background-repeat: no-repeat;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            display: none;
            z-index: 999;
            background-color: #fff;
        }

        .thumb-box {
            width: 70px;
            height: 70px;
            border: 2px solid transparent;
            border-radius: 8px;
            padding: 4px;
            cursor: pointer;
            background: #fff;
            transition: all 0.2s;
        }
        .thumb-box:hover, .active-thumb {
            border-color: #007bff;
        }
        .thumb-box img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        #productLightbox {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0,0,0,0.85);
            z-index: 10000;
            display: none;
            align-items: center;
            justify-content: center;
        }

        .star-rating-orange { color: #ffc107; }
        .star-rating-gray { color: #e4e5e9; }
        .progress-bar-primary-custom {
            background-color: #007bff !important;
        }

        /* --- HIỆU ỨNG THẺ SẢN PHẨM TƯƠNG TỰ --- */
        .related-product-card {
            transition: all 0.25s ease-in-out;
            border-radius: 12px;
            overflow: hidden;
        }
        .related-product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.1) !important;
        }
        .related-product-card .card-img-top {
            transition: transform 0.3s ease;
        }
        .related-product-card:hover .card-img-top {
            transform: scale(1.06);
        }
        /* --- SENTIMENT ANALYSIS & FEEDBACK SUMMARY (SVM) --- */
        .sentiment-summary-card {
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 20px 22px;
            margin-bottom: 24px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.02);
        }
        .sentiment-summary-card .header-title {
            font-size: 14.5px;
            font-weight: 700;
            color: #0f172a;
        }
        .sentiment-summary-card .header-badge {
            background: #ffffff;
            color: #2563eb;
            border: 1px solid #dbeafe;
            font-size: 11px;
            font-weight: 600;
            padding: 3px 9px;
            border-radius: 9999px;
            display: inline-flex;
            align-items: center;
        }
        .sentiment-summary-card .satisfaction-pill {
            background: #ecfdf5;
            color: #059669;
            border: 1px solid #a7f3d0;
            font-size: 13px;
            font-weight: 700;
            padding: 4px 12px;
            border-radius: 9999px;
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }
        .sentiment-progress-bar {
            height: 8px;
            border-radius: 9999px;
            background-color: #e2e8f0;
            overflow: hidden;
            display: flex;
            margin: 14px 0;
            box-shadow: inset 0 1px 2px rgba(0, 0, 0, 0.05);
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
            color: #64748b;
        }
        .sentiment-aspects-section {
            border-top: 1px solid #e2e8f0;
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
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            padding: 4px 10px;
            font-size: 12px;
            color: #334155;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
            transition: all 0.15s ease-in-out;
            white-space: nowrap;
        }
        .aspect-highlight-pill:hover {
            border-color: #94a3b8;
            background: #f8fafc;
        }
        .feedback-card-item {
            background: #ffffff;
            border: 1px solid #e9ecef;
            border-radius: 10px;
            padding: 16px 18px;
            margin-bottom: 12px;
        }
        .user-avatar-circle {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background-color: #f1f5f9;
            color: #475569;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 600;
            font-size: 14px;
            flex-shrink: 0;
            border: 1px solid #e2e8f0;
        }
        .badge-sentiment-pos {
            background-color: #f0fdf4;
            color: #15803d;
            border: 1px solid #bbf7d0;
            font-size: 11px;
            font-weight: 500;
            padding: 2px 7px;
            border-radius: 4px;
        }
        .badge-sentiment-neg {
            background-color: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
            font-size: 11px;
            font-weight: 500;
            padding: 2px 7px;
            border-radius: 4px;
        }
        .badge-sentiment-neu {
            background-color: #f8fafc;
            color: #475569;
            border: 1px solid #e2e8f0;
            font-size: 11px;
            font-weight: 500;
            padding: 2px 7px;
            border-radius: 4px;
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<!-- BREADCRUMB -->
<div class="bg-white border-bottom py-2 mb-4">
    <div class="container custom-wrapper-1200">
        <nav aria-label="breadcrumb" class="m-0">
            <ol class="breadcrumb m-0" style="font-size: 0.85rem; letter-spacing: 0.3px;">
                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home" class="text-decoration-none text-secondary" style="color: #6c757d !important;">
                        Trang chủ
                    </a>
                </li>

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home?cateID=${currCate.category_id}" class="text-decoration-none text-secondary" style="color: #6c757d !important;">
                        ${not empty currCate.category_name ? currCate.category_name : 'Danh mục'}
                    </a>
                </li>

                <li class="breadcrumb-item d-flex align-items-center">
                    <a href="${pageContext.request.contextPath}/home?cateID=${currCate.category_id}&brandId=${detail.brand_id}" class="text-decoration-none text-secondary" style="color: #6c757d !important;">
                        ${not empty detailBrandName ? detailBrandName : 'Thương hiệu'}
                    </a>
                </li>

                <li class="breadcrumb-item active fw-bold text-truncate" style="max-width: 400px; color: #212529 !important;" aria-current="page">
                    ${detail.product_name}
                </li>
            </ol>
        </nav>
    </div>
</div>

<!-- THÔNG TIN SẢN PHẨM CHÍNH -->
<div class="container my-4 custom-wrapper-1200">
    <div class="row g-4 bg-white p-4 rounded-4 shadow-sm">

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
                <h2 class="main-product-title mb-2">${detail.product_name}</h2>

                <div class="d-flex align-items-center gap-3 mb-3 text-content-custom">
                    <div class="text-nowrap">
                        <c:forEach var="i" begin="1" end="5">
                            <i class="bi bi-star-fill ${i <= avgRating ? 'star-rating-orange' : 'star-rating-gray'}"></i>
                        </c:forEach>
                        <span class="ms-1 fw-bold text-dark">${avgRating > 0 ? avgRating : '5.0'}</span>
                    </div>
                    <span class="text-muted">|</span>
                    <span class="text-muted"><i class="bi bi-chat-left-text me-1"></i>${totalFb} Đánh giá</span>
                    <span class="text-muted">|</span>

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

                <div class="p-3 bg-light rounded-3 mb-4">
                    <c:choose>
                        <c:when test="${detail.discount_percent > 0}">
                            <div class="d-flex align-items-baseline gap-3 flex-wrap">
                                <span class="main-product-price">
                                    <fmt:formatNumber value="${detail.price * (1 - detail.discount_percent/100)}" pattern="#,###"/>đ
                                </span>
                                <span class="text-muted text-decoration-line-through fs-5">
                                    <fmt:formatNumber value="${detail.price}" pattern="#,###"/>đ
                                </span>
                                <span class="badge bg-danger rounded-pill px-2 py-1" style="font-size: 0.75rem;">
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
                    <h6 class="fw-bold text-dark mb-2" style="font-size: 14px;">Mô tả sản phẩm:</h6>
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
                        <button type="button" class="btn btn-secondary disabled w-100 py-2 fw-bold opacity-50" style="font-size: 15px; cursor: not-allowed;">
                            <i class="bi bi-x-circle me-2"></i>SẢN PHẨM TẠM HẾT HÀNG
                        </button>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- SẢN PHẨM TƯƠNG TỰ -->
    <c:if test="${not empty listRelated}">
        <div class="mt-5 pt-2">
            <div class="d-flex align-items-center justify-content-between mb-3">
                <h5 class="section-title-custom border-start border-primary border-4 ps-2 m-0">
                    SẢN PHẨM TƯƠNG TỰ
                </h5>

            </div>

            <div class="row g-3 row-cols-2 row-cols-md-4 row-cols-lg-5">
                <c:forEach items="${listRelated}" var="r">
                    <div class="col">
                        <div class="card h-100 border-0 shadow-sm p-2 position-relative related-product-card bg-white"
                             style="cursor: pointer; font-size: 13px;"
                             onclick="window.location.href='detail?pid=${r.product_id}'">

                            <c:if test="${r.discount_percent > 0}">
                                <span class="badge bg-danger position-absolute shadow-sm"
                                      style="top:10px; left:10px; z-index:2; font-size: 11px; font-weight: 600;">
                                    -${r.discount_percent}%
                                </span>
                            </c:if>

                            <div class="text-center overflow-hidden rounded-3 bg-light p-2" style="height: 150px;">
                                <img src="${pageContext.request.contextPath}/${r.image_url}"
                                     class="card-img-top w-100 h-100"
                                     style="object-fit: contain;"
                                     alt="${r.product_name}">
                            </div>

                            <div class="card-body p-0 mt-2 d-flex flex-column">
                                <h6 class="card-title text-dark fw-medium mb-1"
                                    style="font-size: 13px; line-height: 1.4; height: 36px; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;"
                                    title="${r.product_name}">
                                        ${r.product_name}
                                </h6>

                                <div class="my-2 d-flex align-items-baseline gap-1 flex-wrap">
                                    <c:choose>
                                        <c:when test="${r.discount_percent > 0}">
                                            <span class="related-price-text fw-bold text-primary" style="font-size: 14px;">
                                                <fmt:formatNumber value="${r.price * (1 - r.discount_percent/100)}" pattern="#,###" />đ
                                            </span>
                                            <span class="text-muted text-decoration-line-through" style="font-size: 11px;">
                                                <fmt:formatNumber value="${r.price}" pattern="#,###" />đ
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="related-price-text fw-bold text-primary" style="font-size: 14px;">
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
                                                    class="btn btn-outline-primary w-100 py-1.5 d-flex align-items-center justify-content-center rounded-3 shadow-sm"
                                                    style="font-size: 12px; font-weight: 500;">
                                                <i class="bi bi-cart-plus me-1 fs-6"></i>Thêm vào giỏ
                                            </button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button" disabled
                                                    class="btn btn-secondary w-100 py-1.5 opacity-50 rounded-3 shadow-sm"
                                                    style="font-size: 12px; font-weight: 500;">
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
    <div class="row g-4 mt-4" id="feedback-section">
        <div class="col-md-4">
            <div class="card border shadow-sm p-4 rounded-3 bg-white sticky-md-top" style="top: 115px; z-index: 100; border-color: #eaecf0 !important;">
                <h5 class="fw-bold text-dark mb-3" style="font-size: 16px;">Tổng quan đánh giá</h5>

                <div class="text-center py-3 bg-light rounded-3 mb-4">
                    <h1 class="display-4 fw-bold text-dark mb-0">${totalFb > 0 ? String.format("%.1f", avgRating) : "5.0"}</h1>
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
                    <div class="d-flex flex-wrap gap-1.5">
                        <a href="detail?pid=${detail.product_id}#feedback-section" class="btn btn-sm ${empty param.star ? 'btn-primary' : 'btn-outline-secondary'} py-1 px-2.5 rounded-pill small">Tất cả</a>
                        <c:forEach var="s" begin="1" end="5">
                            <c:set var="sIdx" value="${6 - s}"/>
                            <a href="detail?pid=${detail.product_id}&star=${sIdx}#feedback-section" class="btn btn-sm ${param.star == sIdx ? 'btn-primary' : 'btn-outline-secondary'} py-1 px-2.5 rounded-pill small">
                                    ${sIdx} <i class="bi bi-star-fill small"></i>
                            </a>
                        </c:forEach>
                    </div>
                </div>

                <div class="border-top pt-4 mt-4 text-center">
                    <h4 class="section-title-custom mb-2">Đã mua sản phẩm này?</h4>
                    <p class="text-muted mb-3">Hãy chia sẻ trải nghiệm thực tế của bạn để giúp đỡ những người mua sau.</p>
                    <button class="btn btn-primary rounded-3 px-4 py-2 fw-medium w-100 shadow-sm text-content-custom" onclick="toggleFeedbackForm()">
                        Viết đánh giá của bạn
                    </button>
                </div>
            </div>
        </div>

        <div class="col-md-8">
            <div class="card border shadow-sm p-4 rounded-3 bg-white mb-4" style="border-color: #eaecf0 !important;">
                <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                    <h5 class="fw-bold text-dark mb-0" style="font-size: 16px;">Đánh giá từ khách hàng</h5>
                </div>

                <%-- Hộp tổng hợp đánh giá khách hàng bằng mô hình SVM --%>
                <c:if test="${sentimentAnalyzedTotal > 0}">
                    <div class="sentiment-summary-card">
                        <%-- Hàng tiêu đề: Rõ ràng, có khoảng thở và badge chuyên nghiệp --%>
                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <div class="d-flex align-items-center gap-2">
                                <span class="header-title">Tổng hợp cảm xúc đánh giá</span>
                                <span class="header-badge"><i class="bi bi-cpu me-1"></i>Mô hình SVM</span>
                            </div>
                            <span class="satisfaction-pill">
                                <i class="bi bi-shield-check me-1"></i>${sentimentPositiveRate}% hài lòng
                            </span>
                        </div>

                        <%-- Thanh phân bố cảm xúc: Dày dặn 8px, bo góc tròn, margin tách bạch --%>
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

                        <%-- Hàng thống kê 4 nhóm: Phân bố đều, có chấm màu định danh, không đè lằn kẻ --%>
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

                        <%-- Khía cạnh nổi bật: Tách biệt bằng đường kẻ mượt mà, khoảng cách thoáng đãng --%>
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
                                    <div class="d-flex align-items-center gap-2.5">
                                        <div class="user-avatar-circle">
                                            ${not empty fb.fullname ? fn:substring(fb.fullname, 0, 1) : 'U'}
                                        </div>
                                        <div>
                                            <div class="d-flex align-items-center gap-2 flex-wrap">
                                                <span class="fw-semibold text-dark" style="font-size: 13.5px;">${fb.fullname}</span>
                                                <c:choose>
                                                    <c:when test="${fb.purchased}">
                                                        <span class="badge bg-light text-success border px-2 py-0.5" style="font-size: 10.5px; font-weight: 500;">Đã mua hàng</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-light text-muted border px-2 py-0.5" style="font-size: 10.5px; font-weight: 500;">Chưa mua hàng</span>
                                                    </c:otherwise>
                                                </c:choose>

                                                <%-- Nhãn phân loại cảm xúc SVM tinh gọn chuẩn UX --%>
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

                                <p class="text-dark my-2 ps-0.5" style="word-break: break-word; white-space: pre-line; font-size: 13.5px; line-height: 1.6;">${fb.comment}</p>

                                <c:set var="mediaList" value="${mediaMap[fb.feedback_id]}"/>
                                <c:if test="${not empty mediaList}">
                                    <div class="d-flex gap-2 flex-wrap my-2.5 ps-0.5">
                                        <c:forEach var="media" items="${mediaList}">
                                            <div class="position-relative border rounded overflow-hidden shadow-sm bg-light"
                                                 style="width: 70px; height: 70px; cursor: pointer;"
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
                                    <div class="p-2.5 bg-light border-start border-primary border-2 rounded-end my-2 ms-0.5 small text-muted">
                                        <div class="fw-semibold text-primary mb-1">Phản hồi từ cửa hàng:</div>
                                        <div style="white-space: pre-line;">${reply.reply_text}</div>
                                        <div class="text-end text-muted opacity-75" style="font-size: 11px;"><fmt:formatDate value="${reply.replied_at}" pattern="dd/MM/yyyy HH:mm"/></div>
                                    </div>
                                </c:if>

                                <div class="d-flex align-items-center gap-2 mt-2 pt-2 border-top">
                                    <button type="button"
                                            class="btn btn-sm py-1 px-2.5 reaction-btn like-btn ${fb.userReaction == 1 ? 'btn-primary text-white' : 'btn-outline-secondary'}"
                                            data-id="${fb.feedback_id}"
                                            onclick="handleReaction(this, 1)"
                                            style="font-size: 12px;">
                                        <i class="bi ${fb.userReaction == 1 ? 'bi-hand-thumbs-up-fill' : 'bi-hand-thumbs-up'}"></i>
                                        Thích (<span class="like-count">${fb.likes}</span>)
                                    </button>

                                    <button type="button"
                                            class="btn btn-sm py-1 px-2.5 reaction-btn dislike-btn ${fb.userReaction == -1 ? 'btn-danger text-white' : 'btn-outline-secondary'}"
                                            data-id="${fb.feedback_id}"
                                            onclick="handleReaction(this, -1)"
                                            style="font-size: 12px;">
                                        <i class="bi ${fb.userReaction == -1 ? 'bi-hand-thumbs-down-fill' : 'bi-hand-thumbs-down'}"></i>
                                        Không thích (<span class="dislike-count">${fb.dislikes}</span>)
                                    </button>

                                    <c:if test="${sessionScope.acc != null && sessionScope.acc.user_id == fb.user_id}">
                                        <button class="btn btn-sm btn-outline-warning py-1 px-2.5 ms-auto rounded"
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

            <div class="card border shadow-sm p-4 rounded-3 bg-white" id="form-feedback-container" style="display: none; border-color: #eaecf0 !important;">
                <h5 class="fw-bold text-dark mb-3" style="font-size: 16px;">Gửi đánh giá của bạn</h5>

                <c:choose>
                    <c:when test="${empty sessionScope.acc}">
                        <div class="alert alert-warning m-0 text-center py-4 text-content-custom">
                            <i class="bi bi-exclamation-triangle-fill fs-4 d-block mb-2"></i>
                            Vui lòng <a href="${pageContext.request.contextPath}/login?url=detail%3Fpid%3D${detail.product_id}" class="fw-bold text-decoration-underline text-primary">đăng nhập</a> tài khoản của bạn để có thể viết bình luận bình chọn cho sản phẩm này.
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
                                          placeholder="Nhập cảm nhận thực tế khi sử dụng sản phẩm (Tối thiểu 10 ký tự)..." required style="font-size: 13px;"></textarea>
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

                            <button type="submit" class="btn btn-primary w-100 rounded-3 py-2 fw-semibold shadow-sm" style="font-size: 14px;">Gửi nhận xét</button>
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
        <div class="modal-content border-0 shadow">
            <form action="edit-feedback" method="post">
                <input type="hidden" name="productId" value="${detail.product_id}">
                <input type="hidden" name="feedbackId" id="editFbId">

                <div class="modal-header border-bottom py-3">
                    <h5 class="modal-title small fw-semibold text-dark">Chỉnh sửa đánh giá</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body small text-content-custom">
                    <div class="mb-3">
                        <label class="form-label fw-bold">Thay đổi số sao bình chọn:</label>
                        <select class="form-select" name="rating" id="editFbRating" style="font-size: 13px;">
                            <option value="5">⭐⭐⭐⭐⭐ 5 Sao</option>
                            <option value="4">⭐⭐⭐⭐ 4 Sao</option>
                            <option value="3">⭐⭐⭐ 3 Sao</option>
                            <option value="2">⭐⭐ 2 Sao</option>
                            <option value="1">⭐ 1 Sao</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-bold">Chỉnh sửa chữ bình luận:</label>
                        <textarea class="form-control" name="comment" id="editFbComment" rows="4" required style="font-size: 13px;"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-top py-2.5">
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-2 px-3" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-sm btn-primary rounded-2 px-3 fw-medium">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- LIGHTBOX XEM ẢNH -->
<div id="productLightbox" onclick="closeLightbox()">
    <button class="btn btn-dark btn-sm position-absolute rounded-circle p-2" style="top:20px; right:20px; width:40px; height:40px;" onclick="closeLightbox()"><i class="bi bi-x-lg"></i></button>
    <button class="btn btn-dark btn-lg position-absolute rounded-circle p-2" style="left:20px; top:50%; transform:translateY(-50%); width:50px; height:50px;" onclick="event.stopPropagation(); changeLightboxImage(-1)"><i class="bi bi-chevron-left"></i></button>
    <img id="lightboxImg" src="" style="max-width: 85%; max-height: 85%; object-fit: contain; border-radius: 8px; box-shadow: 0 5px 25px rgba(0,0,0,0.5);" onclick="event.stopPropagation()">
    <button class="btn btn-dark btn-lg position-absolute rounded-circle p-2" style="right:20px; top:50%; transform:translateY(-50%); width:50px; height:50px;" onclick="event.stopPropagation(); changeLightboxImage(1)"><i class="bi bi-chevron-right"></i></button>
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
                    Swal.fire({ icon: 'warning', title: 'Quá số lượng ảnh', text: 'Bạn chỉ được chọn tối đa 3 hình ảnh. Vui lòng chọn lại!', confirmButtonColor: '#007bff' });
                    this.value = '';
                }
            });
        }

        if(vidInput) {
            vidInput.addEventListener('change', function() {
                if (this.files.length > 1) {
                    Swal.fire({ icon: 'warning', title: 'Quá số lượng video', text: 'Bạn chỉ được chọn tối đa 1 video clip!', confirmButtonColor: '#007bff' });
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
                        confirmButtonColor: '#007bff'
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

                likeBtn.className = "btn btn-sm py-1 px-2.5 reaction-btn like-btn btn-outline-secondary";
                likeBtn.querySelector('i').className = "bi bi-hand-thumbs-up";

                dislikeBtn.className = "btn btn-sm py-1 px-2.5 reaction-btn dislike-btn btn-outline-secondary";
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

    // BỔ SUNG HÀM THÊM VÀO GIỎ HÀNG KHÔNG RELOAD TRANG (AJAX)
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
                confirmButtonColor: '#007bff',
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