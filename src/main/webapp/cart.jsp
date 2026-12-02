<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;700&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        /* --- FONTS & BASE CHUẨN NIKE --- */
        body {
            font-family: 'Helvetica Neue', 'Inter', sans-serif;
            background-color: #ffffff;
            color: #111111;
        }
        h2, h3, h4, h5 { font-weight: 500; }
        a { text-decoration: none; color: #111111; }
        a:hover { color: #707072; }

        /* --- NÚT BẤM (BUTTONS) --- */
        .btn-nike {
            background-color: #111111;
            color: #ffffff;
            border-radius: 30px;
            padding: 16px 24px;
            font-weight: 500;
            font-size: 16px;
            border: none;
            transition: background-color 0.2s;
        }
        .btn-nike:hover:not(:disabled) { background-color: #707072; color: #ffffff; }
        .btn-nike:disabled { background-color: #e5e5e5; color: #8d8d8d; cursor: not-allowed; }

        /* --- CHECKBOX TỐI GIẢN --- */
        .form-check-input { width: 22px; height: 22px; border-color: #cccccc; cursor: pointer; }
        .form-check-input:checked { background-color: #111111; border-color: #111111; }
        .form-check-input:focus { box-shadow: none; border-color: #111111; }

        /* --- CART ITEMS --- */
        .cart-item {
            padding: 24px 0;
            border-bottom: 1px solid #e5e5e5;
        }
        .cart-img-wrap {
            width: 150px;
            height: 150px;
            background-color: #f6f6f6;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .cart-img-wrap img { width: 100%; height: 100%; object-fit: contain; mix-blend-mode: darken; }

        .item-title { font-size: 16px; font-weight: 500; color: #111111; }
        .item-category { color: #707072; font-size: 16px; margin-bottom: 8px; }
        .item-price { font-size: 16px; font-weight: 500; }

        /* Nút tăng giảm số lượng */
        .qty-controls { display: flex; align-items: center; gap: 12px; }
        .qty-btn {
            width: 32px; height: 32px;
            border-radius: 50%;
            border: 1px solid #e5e5e5;
            background: #ffffff;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; color: #111;
        }
        .qty-btn:hover:not(.disabled) { border-color: #111; }
        .qty-btn.disabled { opacity: 0.3; cursor: not-allowed; }
        .qty-input { width: 40px; text-align: center; border: none; font-size: 16px; background: transparent; pointer-events: none; }

        /* Xóa sản phẩm */
        .action-icon { cursor: pointer; color: #111; background: none; border: none; padding: 8px; font-size: 20px; transition: color 0.2s;}
        .action-icon:hover { color: #707072; }

        /* --- SUMMARY SECTION --- */
        .summary-card { padding: 0 0 0 24px; position: sticky; top: 80px; }
        .summary-row { display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 16px; }
        .summary-total { border-top: 1px solid #e5e5e5; border-bottom: 1px solid #e5e5e5; padding: 16px 0; margin: 16px 0; font-weight: 500; font-size: 18px; }

        /* Hết hàng */
        .out-of-stock-row { opacity: 0.5; }
        .out-of-stock-img { filter: grayscale(100%); }

        @media (max-width: 768px) {
            .cart-img-wrap { width: 100px; height: 100px; }
            .summary-card { padding: 24px 0 0 0; }
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<div class="container mt-5 mb-5" style="max-width: 1100px;">
    <c:set var="cart" value="${sessionScope.cart}" />

    <c:choose>
        <c:when test="${empty cart or empty cart.items}">
            <div class="text-center p-5 mt-5">
                <h4 class="mb-4" style="font-size: 24px;">Giỏ hàng của bạn đang trống.</h4>
                <a href="home" class="btn-nike px-5 text-decoration-none d-inline-block">Mua sắm ngay</a>
            </div>
        </c:when>

        <c:otherwise>
            <form action="checkout" method="post" id="cartForm">
                <div class="row">
                    <!-- LEFT COLUMN: BAG -->
                    <div class="col-lg-8 pe-lg-4">
                        <div class="d-flex justify-content-between align-items-end mb-3">
                            <h2 class="mb-0" style="font-size: 24px;">Bag</h2>
                            <div class="form-check d-flex align-items-center gap-2">
                                <label class="form-check-label text-muted" for="selectAll" style="font-size: 14px;">Chọn tất cả</label>
                                <input type="checkbox" id="selectAll" class="form-check-input" checked>
                            </div>
                        </div>

                        <!-- LIST CART ITEMS -->
                        <c:forEach items="${cart.items}" var="i">
                            <c:set var="isOutOfStock" value="${i.product.quantity <= 0}" />

                            <div class="cart-item d-flex ${isOutOfStock ? 'out-of-stock-row' : ''}">
                                <!-- Checkbox -->
                                <div class="me-3 pt-2">
                                    <c:choose>
                                        <c:when test="${isOutOfStock}">
                                            <input type="checkbox" disabled class="form-check-input" title="Hết hàng">
                                        </c:when>
                                        <c:otherwise>
                                            <input type="checkbox" name="selectedIds" value="${i.product.product_id}"
                                                   class="form-check-input cart-item-check"
                                                   data-total="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" checked>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <!-- Image -->
                                <a href="detail?pid=${i.product.product_id}" class="cart-img-wrap flex-shrink-0">
                                    <img src="${i.product.image_url}" class="${isOutOfStock ? 'out-of-stock-img' : ''}" alt="${i.product.product_name}">
                                </a>

                                <!-- Details -->
                                <div class="ms-4 flex-grow-1 d-flex flex-column justify-content-between">
                                    <div>
                                        <div class="d-flex justify-content-between align-items-start">
                                            <a href="detail?pid=${i.product.product_id}" class="item-title pe-3">${i.product.product_name}</a>
                                            <div class="item-price text-end flex-shrink-0">
                                                <c:choose>
                                                    <c:when test="${isOutOfStock}">
                                                        <span class="text-muted">0đ</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <fmt:formatNumber value="${(i.price * (1 - i.product.discount_percent/100)) * i.quantity}" type="number" />đ
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>
                                        <div class="item-category">Công nghệ</div>

                                        <!-- Tags (Discount/Out of stock) -->
                                        <div class="d-flex gap-2 mb-2">
                                            <c:if test="${i.product.discount_percent > 0}">
                                                <span class="text-danger" style="font-size: 14px;">Giảm ${i.product.discount_percent}%</span>
                                                <span class="text-muted text-decoration-line-through" style="font-size: 14px;"><fmt:formatNumber value="${i.price}" type="number" />đ</span>
                                            </c:if>
                                            <c:if test="${isOutOfStock}">
                                                <span class="text-danger" style="font-size: 14px;">Hết hàng</span>
                                            </c:if>
                                        </div>
                                    </div>

                                    <!-- Actions (Qty & Delete) -->
                                    <div class="d-flex justify-content-between align-items-center mt-3">
                                        <c:choose>
                                            <c:when test="${isOutOfStock}">
                                                <span class="text-muted" style="font-size: 14px;">Không thể mua</span>
                                            </c:when>
                                            <c:otherwise>
                                                <div>
                                                    <div class="qty-controls">
                                                        <a href="process-cart?id=${i.product.product_id}&num=-1" class="qty-btn text-decoration-none">
                                                            <i class="bi bi-dash"></i>
                                                        </a>
                                                        <input type="text" value="${i.quantity}" class="qty-input fw-bold" readonly>

                                                        <c:choose>
                                                            <c:when test="${i.quantity >= i.product.quantity}">
                                                                <span class="qty-btn disabled" title="Tối đa kho: ${i.product.quantity}">
                                                                    <i class="bi bi-plus"></i>
                                                                </span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <a href="process-cart?id=${i.product.product_id}&num=1" class="qty-btn text-decoration-none">
                                                                    <i class="bi bi-plus"></i>
                                                                </a>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                    <c:if test="${i.quantity >= i.product.quantity}">
                                                        <div class="text-danger mt-1" style="font-size: 12px;">Tối đa kho: ${i.product.quantity}</div>
                                                    </c:if>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>

                                        <button type="button" class="action-icon" onclick="deleteItem('${i.product.product_id}')" title="Xóa">
                                            <i class="bi bi-trash3"></i>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- RIGHT COLUMN: SUMMARY -->
                    <div class="col-lg-4 mt-5 mt-lg-0">
                        <div class="summary-card">
                            <h2 class="mb-4" style="font-size: 24px;">Summary</h2>

                            <div class="summary-row">
                                <span>Tạm tính (<span id="selectedCount">0</span> sản phẩm)</span>
                                <span id="tempTotal">0đ</span>
                            </div>

                            <div class="summary-row">
                                <span>Phí vận chuyển</span>
                                <span>Miễn phí</span>
                            </div>

                            <div class="summary-total d-flex justify-content-between align-items-center">
                                <span>Tổng cộng</span>
                                <span id="finalTotal">0đ</span>
                            </div>

                            <button type="submit" id="btnCheckout" class="btn-nike w-100 mt-4">
                                Thanh toán
                            </button>
                        </div>
                    </div>
                </div>
            </form>
        </c:otherwise>
    </c:choose>
</div>

<!-- KỊCH BẢN JS (Giữ nguyên logic của bạn) -->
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

        const validCheckboxes = document.querySelectorAll('.cart-item-check:not(:disabled)');

        validCheckboxes.forEach(cb => {
            if (cb.checked) {
                total += parseFloat(cb.getAttribute('data-total'));
                count++;
            }
        });

        if (finalTotal) finalTotal.innerText = formatVND(total);
        if (tempTotal) tempTotal.innerText = formatVND(total);
        if (selectedCount) selectedCount.innerText = count;

        if (btnCheckout) {
            btnCheckout.disabled = (count === 0);
        }
    }

    window.onload = function() {
        updateTotals();
    };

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

            const eventId = document.createElement('input');
            eventId.type = 'hidden';
            eventId.name = 'behavior_event_id';
            eventId.value = (window.crypto && typeof window.crypto.randomUUID === 'function')
                ? window.crypto.randomUUID() : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
                    const r = Math.random() * 16 | 0;
                    return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
                });

            form.appendChild(inputId);
            form.appendChild(inputNum);
            form.appendChild(eventId);
            document.body.appendChild(form);
            form.submit();
        }
    }
</script>

<jsp:include page="layout/footer.jsp" />

</body>
</html>