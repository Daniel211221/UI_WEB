<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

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
            <%-- DÙNG METHOD POST ĐỂ KHỚP VỚI CHECKOUT SERVLET --%>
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
                                    <th></th>
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach items="${cart.items}" var="i">
                                    <tr>
                                        <td>
                                            <input type="checkbox" name="selectedIds" value="${i.product.product_id}"
                                                   class="form-check-input item-checkbox cart-item-check"
                                                   data-total="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" checked>
                                        </td>
                                        <td style="width: 35%;">
                                            <div class="d-flex align-items-center">
                                                <img src="${i.product.image_url}" class="rounded me-3 shadow-sm" style="width: 60px; height: 60px; object-fit: cover;">
                                                <div class="d-flex flex-column">
                                                    <strong class="text-dark">${i.product.product_name}</strong>
                                                    <c:if test="${i.product.discount_percent > 0}">
                                                        <span class="badge bg-warning text-dark" style="width: fit-content; font-size: 0.7rem;">-${i.product.discount_percent}%</span>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="fw-bold text-dark">
                                                <fmt:formatNumber value="${i.price * (1 - i.product.discount_percent/100)}" type="number" />đ
                                            </div>
                                            <c:if test="${i.product.discount_percent > 0}">
                                                <small class="text-muted text-decoration-line-through">
                                                    <fmt:formatNumber value="${i.price}" type="number" />đ
                                                </small>
                                            </c:if>
                                        </td>
                                        <td class="text-center">
                                            <div class="d-flex justify-content-center align-items-center">
                                                <a href="process-cart?id=${i.product.product_id}&num=-1" class="btn btn-sm btn-outline-secondary px-2">-</a>
                                                <input type="text" value="${i.quantity}" class="form-control form-control-sm text-center mx-1 fw-bold" style="width: 50px;" readonly>
                                                <a href="process-cart?id=${i.product.product_id}&num=1" class="btn btn-sm btn-outline-secondary px-2">+</a>
                                            </div>
                                        </td>
                                        <td class="fw-bold text-danger">
                                            <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number" />đ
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
                        <div class="card shadow-sm p-4 sticky-top border-0" style="top: 20px;">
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
        // Query lại mỗi lần để đảm bảo lấy đúng trạng thái checkbox
        const checkboxes = document.querySelectorAll('.cart-item-check');

        checkboxes.forEach(cb => {
            if (cb.checked) {
                total += parseFloat(cb.getAttribute('data-total'));
                count++;
            }
        });

        finalTotal.innerText = formatVND(total);
        tempTotal.innerText = formatVND(total);
        selectedCount.innerText = count;

        if (btnCheckout) {
            btnCheckout.disabled = (count === 0);
        }
    }

    // TÍNH TOÁN NGAY KHI VỪA VÀO TRANG
    window.onload = function() {
        updateTotals();
    };

    // Sự kiện cho từng checkbox lẻ
    document.querySelectorAll('.cart-item-check').forEach(cb => {
        cb.addEventListener('change', () => {
            updateTotals();
            if (!cb.checked) selectAll.checked = false;
            const allChecked = document.querySelectorAll('.cart-item-check:checked').length
                               === document.querySelectorAll('.cart-item-check').length;
            if (allChecked) selectAll.checked = true;
        });
    });

    // Sự kiện cho nút chọn tất cả
    if (selectAll) {
        selectAll.addEventListener('change', function() {
            document.querySelectorAll('.cart-item-check').forEach(cb => {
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
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'id';
            input.value = id;
            form.appendChild(input);
            document.body.appendChild(form);
            form.submit();
        }
    }
</script>
<jsp:include page="layout/footer.jsp" />
</body>
</html>