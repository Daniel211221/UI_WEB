<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Technomous - Thế giới đồ công nghệ</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.css" />

    <style>
        /* --- THIẾT LẬP NỀN TRẮNG CHUẨN NIKE --- */
        body { font-family: 'Inter', sans-serif; font-size: 14px; background-color: #ffffff; margin: 0; padding: 0; color: #111111; }
        h1, h2, h3, h4, h5, h6, .card-title, .fw-bold { color: #111111 !important; }
        @media (min-width: 1200px) { .container { max-width: 1200px !important; } }

        /* --- MÀU CHỦ ĐẠO: ĐEN & TRẮNG --- */
        .text-primary, .text-danger { color: #111111 !important; }
        .bg-primary, .bg-danger { background-color: #111111 !important; }
        .border-primary, .border-danger { border-color: #111111 !important; }

        /* Nút hình viên thuốc (Pill Button) */
        .btn-primary, .btn-danger {
            background-color: #111111 !important; border-color: #111111 !important; color: #ffffff !important; border-radius: 30px !important; padding: 8px 20px; font-weight: 500;
        }
        .btn-primary:hover, .btn-danger:hover { background-color: #333333 !important; border-color: #333333 !important; }

        .btn-outline-primary, .btn-outline-danger {
            color: #111111 !important; border-color: #d4d4d4 !important; border-radius: 30px !important; padding: 8px 20px; font-weight: 500;
        }
        .btn-outline-primary:hover, .btn-outline-danger:hover {
            border-color: #111111 !important; background-color: #ffffff !important; color: #111111 !important;
        }

        /* --- TIÊU ĐỀ MỤC TỐI GIẢN --- */
        .category-header, .section-title { border-left: none !important; padding-left: 0 !important; margin-top: 30px; margin-bottom: 20px; }
        .category-header h4, .section-title h4 { font-size: 1.4rem !important; font-weight: 600 !important; text-transform: none !important; letter-spacing: -0.5px; }

        /* --- THIẾT KẾ CARD SẢN PHẨM MỚI --- */
        .product-card-custom {
            cursor: pointer;
            background: #ffffff;
            border: 1px solid #f0f0f0 !important;
            border-radius: 16px !important;
            padding: 15px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        .product-card-custom:hover {
            box-shadow: 0 12px 24px rgba(0,0,0,0.06) !important;
            transform: translateY(-4px) !important;
            border-color: #111111 !important;
        }

        .product-img-wrapper {
            background-color: #f8f9fa;
            border-radius: 12px;
            padding: 15px;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .product-card-custom img {
            mix-blend-mode: multiply;
            transition: transform 0.4s ease;
        }
        .product-card-custom:hover img {
            transform: scale(1.08);
        }

        .product-price-custom { font-size: 16px !important; font-weight: 700; color: #111111 !important; }
        .product-out-of-stock { opacity: 0.6; filter: grayscale(100%); }

        .badge.bg-warning { background-color: #ffffff !important; color: #111111 !important; border: 1px solid #e5e5e5; font-weight: 600; padding: 6px 10px; }
        .badge.bg-dark { background-color: #111111 !important; padding: 6px 10px; }

        .line-clamp-2 {
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            height: 42px;
        }

        .all-products-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 20px 15px; padding: 10px 0; }
        @media (max-width: 1200px) { .all-products-grid { grid-template-columns: repeat(4, 1fr); } }
        @media (max-width: 768px) { .all-products-grid { grid-template-columns: repeat(2, 1fr); } }

        /* --- SLIDER CHÍNH & SWIPER CHUNG --- */
        .mainSwiper { width: 100%; max-width: 1200px; height: auto; margin: 15px auto 40px auto; border-radius: 0 !important; overflow: hidden !important; background: #f5f5f5; }
        .mainSwiper .swiper-slide img { width: 100%; height: auto; object-fit: cover; display: block; }
        .swiper-container-common { position: relative !important; overflow: hidden !important; padding: 15px 5px 30px 5px !important; }

        /* Mũi tên slider */
        .swiper-button-next, .swiper-button-prev {
            width: 40px !important; height: 40px !important; background: #ffffff !important; border-radius: 50% !important;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15) !important; color: #111111 !important;
        }
        .swiper-button-next::after, .swiper-button-prev::after { font-size: 14px !important; font-weight: bold; }
        .swiper-button-next:hover, .swiper-button-prev:hover { background: #111111 !important; color: #ffffff !important; }

        /* --- HỆ THỐNG PHÂN TRANG --- */
        .pagination { display: flex; justify-content: center; align-items: center; gap: 8px; margin-top: 40px; padding-bottom: 20px; }
        .pagination a {
            display: flex; align-items: center; justify-content: center; width: 36px; height: 36px; color: #111111; text-decoration: none;
            border: 1px solid #d4d4d4; border-radius: 50%; font-weight: 500; transition: all 0.2s ease;
        }
        .pagination a.active { background-color: #111111 !important; color: #ffffff !important; border-color: #111111 !important; }
        .pagination a:hover:not(.active) { border-color: #111111; color: #111111; }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<c:if test="${empty txtSearch && (not empty param.cateID || not empty param.brandId || not empty param.attributeId)}">
    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0 m-0" style="font-size: 0.85rem;">
                <li class="breadcrumb-item d-flex align-items-center"><a href="${pageContext.request.contextPath}/home" class="text-decoration-none" style="color: #707072;">Trang chủ</a></li>
                <c:if test="${not empty param.cateID}">
                    <c:set var="cateNameDisplay" value="" />
                    <c:forEach items="${listCC}" var="c"><c:if test="${c.category_id == param.cateID}"><c:set var="cateNameDisplay" value="${c.category_name}" /></c:if></c:forEach>
                    <c:choose>
                        <c:when test="${empty param.brandId && empty param.attributeId}"><li class="breadcrumb-item active fw-bold" style="color: #111;">${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}</li></c:when>
                        <c:otherwise><li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/home?cateID=${param.cateID}" class="text-decoration-none" style="color: #707072;">${not empty cateNameDisplay ? cateNameDisplay : 'Danh mục'}</a></li></c:otherwise>
                    </c:choose>
                </c:if>
                <c:if test="${not empty param.brandId}">
                    <li class="breadcrumb-item active fw-bold" style="color: #111;">
                        <c:set var="brandNameDisplay" value="" />
                        <c:forEach items="${listBB}" var="b"><c:if test="${b.brand_id == param.brandId}"><c:set var="brandNameDisplay" value="${b.brand_name}" /></c:if></c:forEach>
                        ${not empty brandNameDisplay ? brandNameDisplay : 'Thương hiệu'}
                    </li>
                </c:if>
                <c:if test="${not empty param.attributeId}">
                    <li class="breadcrumb-item active fw-bold" style="color: #111;">
                        <c:set var="attrValueDisplay" value="" />
                        <c:forEach items="${listAttribute}" var="a"><c:if test="${a.attribute_id == param.attributeId}"><c:set var="attrValueDisplay" value="${a.attribute_name}" /></c:if></c:forEach>
                        ${not empty attrValueDisplay ? attrValueDisplay : 'Thuộc tính'}
                    </li>
                </c:if>
            </ol>
        </nav>
    </div>
</c:if>

<div class="container mt-3 mb-5">
    <div class="row g-0 bg-white">
        <div class="col-md-12">
            <c:choose>
                <c:when test="${not empty param.cateID}">
                    <div class="bg-white" style="min-height: 500px;">
                        <div class="category-header"><h4 class="m-0">${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}</h4></div>
                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="all-products-grid">
                                    <c:forEach items="${data}" var="p">
                                        <c:if test="${not empty p && not empty p.product_id}">
                                            <div class="card h-100 product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}" onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">
                                                <c:if test="${p.discount_percent > 0}"><span class="badge bg-warning position-absolute" style="top:25px; left:25px; z-index:1; border-radius: 8px;">-${p.discount_percent}%</span></c:if>
                                                <c:if test="${p.quantity <= 0}"><span class="badge bg-dark position-absolute" style="top:25px; right:25px; z-index:1; border-radius: 8px;">Hết hàng</span></c:if>

                                                <div class="product-img-wrapper">
                                                    <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="w-100" style="height: 160px; object-fit: contain;" alt="${p.product_name}">
                                                </div>

                                                <div class="card-body p-0 mt-3 d-flex flex-column">
                                                    <h6 class="card-title line-clamp-2 mb-2" style="font-size: 14px; font-weight: 600; line-height: 1.5;">${p.product_name}</h6>

                                                    <div class="mb-2 d-flex align-items-center gap-1" style="font-size: 12px; color: #f5b301;">
                                                        <i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-half"></i>
                                                        <span class="text-muted ms-1">(12)</span>
                                                    </div>

                                                    <div class="mb-3 flex-grow-1">
                                                        <c:choose>
                                                            <c:when test="${p.discount_percent > 0}">
                                                                <div class="product-price-custom text-danger"><fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ</div>
                                                                <div class="text-muted text-decoration-line-through" style="font-size: 13px;"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div>
                                                            </c:when>
                                                            <c:otherwise><div class="product-price-custom"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div></c:otherwise>
                                                        </c:choose>
                                                    </div>

                                                    <div class="mt-auto pt-2" style="border-top: 1px solid #f0f0f0;">
                                                        <c:choose>
                                                            <c:when test="${p.quantity > 0}">
                                                                <button type="button" onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')" class="btn btn-outline-primary w-100 mt-2" style="border-radius: 12px !important; font-weight: 600;">
                                                                    <i class="bi bi-cart-plus me-1"></i> Thêm vào giỏ
                                                                </button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" disabled class="btn btn-light border w-100 mt-2" style="border-radius: 12px !important; cursor: not-allowed; color:#a0a0a0;">
                                                                    Hết hàng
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
                                <div class="text-center py-5 my-3 w-100">
                                    <i class="bi bi-box-seam" style="font-size: 3rem; color: #e5e5e5;"></i>
                                    <h5 class="mt-3 mb-1" style="font-weight: 500;">Không có sản phẩm nào</h5>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination">
                            <c:if test="${tag > 1}">
                                <c:url var="prevPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag - 1}" />
                                </c:url>
                                <a href="${prevPageUrl}">&lsaquo;</a>
                            </c:if>
                            <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}" end="${tag+2 < endP ? tag+2 : endP}" var="i">
                                <c:url var="pageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${i}" />
                                </c:url>
                                <a href="${pageUrl}" class="${tag == i ? 'active' : ''}">${i}</a>
                            </c:forEach>
                            <c:if test="${tag < endP}">
                                <c:url var="nextPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag + 1}" />
                                </c:url>
                                <a href="${nextPageUrl}">&rsaquo;</a>
                            </c:if>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <c:if test="${tag == 1 && empty txtSearch}">
                        <div class="swiper mainSwiper">
                            <div class="swiper-wrapper">
                                <c:forEach items="${listSlider}" var="s">
                                    <c:if test="${not empty s && s.status_slider == 1}"><div class="swiper-slide"><img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}"></div></c:if>
                                </c:forEach>
                            </div>
                            <div class="swiper-pagination"></div>
                            <div class="swiper-button-next"></div><div class="swiper-button-prev"></div>
                        </div>

                        <c:if test="${showFeatured && not empty listFeatured}">
                            <div class="bg-white">
                                <div class="category-header"><h4 class="m-0">Nổi bật</h4></div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listFeatured}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card h-100 product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}" onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">
                                                        <c:if test="${p.discount_percent > 0}"><span class="badge bg-warning position-absolute" style="top:25px; left:25px; z-index:1; border-radius: 8px;">-${p.discount_percent}%</span></c:if>
                                                        <c:if test="${p.quantity <= 0}"><span class="badge bg-dark position-absolute" style="top:25px; right:25px; z-index:1; border-radius: 8px;">Hết hàng</span></c:if>

                                                        <div class="product-img-wrapper">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="w-100" style="height: 160px; object-fit: contain;" alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 mt-3 d-flex flex-column">
                                                            <h6 class="card-title line-clamp-2 mb-2" style="font-size: 14px; font-weight: 600; line-height: 1.5;">${p.product_name}</h6>

                                                            <div class="mb-2 d-flex align-items-center gap-1" style="font-size: 12px; color: #f5b301;">
                                                                <i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-half"></i>
                                                                <span class="text-muted ms-1">(12)</span>
                                                            </div>

                                                            <div class="mb-3 flex-grow-1">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <div class="product-price-custom text-danger"><fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ</div>
                                                                        <div class="text-muted text-decoration-line-through" style="font-size: 13px;"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div>
                                                                    </c:when>
                                                                    <c:otherwise><div class="product-price-custom"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div></c:otherwise>
                                                                </c:choose>
                                                            </div>

                                                            <div class="mt-auto pt-2" style="border-top: 1px solid #f0f0f0;">
                                                                <c:choose>
                                                                    <c:when test="${p.quantity > 0}">
                                                                        <button type="button" onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')" class="btn btn-outline-primary w-100 mt-2" style="border-radius: 12px !important; font-weight: 600;">
                                                                            <i class="bi bi-cart-plus me-1"></i> Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled class="btn btn-light border w-100 mt-2" style="border-radius: 12px !important; cursor: not-allowed; color:#a0a0a0;">
                                                                            Hết hàng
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
                                    <div class="swiper-button-next"></div><div class="swiper-button-prev"></div>
                                </div>
                            </div>
                        </c:if>

                        <c:if test="${not empty listDiscounted}">
                            <div class="bg-white mt-4">
                                <div class="section-title"><h4 class="m-0">Khuyến mãi hot</h4></div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listDiscounted}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card h-100 product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}" onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">
                                                        <c:if test="${p.discount_percent > 0}"><span class="badge bg-warning position-absolute" style="top:25px; left:25px; z-index:1; border-radius: 8px;">-${p.discount_percent}%</span></c:if>
                                                        <c:if test="${p.quantity <= 0}"><span class="badge bg-dark position-absolute" style="top:25px; right:25px; z-index:1; border-radius: 8px;">Hết hàng</span></c:if>

                                                        <div class="product-img-wrapper">
                                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="w-100" style="height: 160px; object-fit: contain;" alt="${p.product_name}">
                                                        </div>

                                                        <div class="card-body p-0 mt-3 d-flex flex-column">
                                                            <h6 class="card-title line-clamp-2 mb-2" style="font-size: 14px; font-weight: 600; line-height: 1.5;">${p.product_name}</h6>

                                                            <div class="mb-2 d-flex align-items-center gap-1" style="font-size: 12px; color: #f5b301;">
                                                                <i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-half"></i>
                                                                <span class="text-muted ms-1">(12)</span>
                                                            </div>

                                                            <div class="mb-3 flex-grow-1">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <div class="product-price-custom text-danger"><fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ</div>
                                                                        <div class="text-muted text-decoration-line-through" style="font-size: 13px;"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div>
                                                                    </c:when>
                                                                    <c:otherwise><div class="product-price-custom"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div></c:otherwise>
                                                                </c:choose>
                                                            </div>

                                                            <div class="mt-auto pt-2" style="border-top: 1px solid #f0f0f0;">
                                                                <c:choose>
                                                                    <c:when test="${p.quantity > 0}">
                                                                        <button type="button" onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')" class="btn btn-outline-primary w-100 mt-2" style="border-radius: 12px !important; font-weight: 600;">
                                                                            <i class="bi bi-cart-plus me-1"></i> Thêm vào giỏ
                                                                        </button>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <button type="button" disabled class="btn btn-light border w-100 mt-2" style="border-radius: 12px !important; cursor: not-allowed; color:#a0a0a0;">
                                                                            Hết hàng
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
                                    <div class="swiper-button-next"></div><div class="swiper-button-prev"></div>
                                </div>
                            </div>
                        </c:if>
                    </c:if>

                    <div class="bg-white mt-5">
                        <div class="section-title">
                            <h4 class="m-0"><c:choose><c:when test="${not empty txtSearch}">Kết quả cho: "${txtSearch}"</c:when><c:otherwise>Tất cả sản phẩm</c:otherwise></c:choose></h4>
                        </div>
                        <c:choose>
                            <c:when test="${not empty data}">
                                <div class="all-products-grid">
                                    <c:forEach items="${data}" var="p">
                                        <c:if test="${not empty p && not empty p.product_id}">
                                            <div class="card h-100 product-card-custom ${p.quantity <= 0 ? 'product-out-of-stock' : ''}" onclick="window.location.href='${pageContext.request.contextPath}/detail?pid=${p.product_id}'">
                                                <c:if test="${p.discount_percent > 0}"><span class="badge bg-warning position-absolute" style="top:25px; left:25px; z-index:1; border-radius: 8px;">-${p.discount_percent}%</span></c:if>
                                                <c:if test="${p.quantity <= 0}"><span class="badge bg-dark position-absolute" style="top:25px; right:25px; z-index:1; border-radius: 8px;">Hết hàng</span></c:if>

                                                <div class="product-img-wrapper">
                                                    <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" class="w-100" style="height: 160px; object-fit: contain;" alt="${p.product_name}">
                                                </div>

                                                <div class="card-body p-0 mt-3 d-flex flex-column">
                                                    <h6 class="card-title line-clamp-2 mb-2" style="font-size: 14px; font-weight: 600; line-height: 1.5;">${p.product_name}</h6>

                                                    <div class="mb-2 d-flex align-items-center gap-1" style="font-size: 12px; color: #f5b301;">
                                                        <i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-fill"></i><i class="bi bi-star-half"></i>
                                                        <span class="text-muted ms-1">(12)</span>
                                                    </div>

                                                    <div class="mb-3 flex-grow-1">
                                                        <c:choose>
                                                            <c:when test="${p.discount_percent > 0}">
                                                                <div class="product-price-custom text-danger"><fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ</div>
                                                                <div class="text-muted text-decoration-line-through" style="font-size: 13px;"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div>
                                                            </c:when>
                                                            <c:otherwise><div class="product-price-custom"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</div></c:otherwise>
                                                        </c:choose>
                                                    </div>

                                                    <div class="mt-auto pt-2" style="border-top: 1px solid #f0f0f0;">
                                                        <c:choose>
                                                            <c:when test="${p.quantity > 0}">
                                                                <button type="button" onclick="event.stopPropagation(); handleAddToCart('${p.product_id}')" class="btn btn-outline-primary w-100 mt-2" style="border-radius: 12px !important; font-weight: 600;">
                                                                    <i class="bi bi-cart-plus me-1"></i> Thêm vào giỏ
                                                                </button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" disabled class="btn btn-light border w-100 mt-2" style="border-radius: 12px !important; cursor: not-allowed; color:#a0a0a0;">
                                                                    Hết hàng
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
                                <div class="text-center py-5 w-100">
                                    <i class="bi bi-search" style="font-size: 3rem; color: #e5e5e5;"></i>
                                    <h5 class="mt-3 mb-1" style="font-weight: 500;">Không tìm thấy sản phẩm</h5>
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div class="pagination">
                            <c:if test="${tag > 1}">
                                <c:url var="prevPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag - 1}" />
                                </c:url>
                                <a href="${prevPageUrl}">&lsaquo;</a>
                            </c:if>
                            <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}" end="${tag+2 < endP ? tag+2 : endP}" var="i">
                                <c:url var="pageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${i}" />
                                </c:url>
                                <a href="${pageUrl}" class="${tag == i ? 'active' : ''}">${i}</a>
                            </c:forEach>
                            <c:if test="${tag < endP}">
                                <c:url var="nextPageUrl" value="/home">
                                    <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                    <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                    <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                    <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                                    <c:param name="index" value="${tag + 1}" />
                                </c:url>
                                <a href="${nextPageUrl}">&rsaquo;</a>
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
                title: 'Thông báo', text: 'Bạn cần đăng nhập để thực hiện chức năng này.', icon: 'warning',
                showCancelButton: true, confirmButtonText: 'Đăng nhập', cancelButtonText: 'Hủy', buttonsStyling: false,
                customClass: { confirmButton: 'btn btn-primary me-2', cancelButton: 'btn btn-outline-primary border' }
            }).then((result) => { if (result.isConfirmed) { window.location.href = "${pageContext.request.contextPath}/login.jsp"; } });
        } else {
            if (typeof addToCartAsync === "function") { addToCartAsync(productId); }
            else { window.location.href = "${pageContext.request.contextPath}/addToCart?pid=" + productId; }
        }
    }

    document.addEventListener('DOMContentLoaded', function() {
        document.querySelectorAll('.swiper-container-common').forEach(el => {
            new Swiper(el, {
                slidesPerView: 5, spaceBetween: 15, loop: true, autoplay: { delay: 4000 },
                navigation: { nextEl: el.querySelector('.swiper-button-next'), prevEl: el.querySelector('.swiper-button-prev') },
                breakpoints: { 320: { slidesPerView: 2, spaceBetween: 10 }, 768: { slidesPerView: 3 }, 1024: { slidesPerView: 5 } }
            });
        });

        if (document.querySelector('.mainSwiper')) {
            new Swiper('.mainSwiper', {
                loop: true, speed: 800, autoplay: { delay: 4000 }, autoHeight: true,
                navigation: { nextEl: '.swiper-button-next', prevEl: '.swiper-button-prev' },
                pagination: { el: '.swiper-pagination', clickable: true }
            });
        }
    });
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>