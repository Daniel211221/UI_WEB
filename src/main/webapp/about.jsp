<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Về Technomous - Công nghệ đỉnh cao</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">

    <style>
        :root {
            --ink-primary: #111111;
            --ink-secondary: #52525b;
            --ink-muted: #71717a;
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f4f4f5;
            --border-subtle: #e5e5e7;
            --radius-card: 24px;
            --radius-pill: 999px;
        }

        body {
            background-color: var(--bg-body);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            color: var(--ink-primary);
            -webkit-font-smoothing: antialiased;
            overflow-x: hidden;
        }

        /* --- CINEMATIC HERO BANNER --- */
        .about-hero {
            position: relative;
            min-height: 76vh;
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            color: #ffffff;
            background-color: #09090b;
            overflow: hidden;
            padding: 120px 20px 150px;
        }

        .about-hero-bg {
            position: absolute;
            inset: 0;
            background: url('https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&q=80') center/cover no-repeat;
            transform: scale(1.06);
            filter: grayscale(100%) contrast(1.1) brightness(0.45);
            animation: slowZoom 22s ease-in-out infinite alternate;
            z-index: 1;
        }

        .about-hero-overlay {
            position: absolute;
            inset: 0;
            background: radial-gradient(circle at center, rgba(9, 9, 11, 0.25) 0%, rgba(9, 9, 11, 0.88) 100%),
                        linear-gradient(180deg, rgba(9, 9, 11, 0.55) 0%, rgba(9, 9, 11, 0.2) 50%, rgba(9, 9, 11, 0.95) 100%);
            z-index: 2;
        }

        .about-hero .container {
            position: relative;
            z-index: 3;
            max-width: 900px;
        }

        .hero-eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.28em;
            text-transform: uppercase;
            color: rgba(255, 255, 255, 0.88);
            padding: 7px 18px;
            border-radius: var(--radius-pill);
            border: 1px solid rgba(255, 255, 255, 0.22);
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            margin-bottom: 24px;
            animation: fadeUp 0.7s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .hero-title {
            font-size: clamp(2.8rem, 7vw, 5.5rem);
            font-weight: 900;
            letter-spacing: -0.04em;
            line-height: 0.96;
            text-transform: uppercase;
            margin-bottom: 20px;
            animation: fadeUp 0.85s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .hero-subtitle {
            font-size: clamp(1.05rem, 2vw, 1.35rem);
            font-weight: 400;
            color: rgba(255, 255, 255, 0.78);
            max-width: 600px;
            margin: 0 auto;
            letter-spacing: -0.01em;
            line-height: 1.5;
            animation: fadeUp 1s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .scroll-indicator {
            position: absolute;
            bottom: 36px;
            left: 50%;
            transform: translateX(-50%);
            z-index: 3;
            color: rgba(255, 255, 255, 0.5);
            font-size: 0.7rem;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
        }

        .scroll-line {
            width: 1px;
            height: 36px;
            background: linear-gradient(180deg, rgba(255,255,255,0.6), transparent);
        }

        /* --- MAIN CONTENT CARD --- */
        .content-card {
            background: var(--bg-surface);
            border-radius: var(--radius-card);
            border: 1px solid var(--border-subtle);
            padding: 64px 72px;
            box-shadow: 0 24px 64px rgba(0, 0, 0, 0.08);
            margin-top: -90px;
            position: relative;
            z-index: 10;
            animation: fadeUp 0.9s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }

        .section-eyebrow {
            display: inline-block;
            font-size: 0.7rem;
            font-weight: 700;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: var(--ink-muted);
            margin-bottom: 12px;
        }

        .content-card h2 {
            font-weight: 800;
            font-size: clamp(1.8rem, 3vw, 2.4rem);
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin-bottom: 28px;
            line-height: 1.15;
        }

        .content-card p {
            font-size: 1.02rem;
            line-height: 1.85;
            color: var(--ink-secondary);
            margin-bottom: 22px;
        }

        .content-card .lead-statement {
            font-size: 1.2rem;
            font-weight: 500;
            line-height: 1.65;
            color: var(--ink-primary);
            margin-bottom: 28px;
        }

        .brand-quote {
            margin-top: 40px;
            padding: 20px 0 20px 24px;
            border-left: 3px solid var(--ink-primary);
            font-size: 1.08rem;
            font-weight: 600;
            font-style: italic;
            color: var(--ink-primary);
            letter-spacing: -0.01em;
        }

        /* --- VISION & MISSION --- */
        .vision-mission-section {
            margin-top: 32px;
            margin-bottom: 88px;
        }

        .vm-box {
            border-radius: var(--radius-card);
            padding: 44px 40px;
            height: 100%;
            transition: transform 0.35s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.35s ease;
            position: relative;
            overflow: hidden;
        }

        .vm-box:hover {
            transform: translateY(-6px);
        }

        .vm-box-dark {
            background: var(--ink-primary);
            color: #ffffff;
            border: 1px solid var(--ink-primary);
            box-shadow: 0 16px 40px rgba(0, 0, 0, 0.14);
        }

        .vm-box-dark:hover {
            box-shadow: 0 24px 56px rgba(0, 0, 0, 0.24);
        }

        .vm-box-light {
            background: var(--bg-surface);
            color: var(--ink-primary);
            border: 1px solid var(--border-subtle);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.04);
        }

        .vm-box-light:hover {
            box-shadow: 0 18px 44px rgba(0, 0, 0, 0.08);
        }

        .vm-icon-wrapper {
            width: 52px;
            height: 52px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 24px;
            font-size: 1.35rem;
        }

        .vm-box-dark .vm-icon-wrapper {
            background: rgba(255, 255, 255, 0.12);
            color: #ffffff;
            border: 1px solid rgba(255, 255, 255, 0.16);
        }

        .vm-box-light .vm-icon-wrapper {
            background: var(--bg-subtle);
            color: var(--ink-primary);
            border: 1px solid var(--border-subtle);
        }

        .vm-label {
            font-size: 0.68rem;
            font-weight: 700;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            margin-bottom: 8px;
            display: block;
        }

        .vm-box-dark .vm-label { color: rgba(255, 255, 255, 0.55); }
        .vm-box-light .vm-label { color: var(--ink-muted); }

        .vm-box h4 {
            font-weight: 800;
            font-size: 1.6rem;
            letter-spacing: -0.02em;
            margin-bottom: 14px;
        }

        .vm-box p {
            line-height: 1.7;
            margin: 0;
            font-size: 0.96rem;
        }

        .vm-box-dark p { color: rgba(255, 255, 255, 0.78); }
        .vm-box-light p { color: var(--ink-secondary); }

        /* --- ANIMATIONS --- */
        @keyframes slowZoom {
            from { transform: scale(1.04); }
            to { transform: scale(1.14); }
        }

        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(22px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        /* --- RESPONSIVE --- */
        @media (max-width: 768px) {
            .about-hero { min-height: 62vh; padding: 90px 16px 120px; }
            .content-card { padding: 36px 24px; margin-top: -60px; border-radius: 20px; }
            .vm-box { padding: 32px 26px; }
            .scroll-indicator { display: none; }
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- PHẦN BANNER CINEMATIC ĐẦU TRANG --%>
    <section class="about-hero">
        <div class="about-hero-bg"></div>
        <div class="about-hero-overlay"></div>
        <div class="container">
            <div class="hero-eyebrow">
                <i class="bi bi-cpu"></i> About Our Brand
            </div>
            <h1 class="hero-title">TECHNOMOUS</h1>
            <p class="hero-subtitle">Định hình phong cách công nghệ của riêng bạn</p>
        </div>
        <div class="scroll-indicator">
            <span>Khám phá</span>
            <div class="scroll-line"></div>
        </div>
    </section>

    <%-- NỘI DUNG CHÍNH --%>
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="content-card">
                    <span class="section-eyebrow">Câu chuyện của chúng tôi</span>
                    <h2>Giới thiệu về Technomous</h2>

                    <p class="lead-statement">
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

                    <div class="brand-quote">
                        "Technomous – Nơi biến đam mê công nghệ của bạn thành hiện thực."
                    </div>
                </div>
            </div>
        </div>

        <%-- PHẦN TẦM NHÌN & SỨ MỆNH --%>
        <div class="row justify-content-center vision-mission-section">
            <div class="col-lg-10">
                <div class="row g-4">
                    <div class="col-md-6">
                        <div class="vm-box vm-box-dark">
                            <div class="vm-icon-wrapper">
                                <i class="bi bi-eye"></i>
                            </div>
                            <span class="vm-label">01 / Vision</span>
                            <h4>Tầm nhìn</h4>
                            <p>Trở thành chuỗi cửa hàng cung cấp linh kiện PC và thiết bị công nghệ hàng đầu tại Việt Nam, là điểm đến tin cậy và được yêu thích nhất bởi cộng đồng xây dựng máy tính chuyên nghiệp.</p>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="vm-box vm-box-light">
                            <div class="vm-icon-wrapper">
                                <i class="bi bi-bullseye"></i>
                            </div>
                            <span class="vm-label">02 / Mission</span>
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