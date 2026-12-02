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
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --text-main: #111111;
            --text-muted: #707072;
            --bg-body: #ffffff;
            --border-color: #e5e5e5;
        }

        body {
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            background-color: var(--bg-body);
            color: var(--text-main);
            font-size: 16px;
        }

        .custom-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 40px 20px;
        }

        /* --- LAYOUT SẢN PHẨM --- */
        .product-layout {
            display: flex;
            flex-wrap: wrap;
            gap: 40px;
        }

        .product-media {
            flex: 1 1 65%;
            display: flex;
            gap: 20px;
        }

        .product-info-sidebar {
            flex: 1 1 30%;
            min-width: 300px;
        }

        /* --- THUMBNAILS (BÊN TRÁI) --- */
        .thumbnails-vertical {
            display: flex;
            flex-direction: column;
            gap: 10px;
            width: 70px;
            flex-shrink: 0;
            max-height: 600px;
            overflow-y: auto;
        }

        .thumbnails-vertical::-webkit-scrollbar { width: 0px; }

        .thumb-box {
            width: 100%;
            aspect-ratio: 1/1;
            background: #f6f6f6;
            border-radius: 8px;
            cursor: pointer;
            overflow: hidden;
            border: 1px solid transparent;
            transition: all 0.2s ease;
        }
        .thumb-box img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .thumb-box:hover, .thumb-box.active-thumb {
            border-color: #111;
            opacity: 0.7;
        }

        /* --- ẢNH CHÍNH & ZOOM --- */
        #zoomArea {
            flex-grow: 1;
            position: relative;
            background: #f6f6f6;
            border-radius: 12px;
            cursor: crosshair;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 500px;
        }
        #mainProductImg {
            width: 100%;
            max-height: 600px;
            object-fit: contain;
            display: block;
        }

        #lens {
            position: absolute;
            border: 1px solid rgba(0,0,0,0.1);
            background-color: rgba(255, 255, 255, 0.3);
            width: 250px;
            height: 250px;
            display: none;
            pointer-events: none;
            z-index: 10;
        }

        #myresult {
            position: absolute;
            top: 0;
            left: calc(100% + 40px);
            width: 100%;
            min-width: 400px;
            height: 600px;
            background-repeat: no-repeat;
            background-color: #fff;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            display: none;
            z-index: 9999;
            border-radius: 12px;
        }

        /* --- CHI TIẾT SẢN PHẨM (BÊN PHẢI) --- */
        .product-title {
            font-size: 28px;
            font-weight: 500;
            margin-bottom: 4px;
        }
        .product-subtitle {
            font-size: 16px;
            color: var(--text-main);
            margin-bottom: 16px;
        }
        .product-price {
            font-size: 20px;
            font-weight: 500;
            margin-bottom: 30px;
        }
        .product-description-box { margin-top: 30px; margin-bottom: 30px; }
        .desc-content { font-size: 15px; line-height: 1.6; color: var(--text-main); white-space: pre-line; }
        .desc-list { margin-top: 15px; padding-left: 20px; font-size: 15px; color: var(--text-main); }

        /* --- BUTTONS --- */
        .action-buttons {
            display: flex;
            flex-direction: column;
            gap: 12px;
            margin-bottom: 40px;
        }
        .btn-nike-dark {
            background-color: #111;
            color: #fff;
            border: 1px solid #111;
            border-radius: 30px;
            padding: 18px 24px;
            font-size: 16px;
            font-weight: 500;
            width: 100%;
            transition: background-color 0.2s;
        }
        .btn-nike-dark:hover { background-color: #333; border-color: #333; color: #fff; }
        .btn-nike-light {
            background-color: #fff;
            color: #111;
            border: 1px solid #e5e5e5;
            border-radius: 30px;
            padding: 18px 24px;
            font-size: 16px;
            font-weight: 500;
            width: 100%;
            transition: border-color 0.2s;
        }
        .btn-nike-light:hover { border-color: #111; }

        /* --- THÔNG TIN THÊM (ACCORDION) --- */
        .details-accordion { border-top: 1px solid var(--border-color); }
        .accordion-item { border: none; border-bottom: 1px solid var(--border-color); background: transparent; }
        .accordion-button { background: transparent !important; color: #111 !important; font-size: 18px; font-weight: 500; padding: 24px 0; box-shadow: none !important; }
        .accordion-button::after { background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16' fill='%23111'%3E%3Cpath fill-rule='evenodd' d='M1.646 4.646a.5.5 0 0 1 .708 0L8 10.293l5.646-5.647a.5.5 0 0 1 .708.708l-6 6a.5.5 0 0 1-.708 0l-6-6a.5.5 0 0 1 0-.708z'/%3E%3C/svg%3E"); }
        .accordion-body { padding: 0 0 24px 0; font-size: 15px; color: var(--text-muted); }

        /* --- CSS ĐÁNH GIÁ (REVIEWS) ĐÃ ĐƯỢC CHUẨN HÓA THEO NIKE STYLE --- */
        .rating-overview {
            background-color: #f6f6f6;
            border-radius: 12px;
            padding: 30px;
            display: flex;
            align-items: center;
            gap: 40px;
            margin-bottom: 30px;
        }
        .rating-score { text-align: center; color: var(--text-main); }
        .rating-score h2 { font-size: 36px; font-weight: 500; margin: 0; }
        .rating-filters { display: flex; gap: 10px; flex-wrap: wrap; }
        .filter-btn {
            background-color: #fff;
            border: 1px solid var(--border-color);
            padding: 8px 20px;
            border-radius: 30px;
            color: var(--text-main);
            cursor: pointer;
            transition: all 0.2s;
            font-size: 14px;
            font-weight: 500;
        }
        .filter-btn:hover { border-color: #111; }
        .filter-btn.active { background-color: #111; border-color: #111; color: #fff; }

        .review-item {
            border-bottom: 1px solid var(--border-color);
            padding: 24px 0;
            display: flex;
            gap: 16px;
        }
        .review-avatar {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: #e5e5e5;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 500;
            color: #111;
            flex-shrink: 0;
            font-size: 18px;
        }
        .review-content { flex-grow: 1; }
        .review-author { font-size: 15px; font-weight: 500; color: #111; margin-bottom: 4px; }
        .review-insights-card {
            background: #fafafa;
            border: 1px solid #e8e8e8;
            border-radius: 12px;
            padding: 18px 20px;
            margin: 18px 0 26px;
        }
        .review-insights-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 12px;
        }
        .review-insights-title { font-size: 15px; font-weight: 600; color: #111; margin: 0; }
        .review-insights-note { font-size: 12px; color: #707072; }
        .sentiment-distribution {
            display: flex;
            width: 100%;
            height: 9px;
            overflow: hidden;
            border-radius: 999px;
            background: #e9e9e9;
        }
        .sentiment-distribution-segment { height: 100%; min-width: 0; }
        .sentiment-distribution-positive { background: #198754; }
        .sentiment-distribution-neutral { background: #9aa0a6; }
        .sentiment-distribution-negative { background: #dc3545; }
        .sentiment-legend {
            display: flex;
            flex-wrap: wrap;
            gap: 8px 18px;
            margin-top: 10px;
            font-size: 12px;
            color: #555;
        }
        .sentiment-legend-item { display: inline-flex; align-items: center; gap: 6px; }
        .sentiment-legend-dot { width: 8px; height: 8px; border-radius: 50%; display: inline-block; }
        .aspect-summary-block { border-top: 1px solid #e5e5e5; margin-top: 15px; padding-top: 14px; }
        .aspect-highlight-pill {
            display: inline-flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 6px 10px;
            padding: 8px 12px;
            border: 1px solid #e5e5e5;
            border-radius: 999px;
            background: #fff;
            color: #111;
            font-size: 12px;
        }
        .review-author-row { display: flex; align-items: center; flex-wrap: wrap; gap: 6px 8px; margin-bottom: 4px; }
        .review-author-row .review-author { margin-bottom: 0; }
        .review-purchase-badge,
        .review-sentiment-badge {
            display: inline-flex;
            align-items: center;
            border-radius: 999px;
            padding: 3px 8px;
            font-size: 11px;
            line-height: 1.25;
            font-weight: 500;
            white-space: nowrap;
        }
        .review-purchase-badge { color: #176b45; background: #edf7f1; border: 1px solid #cfe8d8; }
        .review-sentiment-positive { color: #176b45; background: #edf7f1; border: 1px solid #cfe8d8; }
        .review-sentiment-neutral { color: #5d6268; background: #f2f3f4; border: 1px solid #dfe1e3; }
        .review-sentiment-negative { color: #a52834; background: #fff0f1; border: 1px solid #f4cbd0; }
        .review-stars { font-size: 13px; margin-bottom: 12px; }
        .review-text { font-size: 15px; color: #111; line-height: 1.6; white-space: pre-line; }
        .review-date { font-size: 13px; color: var(--text-muted); margin-top: 12px; }
        .review-media img, .review-media video {
            width: 80px; height: 80px;
            object-fit: cover;
            border-radius: 8px;
            cursor: pointer;
            border: 1px solid #e5e5e5;
            transition: opacity 0.2s;
        }
        .review-media img:hover, .review-media video:hover { opacity: 0.8; }
        .shop-reply {
            background-color: #f6f6f6;
            padding: 16px;
            margin-top: 16px;
            border-radius: 8px;
            font-size: 14px;
            color: #111;
            border-left: 3px solid #111;
        }

        /* --- RESPONSIVE --- */
        @media (max-width: 991px) {
            .product-layout { flex-direction: column; }
            .product-media { flex-direction: column-reverse; }
            .thumbnails-vertical { flex-direction: row; width: 100%; height: 70px; overflow-x: auto; }
            .thumb-box { width: 70px; }
            #myresult { display: none !important; }
            .rating-overview { flex-direction: column; align-items: flex-start; gap: 20px; }
            .ms-auto.text-end { width: 100%; text-align: left !important; }
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<div class="custom-container">
    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" style="margin-bottom: 20px;">
        <ol class="breadcrumb m-0" style="font-size: 15px;">
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/home" class="text-dark text-decoration-none">Trang chủ</a></li>
            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/home?cateID=${currCate.category_id}" class="text-dark text-decoration-none">${not empty currCate.category_name ? currCate.category_name : 'Danh mục'}</a></li>
            <li class="breadcrumb-item active text-muted" aria-current="page">${detail.product_name}</li>
        </ol>
    </nav>

    <!-- THÔNG TIN SẢN PHẨM CHÍNH -->
    <div class="product-layout">
        <!-- CỘT TRÁI: ẢNH VÀ THUMBNAILS -->
        <div class="product-media">
            <div class="thumbnails-vertical">
                <c:forEach items="${productImages}" var="img" varStatus="status">
                    <div class="thumb-box ${status.first ? 'active-thumb' : ''}" onmouseover="changeImage('${pageContext.request.contextPath}/${img}', this, ${status.index})">
                        <img src="${pageContext.request.contextPath}/${img}" alt="Thumbnail">
                    </div>
                </c:forEach>
            </div>
            <div id="zoomArea">
                <img id="mainProductImg" src="${pageContext.request.contextPath}/${detail.image_url}" alt="${detail.product_name}">
                <div id="lens"></div>
                <div id="myresult"></div>
            </div>
        </div>

        <!-- CỘT PHẢI: THÔNG TIN SẢN PHẨM -->
        <div class="product-info-sidebar">
            <h1 class="product-title">${detail.product_name}</h1>
            <div class="product-subtitle">${not empty detailBrandName ? detailBrandName : 'Thương hiệu'} - ${not empty currCate.category_name ? currCate.category_name : 'Sản phẩm'}</div>

            <div class="product-price">
                <c:choose>
                    <c:when test="${detail.discount_percent > 0}">
                        <span class="text-danger"><fmt:formatNumber value="${detail.price * (1 - detail.discount_percent/100)}" pattern="#,###"/>₫</span>
                        <span class="text-decoration-line-through text-muted ms-2 fs-6"><fmt:formatNumber value="${detail.price}" pattern="#,###"/>₫</span>
                    </c:when>
                    <c:otherwise>
                        <fmt:formatNumber value="${detail.price}" pattern="#,###"/>₫
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="product-description-box">
                <div class="desc-content">${detail.description}</div>
                <ul class="desc-list">
                    <li>Thương hiệu: ${not empty detailBrandName ? detailBrandName : 'Đang cập nhật'}</li>
                    <li>Danh mục: ${not empty currCate.category_name ? currCate.category_name : 'Đang cập nhật'}</li>
                    <li>Tình trạng: ${detail.quantity > 0 ? 'Còn hàng' : 'Hết hàng'}</li>
                </ul>
            </div>

            <c:set var="isLoggedIn" value="${not empty sessionScope.acc ? 'true' : 'false'}" />

            <div class="action-buttons">
                <c:choose>
                    <c:when test="${detail.quantity > 0}">
                        <button type="button" onclick="checkLoginBeforeAction('${isLoggedIn}', 'cart')" class="btn-nike-dark">Thêm vào giỏ hàng</button>
                        <button type="button" onclick="checkLoginBeforeAction('${isLoggedIn}', 'buy')" class="btn-nike-light">Mua ngay</button>
                    </c:when>
                    <c:otherwise>
                        <button type="button" class="btn-nike-dark" disabled style="opacity: 0.5; cursor: not-allowed;">Sản phẩm tạm hết hàng</button>
                    </c:otherwise>
                </c:choose>
            </div>

            <div class="details-accordion">
                <div class="accordion" id="productAccordion">
                    <div class="accordion-item">
                        <h2 class="accordion-header">
                            <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapseDelivery">Giao hàng & Hoàn trả miễn phí</button>
                        </h2>
                        <div id="collapseDelivery" class="accordion-collapse collapse" data-bs-parent="#productAccordion">
                            <div class="accordion-body">Giao hàng tiêu chuẩn miễn phí cho mọi đơn hàng. Hoàn trả miễn phí trong vòng 30 ngày.</div>
                        </div>
                    </div>
                </div>

                <!-- Tóm tắt Đánh giá ở Sidebar -->
                <div style="border-bottom: 1px solid var(--border-color); padding: 24px 0;">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <span style="font-size: 18px; font-weight: 500; color: #111;">Đánh giá (${totalFb})</span>
                        <span class="text-warning">
                            <c:forEach var="i" begin="1" end="5">
                                <i class="bi bi-star-fill ${i <= avgRating ? '' : 'text-muted opacity-25'}" style="font-size: 14px;"></i>
                            </c:forEach>
                        </span>
                    </div>
                    <a href="#feedback-section" class="text-dark text-decoration-underline" style="font-size: 15px;">Xem chi tiết đánh giá bên dưới</a>
                </div>
            </div>
        </div>
    </div>

    <!-- KHU VỰC HIỂN THỊ ĐÁNH GIÁ (FULL WIDTH BÊN DƯỚI) -->
    <div class="mt-5 pt-5 border-top" id="feedback-section">
        <h2 class="mb-4" style="font-size: 24px; font-weight: 500;">Đánh Giá Sản Phẩm</h2>

        <div class="rating-overview">
            <div class="rating-score">
                <h2>${totalFb > 0 ? String.format("%.1f", avgRating) : "5.0"}<span class="fs-5 text-muted">/5</span></h2>
                <div class="stars my-2 text-warning">
                    <c:forEach var="i" begin="1" end="5">
                        <i class="bi bi-star-fill ${i <= avgRating ? '' : 'text-muted opacity-25'}"></i>
                    </c:forEach>
                </div>
            </div>
            <div class="rating-filters">
                <a href="detail?pid=${detail.product_id}#feedback-section" class="filter-btn text-decoration-none ${empty param.star ? 'active' : ''}">Tất cả</a>
                <c:forEach var="s" begin="1" end="5">
                    <c:set var="sIdx" value="${6 - s}"/>
                    <c:set var="starCount" value="${sIdx == 5 ? star5 : (sIdx == 4 ? star4 : (sIdx == 3 ? star3 : (sIdx == 2 ? star2 : star1)))}"/>
                    <a href="detail?pid=${detail.product_id}&star=${sIdx}#feedback-section" class="filter-btn text-decoration-none ${param.star == sIdx ? 'active' : ''}">
                        ${sIdx} Sao (${starCount})
                    </a>
                </c:forEach>
            </div>
            <div class="ms-auto text-end">
                <button class="btn-nike-dark px-4 py-2" style="width: auto; font-size: 14px;" onclick="toggleFeedbackForm()">Viết đánh giá</button>
            </div>
        </div>

        <c:if test="${sentimentAnalyzedTotal > 0 or not empty aspectHighlights}">
            <section class="review-insights-card" aria-label="Tổng hợp đánh giá sản phẩm">
                <c:if test="${sentimentAnalyzedTotal > 0}">
                    <div class="sentiment-summary-block">
                        <div class="review-insights-heading">
                            <h3 class="review-insights-title"><i class="bi bi-chat-heart me-2"></i>Cảm nhận từ đánh giá</h3>
                            <span class="review-insights-note">
                                ${sentimentAnalyzedTotal}/${totalFb} đánh giá đã có kết quả
                                <c:if test="${sentimentUnanalyzedTotal > 0}">
                                    · ${sentimentUnanalyzedTotal} chưa phân tích
                                </c:if>
                            </span>
                        </div>
                        <div class="sentiment-distribution" role="img"
                             aria-label="Phân bố cảm xúc: ${sentimentStats['POSITIVE']} tích cực, ${sentimentStats['NEUTRAL']} trung tính, ${sentimentStats['NEGATIVE']} tiêu cực">
                            <span class="sentiment-distribution-segment sentiment-distribution-positive"
                                  style="width: ${(sentimentStats['POSITIVE'] * 100.0) / sentimentAnalyzedTotal}%"></span>
                            <span class="sentiment-distribution-segment sentiment-distribution-neutral"
                                  style="width: ${(sentimentStats['NEUTRAL'] * 100.0) / sentimentAnalyzedTotal}%"></span>
                            <span class="sentiment-distribution-segment sentiment-distribution-negative"
                                  style="width: ${(sentimentStats['NEGATIVE'] * 100.0) / sentimentAnalyzedTotal}%"></span>
                        </div>
                        <div class="sentiment-legend">
                            <span class="sentiment-legend-item"><i class="sentiment-legend-dot sentiment-distribution-positive"></i>Tích cực: <strong>${sentimentStats['POSITIVE']}</strong></span>
                            <span class="sentiment-legend-item"><i class="sentiment-legend-dot sentiment-distribution-neutral"></i>Trung tính: <strong>${sentimentStats['NEUTRAL']}</strong></span>
                            <span class="sentiment-legend-item"><i class="sentiment-legend-dot sentiment-distribution-negative"></i>Tiêu cực: <strong>${sentimentStats['NEGATIVE']}</strong></span>
                            <span class="sentiment-legend-item text-muted">${sentimentPositiveRate}% cảm xúc tích cực trong số đánh giá đã phân tích</span>
                        </div>
                    </div>
                </c:if>

                <c:if test="${not empty aspectHighlights}">
                    <div class="aspect-summary-block">
                        <div class="review-insights-heading">
                            <h3 class="review-insights-title"><i class="bi bi-tags me-2"></i>Khách hàng thường nhắc đến</h3>
                            <span class="review-insights-note">Tổng hợp từ nội dung các đánh giá đang hiển thị.</span>
                        </div>
                        <div class="d-flex flex-wrap gap-2">
                            <c:forEach var="ah" items="${aspectHighlights}">
                                <span class="aspect-highlight-pill">
                                    <span>${ah.aspectName}</span>
                                    <c:if test="${ah.positiveCount > 0}"><span class="text-success fw-semibold">${ah.positiveCount} tích cực</span></c:if>
                                    <c:if test="${ah.negativeCount > 0}"><span class="text-danger fw-semibold">${ah.negativeCount} tiêu cực</span></c:if>
                                </span>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>
            </section>
        </c:if>

        <!-- FORM VIẾT ĐÁNH GIÁ -->
        <div id="form-feedback-container" style="display: none; background: #f9f9f9; padding: 24px; border-radius: 12px; margin-bottom: 30px; border: 1px solid #e5e5e5;">
            <h6 class="fw-bold mb-3 fs-5">Gửi đánh giá của bạn</h6>
            <c:choose>
                <c:when test="${empty sessionScope.acc}">
                    <div class="alert alert-warning m-0 py-3">
                        Vui lòng <a href="${pageContext.request.contextPath}/login?url=detail%3Fpid%3D${detail.product_id}" class="fw-bold">đăng nhập</a> để gửi đánh giá.
                    </div>
                </c:when>
                <c:otherwise>
                    <form action="add-feedback" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="productId" value="${detail.product_id}">
                        <div class="mb-3">
                            <label class="form-label fw-medium">Chất lượng sản phẩm:</label>
                            <select class="form-select w-auto d-inline-block ms-2" name="rating" required>
                                <option value="5">⭐⭐⭐⭐⭐ Tuyệt vời</option>
                                <option value="4">⭐⭐⭐⭐ Rất tốt</option>
                                <option value="3">⭐⭐⭐ Bình thường</option>
                                <option value="2">⭐⭐ Kém</option>
                                <option value="1">⭐ Rất tệ</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <textarea class="form-control" name="comment" rows="4" placeholder="Hãy chia sẻ những điều bạn thích về sản phẩm này nhé..." required style="resize: none;"></textarea>
                        </div>
                        <div class="row g-3 mb-4">
                            <div class="col-md-6">
                                <label class="form-label small text-muted">Thêm hình ảnh (Tối đa 3):</label>
                                <input type="file" class="form-control form-control-sm" name="imageFiles" id="imageFilesInput" accept="image/*" multiple>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label small text-muted">Thêm video (Tối đa 1):</label>
                                <input type="file" class="form-control form-control-sm" name="videoFile" id="videoFileInput" accept="video/*">
                            </div>
                        </div>
                        <button type="submit" class="btn-nike-dark px-4 py-2" style="width: auto;">Gửi Đánh Giá</button>
                    </form>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- DANH SÁCH ĐÁNH GIÁ -->
        <div>
            <c:choose>
                <c:when test="${empty feedbackList}">
                    <div class="text-center py-5 text-muted">
                        <i class="bi bi-chat-square-text mb-3 d-block" style="font-size: 3rem;"></i>
                        Chưa có đánh giá nào cho sản phẩm này.
                    </div>
                </c:when>
                <c:otherwise>
                    <c:forEach var="fb" items="${feedbackList}">
                        <div class="review-item">
                            <div class="review-avatar">${fn:substring(fb.fullname, 0, 1)}</div>
                            <div class="review-content">
                                <div class="review-author-row">
                                    <span class="review-author">${fb.fullname}</span>
                                    <c:if test="${fb.purchased}">
                                        <span class="review-purchase-badge" title="Người đánh giá đã mua sản phẩm và đơn hàng đã được giao">
                                            <i class="bi bi-patch-check-fill me-1"></i>Đã mua hàng
                                        </span>
                                    </c:if>
                                    <c:if test="${fb.analysis != null}">
                                        <c:set var="reviewSentimentLabel" value="${fb.analysis.effectiveLabel}"/>
                                        <c:choose>
                                            <c:when test="${reviewSentimentLabel == 'POSITIVE'}">
                                                <c:choose>
                                                    <c:when test="${fb.analysis.overridden}">
                                                        <span class="review-sentiment-badge review-sentiment-positive" title="Nhãn cảm xúc đã được quản trị viên hiệu chỉnh">Tích cực</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="review-sentiment-badge review-sentiment-positive" title="Nhãn cảm xúc được phân tích tự động">Tích cực</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:when>
                                            <c:when test="${reviewSentimentLabel == 'NEUTRAL'}">
                                                <c:choose>
                                                    <c:when test="${fb.analysis.overridden}">
                                                        <span class="review-sentiment-badge review-sentiment-neutral" title="Nhãn cảm xúc đã được quản trị viên hiệu chỉnh">Trung tính</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="review-sentiment-badge review-sentiment-neutral" title="Nhãn cảm xúc được phân tích tự động">Trung tính</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:when>
                                            <c:when test="${reviewSentimentLabel == 'NEGATIVE'}">
                                                <c:choose>
                                                    <c:when test="${fb.analysis.overridden}">
                                                        <span class="review-sentiment-badge review-sentiment-negative" title="Nhãn cảm xúc đã được quản trị viên hiệu chỉnh">Tiêu cực</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="review-sentiment-badge review-sentiment-negative" title="Nhãn cảm xúc được phân tích tự động">Tiêu cực</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:when>
                                        </c:choose>
                                    </c:if>
                                </div>
                                <div class="review-stars text-warning">
                                    <c:forEach var="i" begin="1" end="5">
                                        <i class="bi bi-star-fill ${i <= fb.rating ? '' : 'text-muted opacity-25'}"></i>
                                    </c:forEach>
                                </div>
                                <div class="review-text">${fb.comment}</div>

                                <c:set var="mediaList" value="${mediaMap[fb.feedback_id]}"/>
                                <c:if test="${not empty mediaList}">
                                    <div class="review-media d-flex gap-2 mt-3 flex-wrap">
                                        <c:forEach var="media" items="${mediaList}">
                                            <div class="position-relative" onclick="viewMediaFull('${pageContext.request.contextPath}/${media.media_url}', '${media.media_type}')">
                                                <c:choose>
                                                    <c:when test="${media.media_type == 'image'}">
                                                        <img src="${pageContext.request.contextPath}/${media.media_url}">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <video src="${pageContext.request.contextPath}/${media.media_url}"></video>
                                                        <i class="bi bi-play-circle-fill position-absolute text-white fs-4" style="top:50%; left:50%; transform:translate(-50%,-50%); pointer-events:none;"></i>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>

                                <div class="review-date">
                                    <fmt:formatDate value="${fb.created_at}" pattern="dd-MM-yyyy HH:mm"/>
                                </div>

                                <c:set var="reply" value="${replyMap[fb.feedback_id]}"/>
                                <c:if test="${not empty reply}">
                                    <div class="shop-reply">
                                        <div class="fw-bold mb-1">Phản hồi từ Technomous</div>
                                        <div style="white-space: pre-line;">${reply.reply_text}</div>
                                    </div>
                                </c:if>

                                <div class="d-flex align-items-center gap-3 mt-3">
                                    <button class="btn btn-sm reaction-btn like-btn ${fb.userReaction == 1 ? 'text-primary' : 'text-muted'} bg-transparent border-0 p-0" data-id="${fb.feedback_id}" onclick="handleReaction(this, 1)">
                                        <i class="bi ${fb.userReaction == 1 ? 'bi-hand-thumbs-up-fill' : 'bi-hand-thumbs-up'} fs-6"></i> Hữu ích (<span class="like-count">${fb.likes}</span>)
                                    </button>
                                    <button class="btn btn-sm reaction-btn dislike-btn ${fb.userReaction == -1 ? 'text-danger' : 'text-muted'} bg-transparent border-0 p-0" data-id="${fb.feedback_id}" onclick="handleReaction(this, -1)">
                                        <i class="bi ${fb.userReaction == -1 ? 'bi-hand-thumbs-down-fill' : 'bi-hand-thumbs-down'} fs-6"></i> (<span class="dislike-count">${fb.dislikes}</span>)
                                    </button>

                                    <c:if test="${sessionScope.acc != null && sessionScope.acc.user_id == fb.user_id}">
                                        <button class="btn btn-sm text-dark fw-medium bg-transparent border-0 p-0 ms-auto" data-id="${fb.feedback_id}" data-rating="${fb.rating}" data-comment="${fb.comment}" onclick="openEditModalWithData(this)">
                                            <i class="bi bi-pencil-square"></i> Sửa đánh giá
                                        </button>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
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
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Sửa Đánh Giá</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <select class="form-select" name="rating" id="editFbRating">
                            <option value="5">5 Sao</option>
                            <option value="4">4 Sao</option>
                            <option value="3">3 Sao</option>
                            <option value="2">2 Sao</option>
                            <option value="1">1 Sao</option>
                        </select>
                    </div>
                    <div class="mb-2">
                        <textarea class="form-control" name="comment" id="editFbComment" rows="4" required style="resize:none;"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn-nike-light py-2" style="width: auto;" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-nike-dark py-2" style="width: auto;">Lưu Thay Đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- SCRIPTS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<script>
    document.addEventListener("DOMContentLoaded", function() {
        setTimeout(initZoom, 500);

        const imgInput = document.getElementById('imageFilesInput');
        const vidInput = document.getElementById('videoFileInput');

        if(imgInput) {
            imgInput.addEventListener('change', function() {
                if (this.files.length > 3) {
                    Swal.fire({ icon: 'warning', text: 'Chỉ được chọn tối đa 3 hình ảnh!', confirmButtonColor: '#111' });
                    this.value = '';
                }
            });
        }
        if(vidInput) {
            vidInput.addEventListener('change', function() {
                if (this.files.length > 1) {
                    Swal.fire({ icon: 'warning', text: 'Chỉ được chọn tối đa 1 video!', confirmButtonColor: '#111' });
                    this.value = '';
                }
            });
        }
    });

    // --- LOGIC ZOOM ẢNH ---
    function initZoom() {
        if(window.innerWidth < 992) return;
        const img = document.getElementById("mainProductImg");
        const lens = document.getElementById("lens");
        const result = document.getElementById("myresult");
        const zoomArea = document.getElementById("zoomArea");

        if(!img || !lens || !result || !zoomArea) return;

        zoomArea.onmousemove = null;
        zoomArea.onmouseleave = null;

        zoomArea.onmousemove = function(e) {
            lens.style.display = "block";
            result.style.display = "block";

            const rect = img.getBoundingClientRect();
            if(rect.width === 0 || rect.height === 0) return;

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

        zoomArea.onmouseleave = function() {
            lens.style.display = "none";
            result.style.display = "none";
        };
    }

    function changeImage(newSrc, element, index) {
        const mainImg = document.getElementById('mainProductImg');
        mainImg.src = newSrc;
        document.querySelectorAll('.thumb-box').forEach(box => box.classList.remove('active-thumb'));
        element.classList.add('active-thumb');
        setTimeout(initZoom, 50);
    }
    window.addEventListener("resize", initZoom);

    // --- LOGIC MUA HÀNG ---
    function newBehaviorEventId() {
        if (window.crypto && typeof window.crypto.randomUUID === 'function') return window.crypto.randomUUID();
        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
            const r = Math.random() * 16 | 0;
            return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
        });
    }

    function addToCartAsync(productId) {
        const eventId = newBehaviorEventId();
        $.ajax({
            url: '${pageContext.request.contextPath}/add-to-cart',
            type: 'GET',
            data: { id: productId, action: 'ajax', behavior_event_id: eventId },
            success: function(response) {
                Swal.fire({ icon: 'success', title: 'Đã thêm vào giỏ', showConfirmButton: false, timer: 1500, toast: true, position: 'top-end' });
            },
            error: function() {
                window.location.href = '${pageContext.request.contextPath}/add-to-cart?id=' + encodeURIComponent(productId) + '&behavior_event_id=' + encodeURIComponent(eventId);
            }
        });
    }

    function buyNowWithRetry(productId) {
        const eventId = newBehaviorEventId();
        const ajaxUrl = '${pageContext.request.contextPath}/add-to-cart?id=' + encodeURIComponent(productId)
            + '&action=ajax&behavior_event_id=' + encodeURIComponent(eventId);
        const fallbackUrl = '${pageContext.request.contextPath}/add-to-cart?id=' + encodeURIComponent(productId)
            + '&action=buynow&behavior_event_id=' + encodeURIComponent(eventId);
        fetch(ajaxUrl, { credentials: 'same-origin' })
            .then(function (response) {
                if (!response.ok) throw new Error('add-to-cart retry required: ' + response.status);
                window.location.href = '${pageContext.request.contextPath}/cart';
            })
            .catch(function () {
                // The fallback reuses the same UUID; server-side session registry
                // prevents the cart quantity from being incremented twice.
                window.location.href = fallbackUrl;
            });
    }

    function checkLoginBeforeAction(isLoggedIn, actionType) {
        if (isLoggedIn === 'true') {
            if (actionType === 'cart') addToCartAsync('${detail.product_id}');
            else if (actionType === 'buy') buyNowWithRetry('${detail.product_id}');
        } else {
            window.location.href = "${pageContext.request.contextPath}/login?url=" + encodeURIComponent("detail?pid=${detail.product_id}");
        }
    }

    // --- LOGIC REVIEW ĐÁNH GIÁ ---
    function toggleFeedbackForm() {
        $('#form-feedback-container').slideToggle();
    }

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
            data: { feedbackId: feedbackId, type: type },
            success: function(response) {
                if (response === 'login_required') {
                    Swal.fire({ icon: 'info', text: 'Vui lòng đăng nhập để thao tác!', confirmButtonColor: '#111' });
                    return;
                }
                if (response === 'error') return;

                let likes = parseInt(likeCountSpan.innerText);
                let dislikes = parseInt(dislikeCountSpan.innerText);
                const wasLikeActive = likeBtn.classList.contains('text-primary');
                const wasDislikeActive = dislikeBtn.classList.contains('text-danger');

                likeBtn.className = "btn btn-sm reaction-btn like-btn text-muted bg-transparent border-0 p-0";
                likeBtn.querySelector('i').className = "bi bi-hand-thumbs-up fs-6";
                dislikeBtn.className = "btn btn-sm reaction-btn dislike-btn text-muted bg-transparent border-0 p-0";
                dislikeBtn.querySelector('i').className = "bi bi-hand-thumbs-down fs-6";

                if (response === 'liked') {
                    likeBtn.classList.remove('text-muted'); likeBtn.classList.add('text-primary');
                    likeBtn.querySelector('i').className = "bi bi-hand-thumbs-up-fill fs-6";
                    likeCountSpan.innerText = likes + 1;
                    if (wasDislikeActive && dislikes > 0) dislikeCountSpan.innerText = dislikes - 1;
                } else if (response === 'disliked') {
                    dislikeBtn.classList.remove('text-muted'); dislikeBtn.classList.add('text-danger');
                    dislikeBtn.querySelector('i').className = "bi bi-hand-thumbs-down-fill fs-6";
                    dislikeCountSpan.innerText = dislikes + 1;
                    if (wasLikeActive && likes > 0) likeCountSpan.innerText = likes - 1;
                } else if (response === 'cleared') {
                    if (type === 1) likeCountSpan.innerText = Math.max(0, likes - 1);
                    else dislikeCountSpan.innerText = Math.max(0, dislikes - 1);
                }
            }
        });
    }

    function openEditModalWithData(element) {
        document.getElementById('editFbId').value = element.getAttribute('data-id');
        document.getElementById('editFbRating').value = element.getAttribute('data-rating');
        document.getElementById('editFbComment').value = element.getAttribute('data-comment');
        new bootstrap.Modal(document.getElementById('editFeedbackModal')).show();
    }

    function viewMediaFull(url, type) {
        if (type === 'image') {
            Swal.fire({ imageUrl: url, showConfirmButton: false, customClass: { popup: 'bg-transparent border-0' } });
        } else if (type === 'video') {
            Swal.fire({ html: `<video controls autoplay class="w-100"><source src="${url}"></video>`, showConfirmButton: false, customClass: { popup: 'bg-transparent border-0' }, width: 600 });
        }
    }

    // --- NOTIFICATIONS TỪ SERVER ---
    <c:if test="${not empty sessionScope.errorFb}">
        Swal.fire({ icon: 'error', text: '${sessionScope.errorFb}', confirmButtonColor: '#111' });
        <c:remove var="errorFb" scope="session" />
    </c:if>
    <c:if test="${not empty sessionScope.successFb}">
        Swal.fire({ icon: 'success', text: '${sessionScope.successFb}', confirmButtonColor: '#111' });
        <c:remove var="successFb" scope="session" />
    </c:if>
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>