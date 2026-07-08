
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

        /* --- SLIDER CHÍNH --- */
        .mainSwiper {
            width: 100%;
            max-width: 900px;
            margin: 15px auto;
            aspect-ratio: 3.5 / 1;
            border-radius: 10px;
            overflow: hidden;
            background: #fff;
            position: relative;
        }
        .mainSwiper .swiper-slide img { width: 100%; height: 100%; object-fit: cover; }
        .mainSwiper .swiper-button-next, .mainSwiper .swiper-button-prev {
            background: rgba(255, 255, 255, 0.6) !important;
            width: 25px !important; height: 25px !important;
            border-radius: 50% !important; color: #d70018 !important;
        }
        .mainSwiper .swiper-button-next::after,
        .mainSwiper .swiper-button-prev::after {
            font-size: 12px !important;
        }
        /* Hover cho tất cả swiper */
        .swiper-button-next:hover,
        .swiper-button-prev:hover {
            background: #d70018 !important;
            color: #fff !important;
        }

        /* Đổi màu icon bên trong */
        .swiper-button-next:hover::after,
        .swiper-button-prev:hover::after {
            color: #fff !important;
        }
        .swiper-container-common .swiper-button-next:hover,
        .swiper-container-common .swiper-button-prev:hover {
            background: #d70018 !important;
            color: #fff !important;
        }

        /* --- TIÊU ĐỀ MỤC --- */
        .category-header h4, .section-title h4 { font-size: 1.1rem !important; letter-spacing: 0.5px; }
        .category-header { border-left: 4px solid #d70018; padding-left: 12px; }
        .section-title { border-left: 4px solid #d70018; padding-left: 12px; margin-top: 30px; margin-bottom: 15px; }

        /* --- SWIPER CHUNG --- */
        .swiper-button-next::after,
        .swiper-button-prev::after {
            font-size: 12px !important;
        }
        .swiper-container-common { position: relative !important; overflow: hidden !important; padding: 15px 40px !important; }
        .swiper-container-common .swiper-button-next, .swiper-container-common .swiper-button-prev {
            width: 30px !important; height: 30px !important;
            background: white !important; border-radius: 50% !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.1) !important; color: #d70018 !important;
        }

      /* --- PRODUCT CARD (BẢN TỐI ƯU KHÔNG GIAN) --- */
      .product-card {
          border-radius: 8px;
          transition: all 0.3s ease;
          background: #fff;
          border: 1px solid #eee;
          height: 100%;
          display: flex;
          flex-direction: column;
      }

      .product-card:hover {
                transform: translateY(-4px);
                box-shadow: 0 6px 15px rgba(0, 0, 0, 0.1);
                border-color: #ccc;
            }


      .product-card img {
          height: 140px; /* Giảm từ 160px xuống 140px */
          object-fit: contain;
          padding: 5px;
          width: 100%;
      }

      .product-card .card-body {
          display: flex;
          flex-direction: column;
          flex-grow: 1;
          padding: 6px 6px;
      }


      .product-card h6 {
          color: #4a4a4a;
          height: 2rem;
          font-size: 0.85rem;
          line-height: 1rem;
          overflow: hidden;
          margin-bottom: 2px;
      }

      .price {
          color: #d70018;
          font-weight: bold;
          font-size: 0.95rem;
          display: flex;
          align-items: center;
          flex-wrap: wrap;
          min-height: 1.5rem;
          line-height: 1;
          margin-bottom: 4px !important;
      }

      .old-price {
          text-decoration: line-through;
          color: #999;
          font-size: 0.75rem;
          font-weight: normal;
          margin-left: 8px;
          display: inline-block;
      }

      .sale-badge {
          position: absolute; top: 5px; left: 5px;
          background: #ffc107;
          color: #000; padding: 1px 6px;
          border-radius: 4px; font-size: 0.7rem; font-weight: bold; z-index: 5;
      }


      .product-card .d-flex.gap-1 {
          margin-top: 4px;
          padding-top: 2px;
      }


      .product-card .btn-sm {
          padding: 4px 8px;
          font-size: 0.75rem;
      }

      .all-products-grid {
          display: grid;
          grid-template-columns: repeat(5, 1fr);
          gap: 12px;
          padding: 10px 0;
      }
        @media (max-width: 1024px) { .all-products-grid { grid-template-columns: repeat(3, 1fr); } }
        @media (max-width: 768px) {
            .all-products-grid { grid-template-columns: repeat(2, 1fr); }
            .mainSwiper { aspect-ratio: 2.2 / 1; width: 95%; }
        }

        /* --- PHÂN TRANG --- */
        .pagination { display: flex; justify-content: center; align-items: center; gap: 8px; margin-top: 30px; padding-bottom: 20px; }
        .pagination a {
            display: flex; align-items: center; justify-content: center;
            width: 35px; height: 35px; color: #333; text-decoration: none;
            border: 1px solid #ddd; border-radius: 4px; font-weight: bold; transition: all 0.2s ease;
        }
        .pagination a.active { background-color: #d70018; color: white !important; border-color: #d70018; }
        .pagination a:hover:not(.active) { border-color: #d70018; color: #d70018; background-color: #fff1f2; }
    </style>
</head>
<body>


<jsp:include page="layout/header.jsp" />


<%-- BREADCRUMB --%>
<c:if test="${not empty param.cateID}">
    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0" style="font-size: 0.9rem;">
                <li class="breadcrumb-item"><a href="home" class="text-decoration-none text-primary">Trang chủ</a></li>
                <c:if test="${not empty breadcrumbList}">
                    <c:forEach items="${breadcrumbList}" var="cat" varStatus="status">
                        <c:choose>
                            <c:when test="${status.last}">
                                <li class="breadcrumb-item active text-dark fw-bold">${cat.category_name}</li>
                            </c:when>
                            <c:otherwise>
                                <li class="breadcrumb-item">
                                    <a href="home?cateID=${cat.category_id}" class="text-decoration-none text-primary">${cat.category_name}</a>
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
                <%-- TRƯỜNG HỢP 1: XEM THEO DANH MỤC --%>
                <c:when test="${not empty param.cateID}">
                    <div class="p-3 bg-white" style="min-height: 500px;">
                        <div class="category-header mb-3">
                            <h4 class="fw-bold text-uppercase m-0">${not empty currCate ? currCate.category_name : 'Danh sách sản phẩm'}</h4>
                        </div>
                        <div class="row g-3">
                            <c:forEach items="${data}" var="p">
                                <c:if test="${not empty p && not empty p.product_id}">
                                    <div class="col-lg-3 col-md-4 col-sm-6">
                                        <div class="card product-card p-2 position-relative">
                                            <c:if test="${p.discount_percent > 0}"><span class="sale-badge">-${p.discount_percent}%</span></c:if>
                                            <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" alt="${p.product_name}">
                                            <div class="card-body px-1 py-2">
                                                <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                <p class="price mb-2">
                                                    <c:choose>
                                                        <c:when test="${p.discount_percent > 0}">
                                                            <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                            <span class="old-price ml-1"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                        </c:otherwise>
                                                    </c:choose>
                                                </p>
                                                <div class="d-flex gap-1">
                                                    <a href="${pageContext.request.contextPath}/detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                    <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </c:if>
                            </c:forEach>
                        </div>

                        <div class="pagination">
                            <%-- Tạo sẵn 1 đường dẫn cơ sở bằng c:url để tự sinh /UIWeb --%>
                            <c:url var="basePagingUrl" value="/home">
                                <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                            </c:url>

                            <%-- Nút về trang đầu --%>
                            <c:if test="${tag > 1}">
                                <a href="${basePagingUrl}?index=1">&laquo;</a>
                            </c:if>

                            <%-- Nút lùi 1 trang --%>
                            <c:if test="${tag > 1}">
                                <a href="${basePagingUrl}?index=${tag-1}">&lsaquo;</a>
                            </c:if>

                            <%-- Các nút số trang cụ thể --%>
                            <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}"
                                       end="${tag+2 < endP ? tag+2 : endP}"
                                       var="i">
                                <a href="${basePagingUrl}?index=${i}" class="${tag == i ? 'active' : ''}">
                                    ${i}
                                </a>
                            </c:forEach>

                            <%-- Nút tiến 1 trang --%>
                            <c:if test="${tag < endP}">
                                <a href="${basePagingUrl}?index=${tag+1}">&rsaquo;</a>
                            </c:if>

                            <%-- Nút đến trang cuối --%>
                            <c:if test="${tag < endP}">
                                <a href="${basePagingUrl}?index=${endP}">&raquo;</a>
                            </c:if>
                        </div>
                    </div>
                </c:when>

                <%-- TRƯỜNG HỢP 2: TRANG CHỦ HOẶC TÌM KIẾM --%>
                <c:otherwise>
                    <c:if test="${tag == 1 && empty txtSearch}">
                        <%-- SLIDER --%>
                        <div class="swiper mainSwiper shadow-sm">
                            <div class="swiper-wrapper">
                                <c:forEach items="${listSlider}" var="s">
                                    <c:if test="${not empty s && s.status_slider == 1}">
                                        <div class="swiper-slide"><img src="${pageContext.request.contextPath}/${s.image_url}" alt="${s.title}"></div>
                                    </c:if>
                                </c:forEach>
                            </div>
                            <div class="swiper-pagination"></div>
                            <div class="swiper-button-next"></div>
                            <div class="swiper-button-prev"></div>
                        </div>

                        <%-- SẢN PHẨM NỔI BẬT --%>
                        <c:if test="${showFeatured && not empty listFeatured}">
                            <div class="p-3 bg-white mt-2">
                                <div class="category-header mb-2"><h4 class="fw-bold text-uppercase m-0">Sản phẩm nổi bật</h4></div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listFeatured}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card product-card p-2 position-relative">
                                                        <c:if test="${p.discount_percent > 0}"><span class="sale-badge">-${p.discount_percent}%</span></c:if>
                                                        <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" alt="${p.product_name}">
                                                        <div class="card-body px-1 py-2">
                                                            <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                            <p class="price mb-2">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        <span class="old-price ml-1"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </p>
                                                            <div class="d-flex gap-1">
                                                                <a href="${pageContext.request.contextPath}/detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                                <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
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

                        <%-- KHUYẾN MÃI HOT --%>
                        <c:if test="${not empty listDiscounted}">
                            <div class="p-3 bg-white mt-2">
                                <div class="category-header mb-2">
                                    <h4 class="fw-bold text-uppercase m-0 text-danger"><i class="bi bi-lightning-fill"></i> Khuyến mãi hot</h4>
                                </div>
                                <div class="swiper swiper-container-common">
                                    <div class="swiper-wrapper">
                                        <c:forEach items="${listDiscounted}" var="p">
                                            <c:if test="${not empty p && not empty p.product_id}">
                                                <div class="swiper-slide">
                                                    <div class="card product-card p-2 position-relative">
                                                        <span class="sale-badge">-${p.discount_percent}%</span>
                                                        <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" alt="${p.product_name}">
                                                        <div class="card-body px-1 py-2">
                                                            <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                                            <p class="price mb-2">
                                                                <c:choose>
                                                                    <c:when test="${p.discount_percent > 0}">
                                                                        <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                                        <span class="old-price ml-1"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</span>
                                                                    </c:when>
                                                                    <c:otherwise>
                                                                        <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                                    </c:otherwise>
                                                                </c:choose>
                                                            </p>
                                                            <div class="d-flex gap-1">
                                                                <a href="${pageContext.request.contextPath}/detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                                <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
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

                    <%-- TẤT CẢ SẢN PHẨM CHÍNH --%>
                    <div class="p-3 bg-white mt-2 mb-4">
                        <div class="section-title">
                            <h4 class="fw-bold text-uppercase m-0">
                                <c:choose>
                                    <c:when test="${not empty txtSearch}">Kết quả tìm kiếm cho: "${txtSearch}"</c:when>
                                    <c:otherwise>Tất cả sản phẩm</c:otherwise>
                                </c:choose>
                            </h4>
                        </div>
                        <div class="all-products-grid">
                            <c:forEach items="${data}" var="p">
                                <c:if test="${not empty p && not empty p.product_id}">
                                    <div class="card product-card p-2 position-relative">
                                        <c:if test="${p.discount_percent > 0}"><span class="sale-badge">-${p.discount_percent}%</span></c:if>
                                        <img src="${pageContext.request.contextPath}/${not empty p.image_url ? p.image_url : ''}" alt="${p.product_name}">
                                        <div class="card-body px-1 py-2">
                                            <h6 class="fw-bold small mb-2" style="height: 2.4rem; overflow: hidden;">${p.product_name}</h6>
                                            <p class="price mb-2">
                                                <c:choose>
                                                    <c:when test="${p.discount_percent > 0}">
                                                        <fmt:formatNumber value="${p.price * (1 - p.discount_percent/100)}" pattern="#,###" />đ
                                                        <span class="old-price ml-1"><fmt:formatNumber value="${p.price}" pattern="#,###" />đ</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <fmt:formatNumber value="${p.price}" pattern="#,###" />đ
                                                    </c:otherwise>
                                                </c:choose>
                                            </p>
                                            <div class="d-flex gap-1">
                                                <a href="${pageContext.request.contextPath}/detail?pid=${p.product_id}" class="btn btn-outline-danger btn-sm flex-grow-1" style="font-size: 0.75rem;">Chi tiết</a>
                                                <a href="javascript:void(0);" onclick="addToCartAsync('${p.product_id}')" class="btn btn-danger btn-sm"><i class="bi bi-cart-plus"></i></a>
                                            </div>
                                        </div>
                                    </div>
                                </c:if>
                            </c:forEach>
                        </div>

                        <div class="pagination">
                            <%-- Tạo sẵn 1 đường dẫn cơ sở bằng c:url để tự sinh /UIWeb --%>
                            <c:url var="basePagingUrl" value="/home">
                                <c:if test="${not empty param.cateID}"><c:param name="cateID" value="${param.cateID}" /></c:if>
                                <c:if test="${not empty param.brandId}"><c:param name="brandId" value="${param.brandId}" /></c:if>
                                <c:if test="${not empty param.attributeId}"><c:param name="attributeId" value="${param.attributeId}" /></c:if>
                                <c:if test="${not empty txtSearch}"><c:param name="txtSearch" value="${txtSearch}" /></c:if>
                            </c:url>

                            <%-- Nút về trang đầu --%>
                            <c:if test="${tag > 1}">
                                <a href="${basePagingUrl}?index=1">&laquo;</a>
                            </c:if>

                            <%-- Nút lùi 1 trang --%>
                            <c:if test="${tag > 1}">
                                <a href="${basePagingUrl}?index=${tag-1}">&lsaquo;</a>
                            </c:if>

                            <%-- Các nút số trang cụ thể --%>
                            <c:forEach begin="${tag-2 > 0 ? tag-2 : 1}"
                                       end="${tag+2 < endP ? tag+2 : endP}"
                                       var="i">
                                <a href="${basePagingUrl}?index=${i}" class="${tag == i ? 'active' : ''}">
                                    ${i}
                                </a>
                            </c:forEach>

                            <%-- Nút tiến 1 trang --%>
                            <c:if test="${tag < endP}">
                                <a href="${basePagingUrl}?index=${tag+1}">&rsaquo;</a>
                            </c:if>

                            <%-- Nút đến trang cuối --%>
                            <c:if test="${tag < endP}">
                                <a href="${basePagingUrl}?index=${endP}">&raquo;</a>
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

<script>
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
                loop: true, speed: 800, autoplay: { delay: 3000 },
                navigation: { nextEl: '.swiper-button-next', prevEl: '.swiper-button-prev' },
                pagination: { el: '.swiper-pagination', clickable: true, dynamicBullets: true }
            });
        }
    });

</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>