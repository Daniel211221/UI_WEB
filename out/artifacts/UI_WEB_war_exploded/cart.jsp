<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<div class="container mt-5">
    <h2 class="mb-4"><i class="bi bi-cart3"></i> Giỏ hàng của bạn</h2>
    <div class="row">
        <div class="col-md-8">
            <div class="card shadow-sm p-3">
                <table class="table align-middle">
                    <thead>
                    <tr>
                        <th>Sản phẩm</th>
                        <th>Giá</th>
                        <th>Số lượng</th>
                        <th>Tổng</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody>
                    <tr>
                        <td>
                            <img src="https://via.placeholder.com/50" class="rounded me-2">
                            <strong>MacBook Air M3</strong>
                        </td>
                        <td>29.990.000đ</td>
                        <td><input type="number" value="1" class="form-control form-control-sm w-50"></td>
                        <td class="fw-bold">29.990.000đ</td>
                        <td><button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button></td>
                    </tr>
                    </tbody>
                </table>
            </div>
            <a href="index.jsp" class="btn btn-link mt-3"><i class="bi bi-arrow-left"></i> Tiếp tục mua sắm</a>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm p-4">
                <h4>Tóm tắt đơn hàng</h4>
                <hr>
                <div class="d-flex justify-content-between mb-2">
                    <span>Tạm tính:</span>
                    <span>29.990.000đ</span>
                </div>
                <div class="d-flex justify-content-between mb-3">
                    <span>Phí vận chuyển:</span>
                    <span class="text-success">Miễn phí</span>
                </div>
                <hr>
                <div class="d-flex justify-content-between mb-4">
                    <span class="fw-bold">Tổng cộng:</span>
                    <span class="fw-bold text-danger fs-4">29.990.000đ</span>
                </div>
                <button class="btn btn-primary btn-lg w-100">THANH TOÁN NGAY</button>
            </div>
        </div>
    </div>
</div>

</body>
</html>