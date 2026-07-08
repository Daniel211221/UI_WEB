<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Chi tiết đơn hàng #${order.order_id}</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
        <style>
            .product-img { width: 60px; height: 60px; object-fit: contain; background: white; border: 1px solid #eee; border-radius: 8px; }
            .card { border: none; box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075); margin-bottom: 20px; border-radius: 12px; }
            .section-title { font-size: 1rem; font-weight: bold; margin-bottom: 15px; color: #333; display: flex; align-items: center; }
            .section-title i { color: #0d6efd; margin-right: 10px; }
        </style>
    </head>
    <body class="bg-light">
        <div class="container py-5">
            <div class="d-flex justify-content-between align-items-center mb-4">
                <a href="admin-orders" class="btn btn-white shadow-sm btn-sm"><i class="bi bi-arrow-left"></i> Quay lại</a>
                <h4 class="mb-0 fw-bold">Đơn hàng #${order.order_id}</h4>
            </div>

            <div class="row">
                <div class="col-lg-8">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="section-title"><i class="bi bi-box-seam"></i>Sản phẩm đã đặt</h5>
                            <table class="table align-middle">
                                <thead class="table-light small">
                                    <tr>
                                        <th>SẢN PHẨM</th>
                                        <th class="text-center">SỐ LƯỢNG</th>
                                        <th class="text-end">ĐƠN GIÁ</th>
                                        <th class="text-end">THÀNH TIỀN</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${details}" var="d">
                                        <tr>
                                            <td>
                                                <div class="d-flex align-items-center">
                                                    <img src="${pageContext.request.contextPath}/${d.image_url}" class="product-img me-3">
                                                    <div>
                                                        <div class="fw-bold">${d.product_name}</div>
                                                        <small class="text-muted">Mã SP: #${d.product_id}</small>
                                                    </div>
                                                </div>
                                            </td>
                                            <td class="text-center">x${d.quantity}</td>
                                            <td class="text-end"><fmt:formatNumber value="${d.price}" pattern="###,###"/>đ</td>
                                            <td class="text-end fw-bold"><fmt:formatNumber value="${d.price * d.quantity}" pattern="###,###"/>đ</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                            <div class="text-end mt-3">
                                <span class="text-muted">Tổng cộng:</span>
                                <span class="text-danger fs-4 fw-bold ms-2"><fmt:formatNumber value="${order.total_money}" pattern="###,###"/>đ</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="card border-start border-primary border-4">
                        <div class="card-body">
                            <h5 class="section-title"><i class="bi bi-person"></i>Khách hàng</h5>
                            <div class="fw-bold fs-5">${order.user.fullname}</div>
                            <div class="text-muted small mb-3 text-uppercase">ID: #${order.user.user_id}</div>
                            <p class="mb-1 small"><i class="bi bi-envelope me-2"></i>${order.user.email}</p>
                            <p class="mb-0 small"><i class="bi bi-telephone me-2"></i>${order.user.phone}</p>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-body">
                            <h5 class="section-title"><i class="bi bi-info-circle"></i>Trạng thái: ${order.status_od}</h5>
                            <c:if test="${not empty order.cancel_reason}">
                                <div class="alert alert-danger mb-0 small">
                                    <strong>Lý do hủy:</strong> ${order.cancel_reason}
                                </div>
                            </c:if>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-body small">
                            <h5 class="section-title"><i class="bi bi-truck"></i>Vận chuyển</h5>
                            <p class="mb-2"><strong>Địa chỉ:</strong> ${order.shipping_address}</p>
                            <p class="mb-2"><strong>Thanh toán:</strong> ${order.payment_method}</p>
                            <p class="mb-0"><strong>Mã vận đơn:</strong> ${empty order.tracking_number ? 'Chưa có' : order.tracking_number}</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </body>
    <jsp:include page="layout/footer.jsp" />
</html>