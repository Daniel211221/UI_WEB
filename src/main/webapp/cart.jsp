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
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --radius-card: 20px;
            --radius-img: 12px;
            --radius-pill: 999px;
        }

        body {
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .cart-wrapper {
            flex: 1 0 auto;
            max-width: 1240px !important;
            padding-top: 40px;
            padding-bottom: 64px;
        }

        .page-title {
            font-size: 1.9rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        /* --- EMPTY STATE --- */
        .empty-cart-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 72px 24px;
            text-align: center;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        .empty-icon-wrap {
            width: 84px;
            height: 84px;
            border-radius: 50%;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 20px;
            color: var(--ink-secondary);
            font-size: 2.2rem;
        }

        /* --- PANELS --- */
        .cart-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 24px 28px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
        }

        @media (max-width: 768px) {
            .cart-panel {
                padding: 18px 14px;
                border-radius: 16px;
            }
        }

        /* --- TABLE --- */
        .cart-table {
            margin-bottom: 0;
        }

        .cart-table thead th {
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            border-bottom: 1px solid var(--border-subtle) !important;
            padding: 0 12px 16px;
            background: transparent;
        }

        .cart-table tbody td {
            padding: 20px 12px;
            border-bottom: 1px solid var(--border-subtle);
            vertical-align: middle;
        }

        .cart-table tbody tr:last-child td {
            border-bottom: none;
            padding-bottom: 6px;
        }

        .item-checkbox {
            width: 18px;
            height: 18px;
            cursor: pointer;
            border-radius: 6px;
            border-color: #c7c7cc;
        }

        .item-checkbox:checked {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
        }

        .item-checkbox:focus {
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.1);
            border-color: var(--ink-primary);
        }

        .product-thumb-stage {
            width: 72px;
            height: 72px;
            border-radius: var(--radius-img);
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            padding: 6px;
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-right: 16px;
        }

        .product-thumb-stage img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            transition: transform 0.3s ease;
        }

        .product-thumb-stage:hover img {
            transform: scale(1.06);
        }

        .product-name-link {
            color: var(--ink-primary);
            font-weight: 600;
            font-size: 0.94rem;
            line-height: 1.4;
            text-decoration: none;
            transition: opacity 0.2s ease;
        }

        .product-name-link:hover {
            opacity: 0.72;
        }

        .discount-pill {
            background-color: var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 3px 9px;
            font-size: 0.68rem;
            font-weight: 600;
            letter-spacing: 0.02em;
            width: fit-content;
        }

        .oos-pill {
            background-color: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
            border-radius: var(--radius-pill);
            padding: 3px 9px;
            font-size: 0.68rem;
            font-weight: 600;
        }

        .out-of-stock-row {
            background-color: #fafafa !important;
            opacity: 0.68;
        }

        .out-of-stock-img {
            filter: grayscale(100%);
        }

        /* --- QUANTITY STEPPER --- */
        .qty-stepper {
            display: inline-flex;
            align-items: center;
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-pill);
            background: var(--bg-subtle);
            padding: 3px;
            gap: 2px;
        }

        .qty-btn {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            border: none;
            background: var(--bg-surface);
            color: var(--ink-primary);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 0.95rem;
            text-decoration: none;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.06);
            transition: all 0.2s ease;
        }

        .qty-btn:hover:not(:disabled) {
            background: var(--ink-primary);
            color: #ffffff;
        }

        .qty-btn:disabled {
            background: transparent;
            color: var(--ink-muted);
            box-shadow: none;
            cursor: not-allowed;
        }

        .qty-input {
            width: 36px;
            border: none;
            background: transparent;
            text-align: center;
            font-weight: 700;
            font-size: 0.88rem;
            color: var(--ink-primary);
            padding: 0;
            outline: none;
        }

        .btn-delete-item {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            border: 1px solid transparent;
            background: transparent;
            color: var(--ink-muted);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }

        .btn-delete-item:hover {
            background: #fef2f2;
            border-color: #fecaca;
            color: #dc2626;
        }

        /* --- SUMMARY CARD --- */
        .summary-panel {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 28px;
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
            position: sticky;
            top: 92px;
            z-index: 100;
        }

        .summary-title {
            font-size: 1.15rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            color: var(--ink-primary);
            margin-bottom: 20px;
        }

        .summary-divider {
            border-top: 1px solid var(--border-subtle);
            margin: 18px 0;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 0.94rem;
            color: var(--ink-secondary);
            margin-bottom: 12px;
        }

        .summary-row strong,
        .summary-row .val {
            color: var(--ink-primary);
            font-weight: 600;
        }

        .summary-total-price {
            font-size: 1.55rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
        }

        .btn-pill-dark {
            background-color: var(--ink-primary);
            border: 1px solid var(--ink-primary);
            color: #ffffff;
            border-radius: var(--radius-pill);
            padding: 14px 24px;
            font-size: 0.92rem;
            font-weight: 700;
            letter-spacing: 0.02em;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.25s ease;
        }

        .btn-pill-dark:hover:not(:disabled) {
            background-color: #2b2b2b;
            border-color: #2b2b2b;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.14);
        }

        .btn-pill-dark:disabled {
            background-color: #d1d1d6;
            border-color: #d1d1d6;
            color: #8e8e93;
            cursor: not-allowed;
        }

        .continue-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--ink-secondary);
            font-weight: 600;
            font-size: 0.9rem;
            text-decoration: none;
            transition: color 0.2s ease;
        }

        .continue-link:hover {
            color: var(--ink-primary);
        }

        footer {
            flex-shrink: 0;
        }
    </style>
</head>
<body>

<jsp:include page="layout/header.jsp" />

<div class="container cart-wrapper">
    <h2 class="page-title"><i class="bi bi-bag"></i> Giỏ hàng của bạn</h2>

    <c:set var="cart" value="${sessionScope.cart}" />

    <c:choose>
        <c:when test="${empty cart or empty cart.items}">
            <div class="empty-cart-panel">
                <div class="empty-icon-wrap">
                    <i class="bi bi-cart-x"></i>
                </div>
                <h4 class="fw-bold mb-2">Giỏ hàng của bạn đang trống</h4>
                <p class="text-muted mb-4">Hãy khám phá thêm các sản phẩm công nghệ tinh chọn tại Technomous.</p>
                <a href="home" class="btn-pill-dark px-4">Tiếp tục mua sắm</a>
            </div>
        </c:when>

        <c:otherwise>
            <form action="checkout" method="post" id="cartForm">
                <div class="row g-4">
                    <div class="col-lg-8">
                        <div class="cart-panel mb-4">
                            <div class="table-responsive">
                                <table class="table cart-table align-middle">
                                    <thead>
                                    <tr>
                                        <th style="width: 44px;">
                                            <input type="checkbox" id="selectAll" class="form-check-input item-checkbox" checked>
                                        </th>
                                        <th>Sản phẩm</th>
                                        <th>Đơn giá</th>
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
                                            <td style="min-width: 240px;">
                                                <div class="d-flex align-items-center">
                                                    <a href="detail?pid=${i.product.product_id}" class="product-thumb-stage">
                                                        <img src="${i.product.image_url}"
                                                             class="${isOutOfStock ? 'out-of-stock-img' : ''}"
                                                             alt="${i.product.product_name}">
                                                    </a>

                                                    <div class="d-flex flex-column">
                                                        <a href="detail?pid=${i.product.product_id}" class="product-name-link ${isOutOfStock ? 'text-secondary' : ''}">
                                                            ${i.product.product_name}
                                                        </a>

                                                        <div class="d-flex gap-2 align-items-center mt-2 flex-wrap">
                                                            <c:if test="${i.product.discount_percent > 0}">
                                                                <span class="discount-pill">
                                                                    -${i.product.discount_percent}%
                                                                </span>
                                                            </c:if>

                                                            <c:if test="${isOutOfStock}">
                                                                <span class="oos-pill">
                                                                    <i class="bi bi-x-circle me-1"></i>Hết hàng
                                                                </span>
                                                            </c:if>
                                                        </div>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <div class="fw-bold ${isOutOfStock ? 'text-muted text-decoration-line-through' : 'text-dark'}" style="font-size: 0.92rem;">
                                                    <fmt:formatNumber value="${i.price * (1 - i.product.discount_percent/100)}" type="number" />đ
                                                </div>
                                                <c:if test="${i.product.discount_percent > 0}">
                                                    <small class="text-muted text-decoration-line-through" style="font-size: 0.78rem;">
                                                        <fmt:formatNumber value="${i.price}" type="number" />đ
                                                    </small>
                                                </c:if>
                                            </td>
                                            <td class="text-center">
                                                <c:choose>
                                                    <%-- ẨN NÚT TĂNG GIẢM SỐ LƯỢNG NẾU HẾT HÀNG --%>
                                                    <c:when test="${isOutOfStock}">
                                                        <span class="badge bg-light text-secondary border rounded-pill px-3 py-1">Hết hàng</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="qty-stepper">
                                                            <a href="process-cart?id=${i.product.product_id}&num=-1" class="qty-btn">−</a>

                                                            <input type="text" value="${i.quantity}" class="qty-input" readonly>

                                                            <%-- NẾU SỐ LƯỢNG TRONG GIỎ >= TỒN KHO THÌ KHÓA NÚT TĂNG (+) --%>
                                                            <c:choose>
                                                                <c:when test="${i.quantity >= i.product.quantity}">
                                                                    <button type="button" class="qty-btn" disabled title="Kho chỉ còn ${i.product.quantity} sản phẩm">+</button>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <a href="process-cart?id=${i.product.product_id}&num=1" class="qty-btn">+</a>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>

                                                        <%-- Báo cho khách biết đã đạt giới hạn kho --%>
                                                        <c:if test="${i.quantity >= i.product.quantity}">
                                                            <small class="text-danger d-block mt-1 fw-medium" style="font-size: 0.68rem;">
                                                                Tối đa kho: ${i.product.quantity}
                                                            </small>
                                                        </c:if>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="fw-bold ${isOutOfStock ? 'text-muted' : 'text-dark'}" style="font-size: 0.95rem; white-space: nowrap;">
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
                                                <button type="button" class="btn-delete-item" onclick="deleteItem('${i.product.product_id}')" title="Xóa khỏi giỏ hàng">
                                                    <i class="bi bi-trash fs-6"></i>
                                                </button>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <a href="home" class="continue-link">
                            <i class="bi bi-arrow-left"></i> Tiếp tục mua sắm
                        </a>
                    </div>

                    <div class="col-lg-4">
                        <div class="summary-panel">
                            <h4 class="summary-title">Tóm tắt đơn hàng</h4>

                            <div class="summary-row">
                                <span>Tạm tính</span>
                                <span id="tempTotal" class="val">0đ</span>
                            </div>
                            <div class="summary-row mb-0">
                                <span>Phí vận chuyển</span>
                                <span class="text-success fw-semibold">Miễn phí</span>
                            </div>

                            <div class="summary-divider"></div>

                            <div class="d-flex justify-content-between align-items-baseline mb-4">
                                <span class="fw-bold" style="font-size: 1rem;">Tổng cộng</span>
                                <span id="finalTotal" class="summary-total-price">0đ</span>
                            </div>

                            <button type="submit" id="btnCheckout" class="btn-pill-dark w-100">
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