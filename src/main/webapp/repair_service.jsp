<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Dịch vụ sửa chữa - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }

        /* Banner tone màu kỹ thuật, cứng cáp */
        .page-header {
            background: linear-gradient(135deg, #2b2d42 0%, #8d99ae 100%);
            color: white;
            padding: 60px 0;
            text-align: center;
            margin-bottom: 50px;
        }

        /* Thẻ dịch vụ */
        .service-card {
            background: #ffffff;
            border-radius: 10px;
            padding: 30px;
            height: 100%;
            border-bottom: 4px solid transparent;
            box-shadow: 0 4px 10px rgba(0,0,0,0.05);
            transition: all 0.3s ease;
        }

        .service-card:hover {
            transform: translateY(-5px);
            border-bottom-color: #0d6efd;
            box-shadow: 0 10px 20px rgba(0,0,0,0.1);
        }

        .service-icon {
            font-size: 2.5rem;
            color: #0d6efd;
            margin-bottom: 20px;
        }

        /* Quy trình sửa chữa */
        .process-step {
            text-align: center;
            position: relative;
            padding: 20px;
        }

        .process-icon-wrapper {
            width: 80px;
            height: 80px;
            background-color: #e7f1ff;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px auto;
            position: relative;
            z-index: 2;
        }

        .process-icon-wrapper i {
            font-size: 2rem;
            color: #0d6efd;
        }

        /* Đường gạch nối giữa các bước (ẩn trên mobile) */
        @media (min-width: 992px) {
            .process-step:not(:last-child)::after {
                content: '';
                position: absolute;
                top: 60px;
                right: -50%;
                width: 100%;
                height: 2px;
                background-color: #dee2e6;
                z-index: 1;
            }
        }

        .guarantee-box {
            background-color: #e8f5e9; /* Xanh lá nhạt */
            border-radius: 10px;
            padding: 20px;
            border-left: 5px solid #198754;
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- BANNER --%>
    <div class="page-header shadow-sm">
        <div class="container">
            <h1 class="display-5 fw-bold text-uppercase"><i class="bi bi-tools me-2"></i>Dịch vụ sửa chữa</h1>
            <p class="lead mt-3">Bảo hành uy tín tại Cần Thơ</p>
        </div>
    </div>

    <div class="container my-5">

        <%-- CÁC GÓI DỊCH VỤ --%>
        <h3 class="fw-bold text-center mb-5 border-bottom pb-2 d-inline-block mx-auto" style="display: table;">Các Dịch Vụ Nổi Bật</h3>
        <div class="row g-4 mb-5">
            <div class="col-md-4">
                <div class="service-card text-center">
                    <i class="bi bi-fan service-icon"></i>
                    <h5 class="fw-bold">Vệ Sinh PC / Laptop</h5>
                    <p class="text-muted mb-0">Tra keo tản nhiệt xịn (MX4, Thermal Grizzly), dọn dẹp bụi bẩn mảng bám, tối ưu luồng khí giúp máy mát mẻ, tăng FPS tức thì.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="service-card text-center">
                    <i class="bi bi-memory service-icon text-success"></i>
                    <h5 class="fw-bold">Nâng Cấp Linh Kiện</h5>
                    <p class="text-muted mb-0">Tư vấn và nâng cấp RAM, ổ cứng SSD, Card đồ họa (VGA) chuẩn xác, tránh nghẽn cổ chai (Bottleneck) với chi phí tối ưu nhất.</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="service-card text-center">
                    <i class="bi bi-motherboard service-icon text-danger"></i>
                    <h5 class="fw-bold">Sửa Chữa Phần Cứng</h5>
                    <p class="text-muted mb-0">Khắc phục lỗi nguồn, mainboard, màn hình xanh (BSOD), vô nước, gãy bản lề laptop với kỹ thuật viên tay nghề cao.</p>
                </div>
            </div>
        </div>

        <%-- QUY TRÌNH 4 BƯỚC --%>
        <h3 class="fw-bold text-center mb-5 mt-5">Quy Trình Xử Lý Minh Bạch</h3>
        <div class="row g-4 mb-5">
            <div class="col-lg-3 col-md-6 process-step">
                <div class="process-icon-wrapper shadow-sm">
                    <i class="bi bi-clipboard2-pulse"></i>
                </div>
                <h5 class="fw-bold">1. Tiếp nhận & Kiểm tra</h5>
                <p class="text-muted small">Kỹ thuật viên lắng nghe tình trạng, kiểm tra tổng thể máy ngay trước mặt khách hàng.</p>
            </div>
            <div class="col-lg-3 col-md-6 process-step">
                <div class="process-icon-wrapper shadow-sm">
                    <i class="bi bi-tags"></i>
                </div>
                <h5 class="fw-bold">2. Báo lỗi & Báo giá</h5>
                <p class="text-muted small">Đưa ra phương án xử lý tối ưu nhất kèm báo giá chi tiết. Khách đồng ý mới tiến hành làm.</p>
            </div>
            <div class="col-lg-3 col-md-6 process-step">
                <div class="process-icon-wrapper shadow-sm">
                    <i class="bi bi-wrench-adjustable"></i>
                </div>
                <h5 class="fw-bold">3. Tiến hành sửa chữa</h5>
                <p class="text-muted small">Khách hàng có thể ký tên lên linh kiện hoặc trực tiếp ngồi xem kỹ thuật viên thao tác.</p>
            </div>
            <div class="col-lg-3 col-md-6 process-step">
                <div class="process-icon-wrapper shadow-sm">
                    <i class="bi bi-check2-all"></i>
                </div>
                <h5 class="fw-bold">4. Bàn giao & Bảo hành</h5>
                <p class="text-muted small">Test lại máy tính ổn định, dán tem bảo hành, xuất phiếu thu và bàn giao lại cho khách.</p>
            </div>
        </div>

        <%-- CAM KẾT --%>
        <div class="row justify-content-center">
            <div class="col-lg-8">
                <div class="guarantee-box shadow-sm">
                    <h5 class="fw-bold text-success mb-3"><i class="bi bi-shield-check me-2"></i>Cam Kết Từ Technomous</h5>
                    <ul class="mb-0 text-dark" style="line-height: 1.8;">
                        <li><strong>Tuyệt đối không đánh tráo đồ:</strong> Khách hàng được ký tên lên toàn bộ linh kiện trước khi gửi máy lại.</li>
                        <li><strong>Báo đúng bệnh - Lấy đúng giá:</strong> Không vẽ thêm bệnh để thu thêm tiền.</li>
                        <li><strong>Bảo hành nghiêm chỉnh:</strong> Hỗ trợ xử lý miễn phí 100% nếu bệnh cũ tái phát trong thời gian bảo hành.</li>
                    </ul>
                </div>
            </div>
        </div>

    </div>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>