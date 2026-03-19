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

        /* --- Tối ưu Swiper --- */
        .swiper { width: 100%; padding: 20px 5px 50px 5px !important; }
        .swiper-slide { height: auto !important; display: flex; justify-content: center; }

        /* Nút bấm trượt */
        .swiper-button-next, .swiper-button-prev {
            color: #d70018 !important;
            background: white;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
        }
        .swiper-button-next:after, .swiper-button-prev:after { font-size: 16px; font-weight: bold; }

        /* --- Card Sản phẩm --- */
        .product-card {
            border: none;
            border-radius: 12px;
            transition: all 0.3s ease;
            background: #fff;
            height: 100%;
            display: flex;
            flex-direction: column;
        }
        .product-card:hover { transform: translateY(-5px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .product-card img {
            width: 100%;
            height: 160px;
            object-fit: contain;
            padding: 15px;
        }
        .price { color: #d70018; font-weight: bold; font-size: 1.1rem; }

        /* --- Menu Đa Cấp --- */
        .sidebar-menu { border: 1px solid #e0e0e0; background: #fff; }
        .category-item { position: relative; border-bottom: 1px solid #f8f9fa; }
        .category-item:hover { background-color: #fff1f1; }
        .mega-menu {
            display: none;
            position: absolute;
            left: 100%;
            top: 0;
            width: 550px;
            background: white;
            z-index: 999;
            border: 1px solid #ddd;
            box-shadow: 10px 0 20px rgba(0,0,0,0.1);
            padding: 20px;
            min-height: 100%;
        }
        .category-item:hover .mega-menu { display: block; }
        .category-header { border-left: 5px solid #d70018; padding-left: 15px; }
    </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container mt-4">
    <div class="row g-0 shadow-sm rounded overflow-hidden bg-white">
        <div class="col-md-3">
            <div class="sidebar-menu h-100">
                <div class="p-3 bg-light border-bottom fw-bold text-danger">
                    <i class="bi bi-list"></i> DANH MỤC SẢN PHẨM
                </div>
                <c:forEach items="${listC}" var="c">
                    <div class="category-item">
                        <a href="home?cateID=${c.id}" class="d-flex justify-content-between p-3 text-dark text-decoration-none fw-medium">
                            <span>${c.name}</span><i class="bi bi-chevron-right text-muted small"></i>
                        </a>
                        <div class="mega-menu">
                            <h6 class="text-danger fw-bold border-bottom pb-2 mb-3">${c.name}</h6>
                            <div class="row">
                                <c:forEach items="${c.subCategories}" var="sub">
                                    <div class="col-md-4 mb-3">
                                        <span class="text-muted small fw-bold text-uppercase d-block border-bottom mb-2">${sub.groupName}</span>
                                        <a href="home?cateID=${sub.id}" class="text-decoration-none text-dark d-block py-1 small">${sub.name}</a>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
        <div class="col-md-9">
            <div class="p-5 h-100 d-flex align-items-center text-white" style="background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.5)), url('https://images.unsplash.com/photo-1593642632823-8f785ba67e45?auto=format&fit=crop&q=80&w=1000') center/cover;">
                <div>
                    <h1 class="display-5 fw-bold">Laptop Gaming & Văn Phòng</h1>
                    <p class="fs-4">Ưu đãi cực khủng mùa tựu trường. Trả góp 0%.</p>
                    <button class="btn btn-warning btn-lg fw-bold px-5">Xem ngay</button>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="container my-5">
    <div class="category-header mb-4">
        <h2 class="fw-bold m-0 text-uppercase">Sản phẩm nổi bật</h2>
        <p class="text-muted m-0 small">Những lựa chọn tốt nhất dành cho bạn</p>
    </div>
    <div class="row g-4 row-cols-1 row-cols-md-4">
        <c:forEach items="${data}" var="p" begin="0" end="3">
            <div class="col">
                <div class="card product-card shadow-sm p-3">
                    <img src="${p.image}" alt="${p.name}">
                    <div class="card-body px-0 pb-0">
                        <h6 class="fw-bold" style="height: 2.5rem; overflow: hidden;">${p.name}</h6>
                        <p class="price mb-2"><fmt:formatNumber value="${p.price}" pattern="#,###" /> VNĐ</p>
                        <a href="add-to-cart?id=${p.id}" class="btn btn-danger w-100 btn-sm fw-bold">Thêm vào giỏ</a>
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
                <h3 class="fw-bold m-0 text-dark">${c.name}</h3>
                <a href="home?cateID=${c.id}" class="text-danger text-decoration-none small fw-bold">Xem tất cả ></a>
            </div>

<div class="swiper mySwiper-${c.id} bg-white rounded shadow-sm px-2">
    <div class="swiper-wrapper">
        <c:forEach items="${c.topProducts}" var="p">
            <div class="swiper-slide">
                <div class="card product-card border-0 p-2">
                    <img src="${p.image}" alt="${p.name}">
                    <div class="card-body text-center px-1">
                        <h6 class="fw-bold small" style="height: 35px; overflow: hidden;">${p.name}</h6>
                        <p class="text-danger small fw-bold mb-2">
                            <fmt:formatNumber value="${p.price}" pattern="#,###" /> đ
                        </p>
                        <a href="add-to-cart?id=${p.id}" class="btn btn-outline-danger btn-sm w-100">Mua ngay</a>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
    <div class="swiper-button-next"></div>
    <div class="swiper-button-prev"></div>
</div>

            <script>
                new Swiper(".mySwiper-${c.id}", {
                    slidesPerView: 5,
                    spaceBetween: 10,
                    navigation: {
                        nextEl: ".swiper-button-next",
                        prevEl: ".swiper-button-prev",
                    },
                    breakpoints: {
                        320: { slidesPerView: 2 },
                        768: { slidesPerView: 3 },
                        1024: { slidesPerView: 5 }
                    }
                });
            </script>
        </c:if>
    </c:forEach>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.js"></script>

<c:if test="${not empty sessionScope.successMsg}">
    <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert" style="position: fixed; top: 20px; right: 20px; z-index: 9999; min-width: 300px;">
        <strong>🎉</strong> ${sessionScope.successMsg}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <c:remove var="successMsg" scope="session"/>
</c:if>

<script src="https://cdn.jsdelivr.net/npm/swiper@11/swiper-bundle.min.js"></script>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        // Tìm tất cả các thanh trượt có class chứa "mySwiper-"
        const swiperContainers = document.querySelectorAll('[class*="mySwiper-"]');

        swiperContainers.forEach(container => {
            // Lấy tên class định danh (ví dụ: mySwiper-1)
            const classes = Array.from(container.classList);
            const specificClass = classes.find(c => c.startsWith('mySwiper-'));

            // Khởi tạo Swiper cho class đó
            new Swiper("." + specificClass, {
                slidesPerView: 5,        /* HIỆN 5 CỘT */
                spaceBetween: 15,       /* Khoảng cách giữa các card */
                slidesPerGroup: 1,      /* Trượt mỗi lần 1 máy */
                loop: false,            /* Tắt xoay vòng nếu ít sản phẩm */
                navigation: {
                    nextEl: container.querySelector('.swiper-button-next'),
                    prevEl: container.querySelector('.swiper-button-prev'),
                },
                // Cấu hình hiển thị trên điện thoại (Mobile)
                breakpoints: {
                    320: { slidesPerView: 2, spaceBetween: 10 }, /* Điện thoại hiện 2 */
                    768: { slidesPerView: 3, spaceBetween: 15 }, /* Máy tính bảng hiện 3 */
                    1024: { slidesPerView: 5, spaceBetween: 15 } /* Máy tính hiện 5 */
                }
            });
        });
    });
</script>
</body>
</html>