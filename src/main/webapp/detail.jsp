<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Chi tiết sản phẩm</title>

    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>

    <jsp:include page="header.jsp" />

    <div class="container mt-3">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb bg-transparent p-0" style="font-size: 0.9rem;">
                <li class="breadcrumb-item"><a href="home" class="text-decoration-none text-primary">Trang chủ</a></li>

                <c:if test="${not empty currCate.parentCategory}">
                    <li class="breadcrumb-item">
                        <a href="home?cateID=${currCate.parentCategory.id}" class="text-decoration-none text-primary">
                            ${currCate.parentCategory.name}
                        </a>
                    </li>
                </c:if>

                <c:if test="${not empty currCate}">
                    <li class="breadcrumb-item">
                        <a href="home?cateID=${currCate.id}" class="text-decoration-none text-primary">${currCate.name}</a>
                    </li>
                </c:if>

                <li class="breadcrumb-item active text-dark" aria-current="page">${detail.name}</li>
            </ol>
        </nav>
    </div>

    <div class="container my-5">
        <div class="row">
            <div class="col-md-5">
                <div class="card shadow-sm">
                    <img src="${detail.image}" class="img-fluid rounded" alt="${detail.name}">
                </div>
            </div>

            <div class="col-md-7">
                <h1 class="fw-bold">${detail.name}</h1>
                <hr>
                <h3 class="text-danger fw-bold">
                    <fmt:formatNumber value="${detail.price}" type="number"/> đ
                </h3>

                <div class="my-4 p-3 bg-light rounded">
                    <p class="text-muted mb-1">Mô tả ngắn:</p>
                    <p style="white-space: pre-line;">${detail.description}</p>
                </div>

                <div class="d-flex gap-3">
                    <input type="number" class="form-control" value="1" style="width: 80px" min="1">
                    <a href="add-to-cart?id=${detail.id}" class="btn btn-primary">Thêm vào giỏ hàng</a>

                    <a href="add-to-cart?id=${detail.id}&action=buynow" class="btn btn-outline-danger">Mua ngay</a>
                </div>
            </div>
        </div>

        <div class="mt-5">
            <h4 class="border-start border-danger border-4 ps-2 mb-4">SẢN PHẨM TƯƠNG TỰ</h4>
            <div class="row">
                <%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
                <c:forEach items="${listRelated}" var="r">
                    <div class="col-md-3">
                        <div class="card h-100 border-0 shadow-sm">
                            <img src="${r.image}" class="card-img-top p-3" alt="${r.name}">
                            <div class="card-body">
                                <h6 class="card-title text-truncate">${r.name}</h6>
                                <p class="text-danger fw-bold">
                                    <fmt:formatNumber value="${r.price}" type="number" maxFractionDigits="0" /> đ
                                </p>
                                <a href="detail?pid=${r.id}" class="btn btn-sm btn-outline-primary w-100">Chi tiết</a>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>


</body>
</html>