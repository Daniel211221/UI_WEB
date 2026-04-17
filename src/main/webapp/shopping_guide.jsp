<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hướng dẫn mua hàng - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }

        .page-header {
            background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
            color: white;
            padding: 60px 0;
            text-align: center;
            margin-bottom: 50px;
        }

        .step-card {
            background: #ffffff;
            border: none;
            border-radius: 15px;
            padding: 30px 20px;
            height: 100%;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
            transition: transform 0.3s ease;
            text-align: center;
            position: relative;
            z-index: 1;
        }

        .step-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.1);
        }

        .step-number {
            position: absolute;
            top: -20px;
            left: 50%;
            transform: translateX(-50%);
            width: 50px;
            height: 50px;
            background-color: #fd7e14;
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            font-weight: bold;
            border: 4px solid #f8f9fa;
            z-index: 2;
        }

        .step-icon {
            font-size: 3.5rem;
            color: #0d6efd;
            margin-top: 20px;
            margin-bottom: 20px;
        }

        .step-title {
            font-weight: bold;
            margin-bottom: 15px;
            color: #212529;
        }

        .step-desc {
            color: #6c757d;
            line-height: 1.6;
            margin-bottom: 0;
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- BANNER --%>
    <div class="page-header shadow-sm">
        <div class="container">
            <h1 class="display-5 fw-bold text-uppercase"><i class="bi bi-cart-check-fill me-2"></i>Hướng dẫn mua hàng</h1>
            <p class="lead mt-3">Sở hữu dàn PC trong mơ chỉ với 4 bước cực kỳ đơn giản tại Technomous</p>
        </div>
    </div>

    <%-- CÁC BƯỚC MUA HÀNG --%>
    <div class="container my-5">
        <div class="row g-4 mt-3">

            <%-- Bước 1 --%>
            <div class="col-lg-3 col-md-6">
                <div class="step-card mt-3">
                    <div class="step-number">1</div>
                    <i class="bi bi-search step-icon"></i>
                    <h4 class="step-title">Tìm kiếm sản phẩm</h4>
                    <p class="step-desc">Duyệt qua các danh mục linh kiện PC hoặc sử dụng thanh tìm kiếm để tìm sản phẩm bạn ưng ý nhất.</p>
                </div>
            </div>

            <%-- Bước 2 --%>
            <div class="col-lg-3 col-md-6">
                <div class="step-card mt-3">
                    <div class="step-number">2</div>
                    <i class="bi bi-bag-plus step-icon text-success"></i>
                    <h4 class="step-title">Thêm vào giỏ hàng</h4>
                    <p class="step-desc">Kiểm tra thông số, số lượng và nhấn "Thêm vào giỏ" hoặc "Mua ngay" để tiến hành đặt hàng.</p>
                </div>
            </div>

            <%-- Bước 3 --%>
            <div class="col-lg-3 col-md-6">
                <div class="step-card mt-3">
                    <div class="step-number">3</div>
                    <i class="bi bi-credit-card step-icon text-warning"></i>
                    <h4 class="step-title">Điền thông tin & Thanh toán</h4>
                    <p class="step-desc">Nhập địa chỉ nhận hàng và chọn phương thức thanh toán (COD, Chuyển khoản, Thẻ tín dụng).</p>
                </div>
            </div>

            <%-- Bước 4 --%>
            <div class="col-lg-3 col-md-6">
                <div class="step-card mt-3">
                    <div class="step-number">4</div>
                    <i class="bi bi-box-seam step-icon text-danger"></i>
                    <h4 class="step-title">Nhận hàng tận tay</h4>
                    <p class="step-desc">Technomous sẽ đóng gói cẩn thận và giao hàng đến tận nhà bạn trong thời gian sớm nhất.</p>
                </div>
            </div>

        </div>

        <%-- Ghi chú thêm --%>
        <div class="row justify-content-center mt-5">
            <div class="col-lg-8 text-center">
                <div class="alert alert-info shadow-sm" role="alert">
                    <i class="bi bi-info-circle-fill me-2"></i> Nếu bạn cần tư vấn cấu hình, đừng ngần ngại nhắn tin qua Zalo hoặc gọi Hotline <strong>0912 216 427</strong> nhé!
                </div>
            </div>
        </div>
    </div>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>