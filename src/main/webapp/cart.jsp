<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        .item-checkbox { width: 18px; height: 18px; cursor: pointer; }
        .sticky-top { z-index: 10; }
        .btn-link:hover { color: #0d6efd !important; }
        .out-of-stock-row {
            background-color: #f8f9fa !important;
            opacity: 0.65;
        }
        .out-of-stock-img {
            filter: grayscale(100%);
        }
    </style>
</head>
<body class="bg-light">

<jsp:include page="layout/header.jsp" />

<div class="container mt-5 mb-5">
    <h2 class="mb-4"><i class="bi bi-cart3"></i> Giỏ hàng của bạn</h2>

    <c:set var="cart" value="${sessionScope.cart}" />

    <c:choose>
        <c:when test="${empty cart or empty cart.items}">
            <div class="text-center bg-white p-5 rounded shadow-sm">
                <i class="bi bi-cart-x text-muted" style="font-size: 5rem;"></i>
                <h4 class="mt-3 text-muted">Giỏ hàng của bạn đang trống</h4>
                <p>Hãy tìm kiếm thêm các sản phẩm công nghệ tuyệt vời nhé!</p>
                <a href="home" class="btn btn-primary mt-3 px-4 py-2">Tiếp tục mua sắm</a>
            </div>
        </c:when>

        <c:otherwise>
            <form action="checkout" method="post" id="cartForm">
                <div class="row">
                    <div class="col-md-8">
                        <div class="card shadow-sm p-3 mb-4 border-0">
                            <table class="table align-middle">
                                <thead>
                                <tr>
                                    <th style="width: 50px;">
                                        <input type="checkbox" id="selectAll" class="form-check-input item-checkbox" checked>
                                    </th>
                                    <th>Sản phẩm</th>
                                    <th>Giá</th>
                                    <th class="text-center">Số lượng</th>
                                    <th>Tổng</th>
                                    <th class="text-center">Thao tác</th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach items="${cart.items}" var="i">
                                    <%-- KIỂM TRA TỒN KHO CỦA SẢN PHẨM --%>
                                    <c:set var="isOutOfStock" value="${i.product.quantity <= 0}" />

                                    <tr class="${isOutOfStock ? 'out-of-stock-row' : ''}">
                                        <td>
                                            <c:choose>
                                                <%-- NẾU HẾT HÀNG: Khóa Checkbox và KHÔNG cho chọn --%>
                                                <c:when test="${isOutOfStock}">
                                                    <input type="checkbox" disabled class="form-check-input item-checkbox" title="Sản phẩm đã hết hàng">
                                                </c:when>
                                                <%-- NẾU CÒN HÀNG: Cho phép tích chọn bình thường --%>
                                                <c:otherwise>
                                                    <input type="checkbox" name="selectedIds" value="${i.product.product_id}"
                                                           class="form-check-input item-checkbox cart-item-check"
                                                           data-total="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" checked>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="width: 35%;">
                                            <div class="d-flex align-items-center">
                                                <a href="detail?pid=${i.product.product_id}">
                                                    <img src="${i.product.image_url}"
                                                         class="rounded me-3 shadow-sm ${isOutOfStock ? 'out-of-stock-img' : ''}"
                                                         style="width: 60px; height: 60px; object-fit: cover;">
                                                </a>

                                                <div class="d-flex flex-column">
                                                    <a href="detail?pid=${i.product.product_id}" class="text-decoration-none">
                                                        <strong class="${isOutOfStock ? 'text-secondary' : 'text-dark'} hover-title">
                                                                ${i.product.product_name}
                                                        </strong>
                                                    </a>

                                                    <div class="d-flex gap-1 align-items-center mt-1">
                                                        <c:if test="${i.product.discount_percent > 0}">
                                                            <span class="badge bg-warning text-dark" style="width: fit-content; font-size: 0.7rem;">
                                                                -${i.product.discount_percent}%
                                                            </span>
                                                        </c:if>

                                                        <c:if test="${isOutOfStock}">
                                                            <span class="badge bg-danger" style="font-size: 0.7rem;">
                                                                <i class="bi bi-x-circle me-1"></i>Sản phẩm đã hết hàng
                                                            </span>
                                                        </c:if>
                                                    </div>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="fw-bold ${isOutOfStock ? 'text-muted text-decoration-line-through' : 'text-dark'}">
                                                <fmt:formatNumber value="${i.price * (1 - i.product.discount_percent/100)}" type="number" />đ
                                            </div>
                                            <c:if test="${i.product.discount_percent > 0}">
                                                <small class="text-muted text-decoration-line-through">
                                                    <fmt:formatNumber value="${i.price}" type="number" />đ
                                                </small>
                                            </c:if>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <%-- ẨN NÚT TĂNG GIẢM SỐ LƯỢNG NẾU HẾT HÀNG --%>
                                                <c:when test="${isOutOfStock}">
                                                    <span class="badge bg-secondary opacity-75">Hết hàng</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="d-flex justify-content-center align-items-center">
                                                        <a href="process-cart?id=${i.product.product_id}&num=-1" class="btn btn-sm btn-outline-secondary px-2">-</a>

                                                        <input type="text" value="${i.quantity}" class="form-control form-control-sm text-center mx-1 fw-bold" style="width: 50px;" readonly>

                                                            <%-- NẾU SỐ LƯỢNG TRONG GIỎ >= TỒN KHO THÌ KHÓA NÚT TĂNG (+) --%>
                                                        <c:choose>
                                                            <c:when test="${i.quantity >= i.product.quantity}">
                                                                <button class="btn btn-sm btn-outline-secondary px-2" disabled title="Kho chỉ còn ${i.product.quantity} sản phẩm">+</button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <a href="process-cart?id=${i.product.product_id}&num=1" class="btn btn-sm btn-outline-secondary px-2">+</a>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>

                                                    <%-- Báo cho khách biết đã đạt giới hạn kho --%>
                                                    <c:if test="${i.quantity >= i.product.quantity}">
                                                        <small class="text-danger d-block mt-1" style="font-size: 0.65rem;">
                                                            Tối đa kho: ${i.product.quantity}
                                                        </small>
                                                    </c:if>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="fw-bold ${isOutOfStock ? 'text-muted' : 'text-danger'}">
                                            <c:choose>
                                                <c:when test="${isOutOfStock}">
                                                    0đ
                                                </c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number" />đ
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <button type="button" class="btn btn-sm btn-outline-danger border-0" onclick="deleteItem('${i.product.product_id}')" title="Xóa khỏi giỏ hàng">
                                                <i class="bi bi-trash fs-5"></i>
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                        <a href="home" class="btn btn-link text-decoration-none fw-bold text-dark p-0">
                            <i class="bi bi-arrow-left"></i> Tiếp tục mua sắm
                        </a>
                    </div>

                    <div class="col-md-4">
                        <div class="card shadow-sm p-4 sticky-top border-0" style="top: 115px; z-index: 100;">
                            <h4 class="mb-3">Tóm tắt đơn hàng</h4>
                            <hr>
                            <div class="d-flex justify-content-between mb-2">
                                <span>Tạm tính:</span>
                                <span id="tempTotal">0đ</span>
                            </div>
                            <div class="d-flex justify-content-between mb-3">
                                <span>Phí vận chuyển:</span>
                                <span class="text-success fw-bold">Miễn phí</span>
                            </div>
                            <hr>
                            <div class="d-flex justify-content-between mb-4">
                                <span class="fw-bold fs-5">Tổng cộng:</span>
                                <span id="finalTotal" class="fw-bold text-danger fs-3">0đ</span>
                            </div>

                            <button type="submit" id="btnCheckout" class="btn btn-primary btn-lg w-100 fw-bold shadow-sm">
                                THANH TOÁN NGAY (<span id="selectedCount">0</span>)
                            </button>
                        </div>
                    </div>
                </div>
            </form>
        </c:otherwise>
    </c:choose>
</div>

<script>
    function formatVND(amount) {
        return amount.toLocaleString('vi-VN') + 'đ';
    }

    const selectAll = document.getElementById('selectAll');
    const finalTotal = document.getElementById('finalTotal');
    const tempTotal = document.getElementById('tempTotal');
    const selectedCount = document.getElementById('selectedCount');
    const btnCheckout = document.getElementById('btnCheckout');

    function updateTotals() {
        let total = 0;
        let count = 0;

        // Chỉ lấy những checkbox của sản phẩm CÒN HÀNG (không bị disabled)
        const validCheckboxes = document.querySelectorAll('.cart-item-check:not(:disabled)');

        validCheckboxes.forEach(cb => {
            if (cb.checked) {
                total += parseFloat(cb.getAttribute('data-total'));
                count++;
            }
        });

        finalTotal.innerText = formatVND(total);
        tempTotal.innerText = formatVND(total);
        selectedCount.innerText = count;

        // Vô hiệu hóa nút Thanh toán nếu số lượng sản phẩm được chọn = 0
        if (btnCheckout) {
            btnCheckout.disabled = (count === 0);
        }
    }

    // TÍNH TOÁN NGAY KHI VỪA VÀO TRANG
    window.onload = function() {
        updateTotals();
    };

    // Lắng nghe sự kiện Checkbox sản phẩm còn hàng
    document.querySelectorAll('.cart-item-check:not(:disabled)').forEach(cb => {
        cb.addEventListener('change', () => {
            updateTotals();
            if (!cb.checked && selectAll) selectAll.checked = false;

            const validCheckboxes = document.querySelectorAll('.cart-item-check:not(:disabled)');
            const checkedCheckboxes = document.querySelectorAll('.cart-item-check:not(:disabled):checked');

            if (selectAll && validCheckboxes.length > 0 && checkedCheckboxes.length === validCheckboxes.length) {
                selectAll.checked = true;
            }
        });
    });

    // Lắng nghe nút Chọn Tất Cả (chỉ tác động sản phẩm còn hàng)
    if (selectAll) {
        selectAll.addEventListener('change', function() {
            document.querySelectorAll('.cart-item-check:not(:disabled)').forEach(cb => {
                cb.checked = this.checked;
            });
            updateTotals();
        });
    }

    function deleteItem(id) {
        if(confirm('Xóa sản phẩm này khỏi giỏ hàng?')) {
            const form = document.createElement('form');
            form.method = 'post';
            form.action = 'process-cart';

            const inputId = document.createElement('input');
            inputId.type = 'hidden';
            inputId.name = 'id';
            inputId.value = id;

            const inputNum = document.createElement('input');
            inputNum.type = 'hidden';
            inputNum.name = 'num';
            inputNum.value = '0';

            form.appendChild(inputId);
            form.appendChild(inputNum);
            document.body.appendChild(form);
            form.submit();
        }
    }
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>