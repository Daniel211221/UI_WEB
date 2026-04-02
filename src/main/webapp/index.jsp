<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>


<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Technomous - Thế giới đồ công nghệ</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.css" />

    <style>
        body { font-family: 'Roboto', sans-serif; background-color: #f4f7f6; margin: 0; padding: 0; }

        .swiper-container-common {
            position: relative !important;
            overflow: hidden !important;
            padding: 20px 45px !important;
        }

        .swiper-button-next, .swiper-button-prev {
            width: 40px !important;
            height: 40px !important;
            background: white !important;
            border-radius: 50% !important;
            box-shadow: 0 4px 10px rgba(0,0,0,0.15) !important;
            color: #d70018 !important;
            top: 50% !important;
            transform: translateY(-50%) !important;
            transition: all 0.3s ease-in-out !important;
            z-index: 10 !important;
        }

        .swiper-button-prev { left: 5px !important; }
        .swiper-button-next { right: 5px !important; }

        .swiper-button-next:after, .swiper-button-prev:after { display: none !important; }

        .swiper-button-prev::before {
            font-family: 'bootstrap-icons';
            content: "\F284"; /* chevron-left */
            font-size: 18px;
            font-weight: bold;
        }
        .swiper-button-next::before {
            font-family: 'bootstrap-icons';
            content: "\F285"; /* chevron-right */
            font-size: 18px;
            font-weight: bold;
        }

        .swiper-button-next:hover, .swiper-button-prev:hover {
            background-color: #d70018 !important;
            color: white !important;
            transform: translateY(-50%) scale(1.1) !important;
        }
        .swiper-slide {
            height: auto !important;
            display: flex;
            justify-content: center;
            box-sizing: border-box;
        }

        /* --- PRODUCT CARD STYLES --- */
        .product-card { border-radius: 12px; transition: all 0.3s ease; background: #fff; height: 100%; border: 1px solid #eee; width: 100%; }
        .product-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .product-card img { width: 100%; height: 180px; object-fit: contain; padding: 15px; transition: 0.3s; }
        .product-card:hover img { transform: scale(1.05); }

        .price { color: #d70018; font-weight: bold; font-size: 1.1rem; }
        .category-header { border-left: 5px solid #d70018; padding-left: 15px; }

        /* --- CAROUSEL/SLIDER STYLES --- */
        .carousel-container { height: 450px !important; background-color: #fff; border-radius: 12px; overflow: hidden; }
        .carousel-item img { width: 100%; height: 450px !important; object-fit: cover; }

        .all-products-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 20px;
            padding: 20px 0;
        }

        @media (max-width: 1024px) {
            .all-products-grid { grid-template-columns: repeat(3, 1fr); }
        }

        @media (max-width: 768px) {
            .all-products-grid { grid-template-columns: repeat(2, 1fr); }
        }

        .section-title {
            border-left: 5px solid #d70018;
            padding-left: 15px;
            margin-top: 40px;
            margin-bottom: 20px;
        }

        .pagination {
            display: flex;
            justify-content: center;
            margin-top: 30px;
            padding-bottom: 20px;
        }
        .pagination a {
            color: #333;
            padding: 8px 16px;
            margin: 0 4px;
            border: 1px solid #ddd;
            text-decoration: none;
            border-radius: 4px;
        }
        .pagination a.active {
            background-color: #d70018;
            color: white;
            border: 1px solid #d70018;
        }
        .pagination a:hover:not(.active) {
            background-color: #f8f9fa;
        }

        .breadcrumb-item + .breadcrumb-item::before {
            content: ">" !important;
            color: #6c757d;
        }
    </style>
</head>
<body>

<jsp:include page="header.jsp" />

<%-- CHỈ HIỂN THỊ BREADCRUMB KHI CÓ THAM SỐ cateID (KHÔNG PHẢI TRANG CHỦ THUẦN TÚY) --%>
<c:if test="${not empty param.cateID}">
    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0" style="font-size: 0.9rem;">
                <li class="breadcrumb-item">
                    <a href="home" class="text-decoration-none text-primary">Trang chủ</a>
                </li>
                <c:if test="${not empty breadcrumbList}">
                    <c:forEach items="${breadcrumbList}" var="cat" varStatus="status">
                        <c:choose>
                            <c:when test="${status.last}">
                                <li class="breadcrumb-item active text-dark fw-bold" aria-current="page">
                                    ${cat.category_name}
                                </li>
                            </c:when>
                            <c:otherwise>
                                <li class="breadcrumb-item">
                                    <a href="home?cateID=${cat.category_id}" class="text-decoration-none text-primary">
                                        ${cat.category_name}
                                    </a>
                                </li>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                </c:if>
            </ol>
        </nav>
    </div>
</c:if>

<div class="container mt-4">
    <div class="row g-0 shadow-sm rounded bg-white border">
        <div class="col-md-12">
            <c:choose>
                <%-- TRƯỜNG HỢP: HIỂN THỊ THEO CATEGORY --%>
                <c:when test="${not empty param.cateID}">
                    <div class="p-4 bg-white" style="min-height: 600px;">
                        <div class="category-header mb-4">
                            <h4 class="fw-bold text-uppercase m-0">
                                ${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}
                            </h4>
                        </div>

                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="row g-4">
                                    <c:forEach items="${data}" var="p">
                                        <div class="col-lg-3 col-md-4 col-sm-6">
                                            <div class="card product-card p-2">
                                                <img src="${p.image_url}" alt="${p.product_name}">
                                                <div class="card-body px-1 py-2">
                                                    <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                    <p class="price mb-3"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                                    <div class="d-flex gap-1">
                                                        <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1">Chi tiết</a>
                                                        <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm">
                                                            <i class="bi bi-cart-plus"></i>
                                                        </a>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <%-- HIỂN THỊ KHI KHÔNG CÓ SẢN PHẨM --%>
                            <c:otherwise>
                                <div class="text-center py-5">
                                    <img src="https://cdn-icons-png.flaticon.com/512/7486/7486744.png" alt="Trống" style="width: 120px; opacity: 0.5;">
                                    <h5 class="text-muted mt-3">Hiện chưa có sản phẩm nào trong danh mục này.</h5>
                                    <a href="home" class="btn btn-danger mt-3">Tiếp tục mua sắm</a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:when>

                <%-- TRƯỜNG HỢP: TRANG CHỦ --%>
                <c:otherwise>
                    <div class="carousel-container mb-4">
                        <div id="mainSlider" class="carousel slide carousel-fade" data-bs-ride="carousel">
                            <div class="carousel-inner">
                                <c:forEach items="${listSlider}" var="s" varStatus="loop">
                                    <div class="carousel-item ${loop.index == 0 ? 'active' : ''}">
                                        <img src="${s.image_url}" alt="${s.title}">
                                    </div>
                                </c:forEach>
                            </div>
                            <button class="carousel-control-prev" type="button" data-bs-target="#mainSlider" data-bs-slide="prev">
                                <span class="carousel-control-prev-icon"></span>
                            </button>
                            <button class="carousel-control-next" type="button" data-bs-target="#mainSlider" data-bs-slide="next">
                                <span class="carousel-control-next-icon"></span>
                            </button>
                        </div>
                    </div>

                    <div class="p-4 bg-white shadow-sm rounded border mt-4">
                        <div class="category-header d-flex justify-content-between align-items-center mb-3">
                            <h4 class="fw-bold text-uppercase m-0">Sản phẩm nổi bật</h4>
                        </div>
                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${data}" var="p">
                                            <div class="swiper-slide">
                                                <div class="card product-card p-2">
                                                    <img src="${p.image_url}" alt="${p.product_name}">
                                                    <div class="card-body px-1 py-2">
                                                        <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                        <p class="price mb-3"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                                        <div class="d-flex gap-1">
                                                            <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1">Chi tiết</a>
                                                            <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm">
                                                                <i class="bi bi-cart-plus"></i>
                                                            </a>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                    <div class="swiper-button-next"></div>
                                    <div class="swiper-button-prev"></div>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <p class="text-center text-muted py-3">Đang cập nhật sản phẩm nổi bật...</p>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="p-4 bg-white shadow-sm rounded border mt-4 mb-5">
                        <div class="section-title">
                            <h4 class="fw-bold text-uppercase m-0">Tất cả sản phẩm</h4>
                        </div>
                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="all-products-grid">
                                    <c:forEach items="${data}" var="p">
                                        <div class="card product-card p-2">
                                            <img src="${p.image_url}" alt="${p.product_name}">
                                            <div class="card-body px-1 py-2">
                                                <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                <p class="price mb-3"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                                <div class="d-flex gap-1">
                                                    <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1">Chi tiết</a>
                                                    <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm">
                                                        <i class="bi bi-cart-plus"></i>
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                                <c:if test="${!isFiltering}">
                                    <div class="pagination">
                                        <c:forEach begin="1" end="${endP}" var="i">
                                            <a href="home?index=${i}" class="${tag == i ? 'active' : ''}">${i}</a>
                                        </c:forEach>
                                    </div>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <div class="text-center py-4">
                                    <p class="text-muted">Không tìm thấy sản phẩm nào phù hợp.</p>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.js"></script>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        document.querySelectorAll('.swiper-container-common').forEach(el => {
            new Swiper(el, {
                slidesPerView: 5,
                slidesPerGroup: 1,
                spaceBetween: 15,
                loop: true,
                autoplay: { delay: 4000, disableOnInteraction: false },
                navigation: {
                    nextEl: el.querySelector('.swiper-button-next'),
                    prevEl: el.querySelector('.swiper-button-prev')
                },
                breakpoints: {
                    320: { slidesPerView: 1, slidesPerGroup: 1 },
                    768: { slidesPerView: 3, slidesPerGroup: 1 },
                    1024: { slidesPerView: 5, slidesPerGroup: 1 }
                }
            });
        });

        var myCarouselElement = document.querySelector('#mainSlider');
        if (myCarouselElement) {
            new bootstrap.Carousel(myCarouselElement, { interval: 3000, ride: 'carousel', pause: 'hover' });
        }
    });
</script>
</body>
</html>