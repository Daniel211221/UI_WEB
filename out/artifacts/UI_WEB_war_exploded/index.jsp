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
    <link href="https://fonts.googleapis.com/css2?family=Roboto:wght@300;400;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Roboto', sans-serif; background-color: #f4f7f6; }
        .navbar { box-shadow: 0 2px 4px rgba(0,0,0,.1); }
        .product-card {
            border: none;
            border-radius: 12px;
            transition: all 0.3s ease;
            background: #fff;
        }
        .product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(0,0,0,.12);
        }
        .price { color: #d70018; font-weight: bold; font-size: 1.2rem; }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand fw-bold d-flex align-items-center" href="index.jsp">
            <img src="images/logo.png" alt="Technomous Logo" style="height: 70px; width: 130px; border-radius: 15px; " class="me-2">
        </a>
        <div class="ms-auto d-flex align-items-center">
            <a href="login.jsp" class="btn btn-outline-light me-2">Đăng nhập/Đăng ký</a>
            <a href="cart.jsp" class="btn btn-primary">Giỏ hàng (0)</a>
        </div>
    </div>
</nav>

<div class="container mt-4">
    <div class="p-5 mb-4 bg-light rounded-3 shadow-sm" style="background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.5)), url('https://images.unsplash.com/photo-1593642632823-8f785ba67e45?auto=format&fit=crop&q=80&w=1000') center/cover;">
        <div class="container-fluid py-5 text-white">
            <h1 class="display-5 fw-bold">Laptop Gaming & Văn Phòng</h1>
            <p class="col-md-8 fs-4">Ưu đãi cực khủng cho sinh viên mùa tựu trường. Trả góp 0%.</p>
            <button class="btn btn-warning btn-lg" type="button">Xem ngay</button>
        </div>
    </div>
</div>

<div class="container my-5">
    <h2 class="text-center mb-4">Sản phẩm nổi bật</h2>
    <div class="row g-4">
        <div class="row row-cols-1 row-cols-md-3 g-4">
            <c:forEach items="${data}" var="p">

                <div class="col">
                    <div class="card h-100 shadow-sm">
                        <img src="${p.image}" class="card-img-top" alt="${p.name}">

                        <div class="card-body">
                            <h5 class="card-title">${p.name}</h5>

                            <p class="text-danger fw-bold">
                                <fmt:formatNumber value="${p.price}" type="number" /> VNĐ
                            </p>

                            <p class="card-text small">${p.description}</p>

                            <button class="btn btn-primary">Thêm vào giỏ</button>
                        </div>
                    </div>
                </div>

            </c:forEach>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>