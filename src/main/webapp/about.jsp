<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Về Technomous - Công nghệ đỉnh cao</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        /* CSS cho trang About */
        body {
            background-color: #f8f9fa;
        }
        .about-header {
            background: linear-gradient(rgba(13, 110, 253, 0.85), rgba(13, 110, 253, 0.85)),
                        url('https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&q=80');
            background-size: cover;
            background-position: center;
            color: white;
            padding: 80px 0; /* Chiều cao banner */
            text-align: center;
            margin-bottom: 50px;
        }
        .about-content {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05); /* Đổ bóng nhẹ cho khung nội dung */
            line-height: 1.8;
            color: #495057;
        }
        .about-content h2 {
            color: #212529;
            border-bottom: 2px solid #0d6efd; /* Đường gạch chân dưới tiêu đề */
            display: inline-block;
            padding-bottom: 10px;
            margin-bottom: 30px;
        }
        /* CSS cho phần Tầm nhìn & Sứ mệnh */
        .vision-mission-section {
            margin-top: 60px;
            padding: 40px;
            background-color: #ffffff;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
        }
        .vision-box, .mission-box {
            padding: 40px;
            border-radius: 12px;
            height: 100%; /* Cho 2 ô cao bằng nhau */
        }
        .vision-box {
            background-color: #e7f1ff; /* Màu xanh nhạt cho Tầm nhìn */
            border-left: 5px solid #0d6efd;
        }
        .mission-box {
            background-color: #fef1e6; /* Màu cam nhạt cho Sứ mệnh */
            border-left: 5px solid #fd7e14;
        }
        .icon-box i {
            font-size: 2.5rem;
            color: #0d6efd;
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- PHẦN BANNER ĐẦU TRANG --%>
    <div class="about-header shadow-sm">
        <div class="container">
            <h1 class="display-4 fw-bold text-uppercase">TECHNOMOUS</h1>
            <p class="lead fs-4">Định hình phong cách công nghệ của riêng bạn</p>
        </div>
    </div>

    <%-- NỘI DUNG CHÍNH --%>
    <div class="container my-5">
        <div class="row justify-content-center">
            <div class="col-lg-10"> <div class="about-content">
                    <h2 class="fw-bold">Giới thiệu về Technomous</h2>

                    <p class="lead fw-normal text-dark">
                        Chào mừng bạn đến với <strong>Technomous</strong> – không gian dành riêng cho những ai đam mê công nghệ và mong muốn xây dựng cho mình những bộ PC mà mình khao khát.
                    </p>

                    <p>
                        Được thành lập bởi đội ngũ những người trẻ có niềm đam mê mãnh liệt với phần cứng máy tính, chúng tôi hiểu rằng một chiếc PC không chỉ là công cụ làm việc hay giải trí đơn thuần. Nó là sự thể hiện cá tính, là niềm tự hào và là người bạn đồng hành tin cậy trên con đường chinh phục những đỉnh cao mới, dù bạn là một game thủ, một nhà thiết kế đồ họa hay một lập trình viên.
                    </p>

                    <p>
                        Tại <strong>Technomous</strong>, chúng tôi không chỉ cung cấp các linh kiện máy tính chính hãng từ những thương hiệu hàng đầu thế giới như Corsair, Asus, MSI, Nvidia, AMD... mà còn mang đến những giải pháp xây dựng cấu hình tối ưu, phù hợp nhất với nhu cầu và ngân sách của từng khách hàng. Chúng tôi không ngừng cập nhật những xu hướng công nghệ mới nhất để đảm bảo bạn luôn có được những trải nghiệm đỉnh cao.
                    </p>

                    <p>
                        Với phương châm "Khách hàng là trọng tâm", đội ngũ tư vấn và kỹ thuật chuyên nghiệp của chúng tôi luôn sẵn sàng lắng nghe, hỗ trợ và đồng hành cùng bạn từ khâu lựa chọn linh kiện, lắp ráp cho đến dịch vụ hậu mãi, bảo hành chu đáo.
                    </p>

                    <p class="fst-italic text-muted mt-4">
                        "Technomous – Nơi biến đam mê công nghệ của bạn thành hiện thực."
                    </p>

                    <%-- KẾT THÚC PHẦN BẠN VIẾT --%>

                </div>
            </div>
        </div>

        <%-- PHẦN TẦM NHÌN & SỨ MỆNH --%>
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="vision-mission-section mt-5 shadow-sm">
                    <div class="row g-4">
                        <div class="col-md-6">
                            <div class="vision-box">
                                <h4 class="fw-bold text-primary"><i class="bi bi-eye-fill me-2"></i>Tầm nhìn</h4>
                                <p class="mb-0 text-muted">Trở thành chuỗi cửa hàng cung cấp linh kiện PC và thiết bị công nghệ hàng đầu tại Việt Nam, là điểm đến tin cậy và được yêu thích nhất bởi cộng đồng xây dựng máy tính chuyên nghiệp.</p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mission-box">
                                <h4 class="fw-bold text-warning">
                                    <i class="bi bi-sun-fill me-2 fs-3" style="color: #ffc107;"></i>Sứ mệnh
                                </h4>
                                <p class="mb-0 text-muted">Mang đến cho người dùng Việt những sản phẩm công nghệ chính hãng chất lượng cao, dịch vụ tư vấn chuyên nghiệp và trải nghiệm mua sắm tuyệt vời, giúp họ tự chủ và sáng tạo trong thế giới công nghệ.</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>