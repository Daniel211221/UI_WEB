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
        .swiper-slide { height: auto !important; display: flex; justify-content: center; }
        .swiper-button-next, .swiper-button-prev {
            color: #ff0000 !important; background: white !important; width: 44px !important; height: 44px !important;
            border-radius: 50% !important; box-shadow: 0 4px 12px rgba(0,0,0,0.2) !important; z-index: 9999 !important;
            top: 50% !important; transform: translateY(-50%) !important; display: flex !important; cursor: pointer !important;
        }
        .swiper-button-next { right: 5px !important; }
        .swiper-button-prev { left: 5px !important; }
        .swiper-container-common { position: relative !important; overflow: hidden !important; padding: 20px 55px !important; }
        .product-card { border: none; border-radius: 12px; transition: all 0.3s ease; background: #fff; height: 100%; display: flex; flex-direction: column; }
        .product-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .product-card img { width: 100%; height: 160px; object-fit: contain; padding: 15px; }
        .price { color: #d70018; font-weight: bold; font-size: 1.1rem; }
        .sidebar-menu { position: relative; z-index: 1050; background: #fff; border: 1px solid #e0e0e0; }
        .mega-menu { display: none; position: absolute; left: 100%; top: 0; width: 550px; background: white; z-index: 10000; border: 1px solid #ddd; box-shadow: 5px 5px 15px rgba(0,0,0,0.1); padding: 5px; min-height: 100%; box-sizing: border-box; }
        .category-item:hover .mega-menu { display: block; }
        .category-item:hover { background-color: #fff1f1; }
        .category-item:hover > a { color: #d70018 !important; }
        .category-header { border-left: 5px solid #d70018; padding-left: 15px; }
    </style>
</head>
<body>

<jsp:include page="header.jsp" />
<div class="container mt-3">
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb bg-transparent p-0 m-0" style="font-size: 0.9rem;">
            <li class="breadcrumb-item">
                <a href="home" class="text-decoration-none text-primary">Trang chủ</a>
            </li>

            <c:if test="${not empty currCate}">
                <c:if test="${not empty currCate.parentCategory}">
                    <li class="breadcrumb-item">
                        <a href="home?cateID=${currCate.parentCategory.category_id}" class="text-decoration-none text-primary">
                            ${currCate.parentCategory.category_name}
                        </a>
                    </li>
                </c:if>

                <li class="breadcrumb-item active text-dark fw-bold">
                    ${currCate.category_name}
                </li>
            </c:if>

            <c:if test="${empty currCate && empty detail}">
                <li class="breadcrumb-item active text-muted">Tất cả sản phẩm</li>
            </c:if>
        </ol>
    </nav>
</div>
<div class="container mt-4">
    <div class="row g-0 shadow-sm rounded overflow-hidden bg-white border">
        <div class="col-md-3">
            <div class="sidebar-menu h-100">
                <div class="p-3 bg-light border-bottom fw-bold text-danger">
                    <i class="bi bi-list"></i> DANH MỤC SẢN PHẨM
                </div>
                <c:forEach items="${listC}" var="c">
                    <div class="category-item">
                        <a href="home?cateID=${c.category_id}" class="d-flex justify-content-between p-3 text-dark text-decoration-none fw-medium">
                            <span>${c.category_name}</span><i class="bi bi-chevron-right text-muted small"></i>
                        </a>
                        <div class="mega-menu">
                            <h6 class="text-danger fw-bold border-bottom pb-2 mb-3">${c.category_name}</h6>
                            <div class="row">
                                <c:forEach items="${c.subCategories}" var="sub">
                                    <div class="col-md-3 mb-3">
                                        <span class="text-muted small fw-bold text-uppercase d-block border-bottom mb-2">${sub.group_name}</span>
                                        <a href="home?cateID=${sub.category_id}" class="text-decoration-none text-dark d-block py-1 small">${sub.category_name}</a>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>

        <div class="col-md-9">
            <c:choose>
                <c:when test="${not empty param.cateID}">
                    <div class="p-4 bg-white h-100" style="min-height: 500px;">
                        <div class="category-header mb-4">
                            <h4 class="fw-bold text-uppercase m-0">Danh sách sản phẩm</h4>
                        </div>
                        <div class="row g-4">
                            <c:forEach items="${data}" var="p">
                                <div class="col-md-4">
                                    <div class="card product-card shadow-sm p-3 border">
                                        <img src="${p.image_url}" alt="${p.product_name}">
                                        <div class="card-body px-0">
                                            <h6 class="fw-bold small" style="height: 2.5rem; overflow: hidden;">${p.product_name}</h6>
                                            <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" /> đ</p>
                                            <div class="d-flex gap-1">
                                                <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1">Chi tiết</a>
                                                <a href="add-to-cart?id=${p.product_id}" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="p-5 h-100 d-flex align-items-center text-white" style="background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.5)), url('https://images.unsplash.com/photo-1593642632823-8f785ba67e45?auto=format&fit=crop&q=80&w=1000') center/cover;">
                        <div>
                            <h1 class="display-5 fw-bold">Laptop Gaming & Văn Phòng</h1>
                            <p class="fs-4">Ưu đãi cực khủng mùa tựu trường. Trả góp 0%.</p>
                            <button class="btn btn-warning btn-lg fw-bold px-5">Xem ngay</button>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<c:if test="${empty param.cateID}">
    <div class="container my-5">
        <div class="category-header mb-4">
            <h2 class="fw-bold m-0 text-uppercase">Sản phẩm nổi bật</h2>
        </div>
        <div class="row g-4 row-cols-1 row-cols-md-4">
            <c:forEach items="${data}" var="p" begin="0" end="3">
                <div class="col">
                    <div class="card product-card shadow-sm p-3">
                        <img src="${p.image_url}" alt="${p.product_name}">
                        <div class="card-body px-0">
                            <h6 class="fw-bold" style="height: 2.5rem; overflow: hidden;">${p.product_name}</h6>
                            <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" /> VNĐ</p>
                            <div class="d-flex gap-2">
                                <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1 fw-bold">Xem chi tiết</a>
                                <a href="add-to-cart?id=${p.product_id}" class="btn btn-danger btn-sm fw-bold"><i class="bi bi-cart-plus"></i></a>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <div class="container mb-5">
        <c:forEach items="${listC}" var="c">
            <c:if test="${not empty c.topProducts}">
                <div class="category-header d-flex justify-content-between align-items-center mb-3 mt-5">
                    <h3 class="fw-bold m-0 text-dark">${c.category_name}</h3>
                    <a href="home?cateID=${c.category_id}" class="text-danger text-decoration-none small fw-bold">Xem tất cả ></a>
                </div>
                <div class="swiper mySwiper-${c.category_id} swiper-container-common bg-white rounded shadow-sm border">
                    <div class="swiper-wrapper">
                        <c:forEach items="${c.topProducts}" var="p">
                            <div class="swiper-slide">
                                <div class="card product-card border-0 p-2">
                                    <img src="${p.image_url}" alt="${p.product_name}">
                                    <div class="card-body text-center px-1">
                                        <h6 class="fw-bold small" style="height: 35px; overflow: hidden;">${p.product_name}</h6>
                                        <p class="text-danger small fw-bold mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" /> đ</p>
                                        <a href="detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm w-100">Chi tiết</a>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                    <div class="swiper-button-next"></div>
                    <div class="swiper-button-prev"></div>
                </div>
            </c:if>
        </c:forEach>
    </div>
</c:if> <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function() {
        document.querySelectorAll('.swiper-container-common').forEach(el => {
            new Swiper(el, {
                slidesPerView: 5, spaceBetween: 15, loop: false,
                navigation: { nextEl: el.querySelector('.swiper-button-next'), prevEl: el.querySelector('.swiper-button-prev') }
            });
        });
    });
</script>
</body>
</html>