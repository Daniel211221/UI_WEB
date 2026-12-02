<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Về Technomous - Công nghệ đỉnh cao</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Helvetica+Neue:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --brand-color: #111111;
            --bg-body: #f5f5f7;
            --border-color: #e5e5e5;
            --text-muted: #6e6e73;
        }

        body {
            background-color: var(--bg-body);
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            color: var(--brand-color);
        }

        /* --- BANNER --- */
        .about-header {
            position: relative;
            background: url('https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&q=80') center/cover no-repeat;
            padding: 120px 0;
            text-align: center;
            color: #ffffff;
            overflow: hidden;
        }

        .about-header::before {
            content: "";
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(17, 17, 17, 0.7); /* Phủ đen mờ thay vì xanh */
            z-index: 1;
        }

        .about-header .container {
            position: relative;
            z-index: 2;
        }

        .about-header h1 {
            font-weight: 700;
            letter-spacing: 2px;
            margin-bottom: 15px;
            font-size: 3rem;
        }

        /* --- CARDS & NỘI DUNG --- */
        .content-card {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-color);
            padding: 60px;
            box-shadow: 0 4px 24px rgba(0,0,0,0.03);
            margin-top: -60px; /* Đẩy khối nội dung đè lên banner một chút */
            position: relative;
            z-index: 10;
        }

        .content-card h2 {
            font-weight: 700;
            font-size: 28px;
            letter-spacing: -0.5px;
            margin-bottom: 30px;
        }

        .content-card p {
            font-size: 16px;
            line-height: 1.8;
            color: #495057;
            margin-bottom: 20px;
        }

        .content-card .lead {
            font-weight: 500 !important;
            color: var(--brand-color);
        }

        /* --- TẦM NHÌN & SỨ MỆNH --- */
        .vision-mission-section {
            margin-top: 40px;
            margin-bottom: 60px;
        }

        .vm-box {
            background-color: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--border-color);
            padding: 40px;
            height: 100%;
            transition: all 0.3s ease;
        }

        .vm-box:hover {
            box-shadow: 0 8px 24px rgba(0,0,0,0.06);
            transform: translateY(-5px);
        }

        .vm-icon-wrapper {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            background-color: #f5f5f7;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 20px;
        }

        .vm-icon-wrapper i {
            font-size: 1.5rem;
            color: var(--brand-color);
        }

        .vm-box h4 {
            font-weight: 700;
            font-size: 20px;
            letter-spacing: -0.5px;
            margin-bottom: 15px;
            color: var(--brand-color);
        }

        .vm-box p {
            color: var(--text-muted);
            line-height: 1.6;
            margin: 0;
            font-size: 15px;
        }

        /* Mobile responsive */
        @media (max-width: 768px) {
            .content-card { padding: 30px; }
            .about-header { padding: 80px 0 100px; }
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- PHẦN BANNER ĐẦU TRANG --%>
    <div class="about-header">
        <div class="container">
            <h1 class="text-uppercase">TECHNOMOUS</h1>
            <p class="lead fs-5 text-light fw-light">Định hình phong cách công nghệ của riêng bạn</p>
        </div>
    </div>

    <%-- NỘI DUNG CHÍNH --%>
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="content-card">
                    <h2>Giới thiệu về Technomous</h2>

                    <p class="lead">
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

                    <p class="fst-italic text-muted mt-5 pt-3 border-top">
                        "Technomous – Nơi biến đam mê công nghệ của bạn thành hiện thực."
                    </p>

                </div>
            </div>
        </div>

        <%-- PHẦN TẦM NHÌN & SỨ MỆNH --%>
        <div class="row justify-content-center vision-mission-section">
            <div class="col-lg-10">
                <div class="row g-4">
                    <div class="col-md-6">
                        <div class="vm-box">
                            <div class="vm-icon-wrapper">
                                <i class="bi bi-eye"></i>
                            </div>
                            <h4>Tầm nhìn</h4>
                            <p>Trở thành chuỗi cửa hàng cung cấp linh kiện PC và thiết bị công nghệ hàng đầu tại Việt Nam, là điểm đến tin cậy và được yêu thích nhất bởi cộng đồng xây dựng máy tính chuyên nghiệp.</p>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="vm-box">
                            <div class="vm-icon-wrapper">
                                <i class="bi bi-bullseye"></i>
                            </div>
                            <h4>Sứ mệnh</h4>
                            <p>Mang đến cho người dùng Việt những sản phẩm công nghệ chính hãng chất lượng cao, dịch vụ tư vấn chuyên nghiệp và trải nghiệm mua sắm tuyệt vời, giúp họ tự chủ và sáng tạo trong thế giới công nghệ.</p>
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