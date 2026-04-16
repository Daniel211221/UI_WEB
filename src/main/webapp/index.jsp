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

        /* --- CẤU HÌNH SLIDER CHÍNH (NHỎ GỌN HƠN) --- */
        .mainSwiper {
            width: 100%;
            max-width: 900px; /* Giảm từ 1200px xuống 900px */
            margin: 15px auto;
            aspect-ratio: 3.5 / 1; /* Tỉ lệ dẹt hơn giúp tiết kiệm diện tích */
            border-radius: 10px;
            overflow: hidden;
            background: #fff;
            position: relative;
        }

        .mainSwiper .swiper-slide img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        /* Nút mũi tên Slider chính */
        .mainSwiper .swiper-button-next,
        .mainSwiper .swiper-button-prev {
            background: rgba(255, 255, 255, 0.6) !important;
            width: 35px !important;
            height: 35px !important;
            border-radius: 50% !important;
            color: #d70018 !important;
            opacity: 1 !important;
            transition: background 0.3s ease, color 0.3s ease !important;
        }

        .mainSwiper .swiper-button-next:after,
        .mainSwiper .swiper-button-prev:after {
            font-size: 18px !important;
            font-weight: bold !important;
        }
        .mainSwiper .swiper-button-next:hover,
        .mainSwiper .swiper-button-prev:hover {
            background: #d70018 !important;
            color: #ffffff !important;
        }


        /* --- GIẢM SIZE CHỮ TIÊU ĐỀ MỤC --- */
        .category-header h4, .section-title h4 {
            font-size: 1.1rem !important; /* Giảm kích thước chữ tiêu đề */
            letter-spacing: 0.5px;
        }

        .category-header { border-left: 4px solid #d70018; padding-left: 12px; }
        .section-title { border-left: 4px solid #d70018; padding-left: 12px; margin-top: 30px; margin-bottom: 15px; }

        /* --- SẢN PHẨM NỔI BẬT & CHUNG --- */
        .swiper-container-common {
            position: relative !important;
            overflow: hidden !important;
            padding: 15px 40px !important; /* Giảm padding */
        }

        .swiper-container-common .swiper-button-next,
        .swiper-container-common .swiper-button-prev {
            width: 30px !important;
            height: 30px !important;
            background: white !important;
            border-radius: 50% !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1) !important;
            color: #d70018 !important;
            transition: all 0.3s ease !important; /* Thêm transition để đổi màu mượt */
        }

        .swiper-container-common .swiper-button-next:after,
        .swiper-container-common .swiper-button-prev:after {
            font-size: 12px !important;
            font-weight: bold;
        }

        .swiper-container-common .swiper-button-next:hover,
        .swiper-container-common .swiper-button-prev:hover {
            background: #d70018 !important;
            color: white !important;
        }

        /* --- PRODUCT CARD STYLES (NHỎ GỌN) --- */
        .product-card { border-radius: 8px; transition: all 0.3s ease; background: #fff; border: 1px solid #eee; }
        .product-card img { height: 160px; object-fit: contain; padding: 10px; }
        .price { color: #d70018; font-weight: bold; font-size: 1rem; }

        .all-products-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 15px;
            padding: 10px 0;
        }

        @media (max-width: 1024px) { .all-products-grid { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 768px) {
            .all-products-grid { grid-template-columns: repeat(2, 1fr); }
            .mainSwiper { aspect-ratio: 2.2 / 1; width: 95%; }
        }

        /* --- PHÂN TRANG (CĂN GIỮ & KHUNG VUÔNG) --- */
        .pagination {
            display: flex;
            justify-content: center; /* Đưa ra chính giữa */
            align-items: center;
            gap: 8px;                /* Khoảng cách giữa các ô số */
            margin-top: 30px;
            padding-bottom: 20px;
        }

        .pagination a {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 35px;             /* Chiều rộng cố định để tạo hình vuông */
            height: 35px;            /* Chiều cao cố định để tạo hình vuông */
            color: #333;
            text-decoration: none;
            border: 1px solid #ddd;  /* Viền mặc định */
            border-radius: 4px;      /* Bo góc nhẹ (nếu muốn vuông đét thì chỉnh về 0px) */
            font-weight: bold;
            font-size: 0.9rem;
            transition: all 0.2s ease;
        }

        /* Ô đang chọn (Active) */
        .pagination a.active {
            background-color: #d70018; /* Màu đỏ thương hiệu */
            color: white !important;
            border-color: #d70018;
        }

        /* Hiệu ứng khi di chuột qua các ô khác */
        .pagination a:hover:not(.active) {
            border-color: #d70018;
            color: #d70018;
            background-color: #fff1f2;
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />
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
<div class="container mt-3">
    <div class="row g-0 shadow-sm rounded bg-white border">
        <div class="col-md-12">
            <c:choose>
                <c:when test="${not empty param.cateID}">
                    <div class="p-3 bg-white" style="min-height: 500px;">
                        <div class="category-header mb-3">
                            <h4 class="fw-bold text-uppercase m-0">${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}</h4>
                        </div>
                        <div class="row g-3">
                            <c:forEach items="${data}" var="p">
                                <div class="col-lg-3 col-md-4 col-sm-6">
                                    <div class="card product-card p-2">
                                        <img src="${p.image_url}" alt="${p.product_name}">
                                        <div class="card-body px-1 py-2">
                                            <h6 class="fw-bold small mb-2" style="height: 2.4rem; font-size: 0.85rem; overflow: hidden;">${p.product_name}</h6>
                                            <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                            <div class="d-flex gap-1">
                                                <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="swiper mainSwiper shadow-sm">
                        <div class="swiper-wrapper">
                            <c:forEach items="${listSlider}" var="s">
                                <c:if test="${s.status_slider == 1}">
                                    <div class="swiper-slide"><img src="${s.image_url}" alt="${s.title}"></div>
                                </c:if>
                            </c:forEach>
                        </div>
                        <div class="swiper-pagination"></div>
                        <div class="swiper-button-next"></div>
                        <div class="swiper-button-prev"></div>
                    </div>

                    <c:if test="${showFeatured}">
                        <div class="p-3 bg-white mt-2">
                            <div class="category-header mb-2">
                                <h4 class="fw-bold text-uppercase m-0">Sản phẩm nổi bật</h4>
                            </div>
                            <div class="swiper swiper-container-common">
                                <div class="swiper-wrapper">
                                    <c:forEach items="${listFeatured}" var="p">
                                        <div class="swiper-slide">
                                            <div class="card product-card p-2">
                                                <img src="${p.image_url}" alt="${p.product_name}">
                                                <div class="card-body px-1 py-2">
                                                    <h6 class="fw-bold small mb-2" style="height: 2.4rem; font-size: 0.85rem; overflow: hidden;">${p.product_name}</h6>
                                                    <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                                    <div class="d-flex gap-1">
                                                        <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                        <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                                <div class="swiper-button-next"></div>
                                <div class="swiper-button-prev"></div>
                            </div>
                        </div>
                    </c:if>

                    <div class="p-3 bg-white mt-2 mb-4">
                        <div class="section-title">
                            <h4 class="fw-bold text-uppercase m-0">Tất cả sản phẩm</h4>
                        </div>
                        <div class="all-products-grid">
                            <c:forEach items="${data}" var="p">
                                <div class="card product-card p-2">
                                    <img src="${p.image_url}" alt="${p.product_name}">
                                    <div class="card-body px-1 py-2">
                                        <h6 class="fw-bold small mb-2" style="height: 2.4rem; font-size: 0.85rem; overflow: hidden;">${p.product_name}</h6>
                                        <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</p>
                                        <div class="d-flex gap-1">
                                            <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                            <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                        <div class="pagination">
                            <c:forEach begin="1" end="${endP}" var="i">
                                <a href="home?index=${i}" class="${tag == i ? 'active' : ''} text-decoration-none">${i}</a>
                            </c:forEach>
                        </div>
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
        // Slider chung
        document.querySelectorAll('.swiper-container-common').forEach(el => {
            new Swiper(el, {
                slidesPerView: 5, spaceBetween: 15, loop: true,
                autoplay: { delay: 4000 },
                navigation: { nextEl: el.querySelector('.swiper-button-next'), prevEl: el.querySelector('.swiper-button-prev') },
                breakpoints: { 320: { slidesPerView: 2, spaceBetween: 10 }, 768: { slidesPerView: 3 }, 1024: { slidesPerView: 5 } }
            });
        });

        // Main Slider
        if (document.querySelector('.mainSwiper')) {
            new Swiper('.mainSwiper', {
                loop: true, speed: 800,
                autoplay: { delay: 3000 },
                navigation: { nextEl: '.swiper-button-next', prevEl: '.swiper-button-prev' },
                pagination: { el: '.swiper-pagination', clickable: true, dynamicBullets: true }
            });
        }
    });
</script>
</body>
</html>