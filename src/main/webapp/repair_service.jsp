<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dịch vụ sửa chữa - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        :root {
            --bg-dark: #0a0a0a;
            --bg-card: #141414;
            --border-subtle: rgba(255, 255, 255, 0.08);
            --border-hover: rgba(255, 255, 255, 0.3);
            --text-primary: #ffffff;
            --text-muted: #8a8a8e;
        }

        body {
            background-color: var(--bg-dark);
            color: var(--text-primary);
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            overflow-x: hidden;
        }

        /* --- CINEMATIC HERO BANNER --- */
        .hero-cinematic {
            position: relative;
            padding: 130px 0 100px;
            text-align: center;
            background: radial-gradient(circle at 50% 0%, #262626 0%, var(--bg-dark) 70%);
            border-bottom: 1px solid var(--border-subtle);
            overflow: hidden;
        }

        .hero-eyebrow {
            display: inline-block;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 0.28em;
            text-transform: uppercase;
            color: var(--text-muted);
            padding: 6px 18px;
            border: 1px solid var(--border-subtle);
            border-radius: 999px;
            margin-bottom: 24px;
            background: rgba(255, 255, 255, 0.02);
        }

        .hero-title {
            font-size: clamp(2.8rem, 6vw, 4.8rem);
            font-weight: 700;
            letter-spacing: -0.03em;
            line-height: 1.05;
            margin-bottom: 20px;
            background: linear-gradient(180deg, #ffffff 0%, #8e8e93 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .hero-subtitle {
            color: var(--text-muted);
            font-size: 1.15rem;
            max-width: 560px;
            margin: 0 auto;
            font-weight: 400;
            line-height: 1.6;
        }

        /* --- SECTION HEADINGS --- */
        .section-block {
            padding: 90px 0 0;
        }

        .section-heading {
            font-size: 2rem;
            font-weight: 700;
            letter-spacing: -0.02em;
            text-align: center;
            margin-bottom: 12px;
        }

        .section-sub {
            color: var(--text-muted);
            text-align: center;
            margin-bottom: 52px;
            font-size: 1rem;
        }

        /* --- SERVICE CARDS --- */
        .service-card {
            position: relative;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 24px;
            padding: 40px 32px;
            height: 100%;
            overflow: hidden;
            transition: transform 0.45s cubic-bezier(0.16, 1, 0.3, 1),
                        border-color 0.45s ease,
                        background-color 0.45s ease;
        }

        .service-card::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 1px;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.5), transparent);
            opacity: 0;
            transition: opacity 0.45s ease;
        }

        .service-card:hover {
            transform: translateY(-8px);
            border-color: var(--border-hover);
            background-color: #191919;
        }

        .service-card:hover::before {
            opacity: 1;
        }

        .service-number-bg {
            position: absolute;
            top: 12px;
            right: 22px;
            font-size: 4.5rem;
            font-weight: 800;
            line-height: 1;
            color: rgba(255, 255, 255, 0.04);
            letter-spacing: -0.05em;
            pointer-events: none;
            transition: color 0.45s ease, transform 0.45s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .service-card:hover .service-number-bg {
            color: rgba(255, 255, 255, 0.09);
            transform: scale(1.06);
        }

        .service-icon-wrap {
            width: 58px;
            height: 58px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: rgba(255, 255, 255, 0.03);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: #ffffff;
            margin-bottom: 28px;
            transition: background-color 0.35s ease, color 0.35s ease, border-color 0.35s ease;
        }

        .service-card:hover .service-icon-wrap {
            background-color: #ffffff;
            color: #000000;
            border-color: #ffffff;
        }

        .service-title {
            font-size: 1.35rem;
            font-weight: 600;
            letter-spacing: -0.01em;
            color: var(--text-primary);
            margin-bottom: 14px;
        }

        .service-desc {
            color: var(--text-muted);
            font-size: 0.95rem;
            line-height: 1.65;
            margin-bottom: 0;
        }

        /* --- PROCESS 4 STEPS --- */
        .process-step {
            text-align: center;
            position: relative;
            padding: 16px 20px;
        }

        .process-icon-wrapper {
            width: 72px;
            height: 72px;
            background-color: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 24px auto;
            position: relative;
            z-index: 2;
            transition: background-color 0.35s ease, border-color 0.35s ease, transform 0.35s ease;
        }

        .process-icon-wrapper i {
            font-size: 1.65rem;
            color: #ffffff;
            transition: color 0.35s ease;
        }

        .process-step:hover .process-icon-wrapper {
            background-color: #ffffff;
            border-color: #ffffff;
            transform: scale(1.06);
        }

        .process-step:hover .process-icon-wrapper i {
            color: #000000;
        }

        /* Đường nối mảnh giữa các bước (ẩn trên mobile) */
        @media (min-width: 992px) {
            .process-step:not(:last-child)::after {
                content: '';
                position: absolute;
                top: 52px;
                left: 60%;
                width: 80%;
                height: 1px;
                background: linear-gradient(90deg, rgba(255,255,255,0.22), rgba(255,255,255,0.06));
                z-index: 1;
            }
        }

        .process-step-label {
            font-size: 0.72rem;
            font-weight: 600;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: var(--text-muted);
            margin-bottom: 8px;
        }

        .process-title {
            font-size: 1.12rem;
            font-weight: 600;
            color: var(--text-primary);
            margin-bottom: 10px;
        }

        .process-desc {
            color: var(--text-muted);
            font-size: 0.92rem;
            line-height: 1.6;
            margin-bottom: 0;
        }

        /* --- GUARANTEE PANEL --- */
        .guarantee-section {
            padding: 80px 0 100px;
        }

        .guarantee-box {
            background: linear-gradient(145deg, #161616 0%, #0e0e0e 100%);
            border: 1px solid var(--border-subtle);
            border-radius: 24px;
            padding: 44px 48px;
            position: relative;
            overflow: hidden;
        }

        .guarantee-box::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: linear-gradient(180deg, #ffffff 0%, rgba(255,255,255,0.15) 100%);
        }

        .guarantee-header {
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 24px;
        }

        .guarantee-header i {
            font-size: 1.6rem;
            color: #ffffff;
        }

        .guarantee-header h4 {
            font-size: 1.45rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            margin-bottom: 0;
        }

        .guarantee-list {
            list-style: none;
            padding-left: 0;
            margin-bottom: 0;
        }

        .guarantee-list li {
            position: relative;
            padding-left: 32px;
            margin-bottom: 14px;
            color: var(--text-muted);
            font-size: 0.98rem;
            line-height: 1.65;
        }

        .guarantee-list li:last-child {
            margin-bottom: 0;
        }

        .guarantee-list li i {
            position: absolute;
            left: 0;
            top: 4px;
            color: #ffffff;
            font-size: 1rem;
        }

        .guarantee-list li strong {
            color: #ffffff;
            font-weight: 600;
        }

        /* --- FADE-IN ANIMATION --- */
        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(24px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .reveal {
            animation: fadeUp 0.8s cubic-bezier(0.16, 1, 0.3, 1) forwards;
            opacity: 0;
        }
        .delay-1 { animation-delay: 0.1s; }
        .delay-2 { animation-delay: 0.2s; }
        .delay-3 { animation-delay: 0.3s; }
        .delay-4 { animation-delay: 0.4s; }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- CINEMATIC HERO --%>
    <section class="hero-cinematic">
        <div class="container">
            <span class="hero-eyebrow reveal">Technomous Care</span>
            <h1 class="hero-title reveal delay-1">Dịch vụ sửa chữa</h1>
            <p class="hero-subtitle reveal delay-2">
                Bảo hành uy tín tại Cần Thơ — Chẩn đoán chính xác, xử lý minh bạch và tận tâm trên từng linh kiện.
            </p>
        </div>
    </section>

    <div class="container" style="max-width: 1180px;">

        <%-- CÁC GÓI DỊCH VỤ --%>
        <section class="section-block">
            <h3 class="section-heading reveal">Các Dịch Vụ Nổi Bật</h3>
            <p class="section-sub reveal delay-1">Giải pháp chăm sóc và nâng cấp toàn diện cho hệ thống của bạn</p>

            <div class="row g-4">
                <div class="col-md-4 reveal delay-1">
                    <div class="service-card">
                        <span class="service-number-bg">01</span>
                        <div class="service-icon-wrap">
                            <i class="bi bi-fan"></i>
                        </div>
                        <h5 class="service-title">Vệ Sinh PC / Laptop</h5>
                        <p class="service-desc">Tra keo tản nhiệt xịn (MX4, Thermal Grizzly), dọn dẹp bụi bẩn mảng bám, tối ưu luồng khí giúp máy mát mẻ, tăng FPS tức thì.</p>
                    </div>
                </div>
                <div class="col-md-4 reveal delay-2">
                    <div class="service-card">
                        <span class="service-number-bg">02</span>
                        <div class="service-icon-wrap">
                            <i class="bi bi-memory"></i>
                        </div>
                        <h5 class="service-title">Nâng Cấp Linh Kiện</h5>
                        <p class="service-desc">Tư vấn và nâng cấp RAM, ổ cứng SSD, Card đồ họa (VGA) chuẩn xác, tránh nghẽn cổ chai (Bottleneck) với chi phí tối ưu nhất.</p>
                    </div>
                </div>
                <div class="col-md-4 reveal delay-3">
                    <div class="service-card">
                        <span class="service-number-bg">03</span>
                        <div class="service-icon-wrap">
                            <i class="bi bi-motherboard"></i>
                        </div>
                        <h5 class="service-title">Sửa Chữa Phần Cứng</h5>
                        <p class="service-desc">Khắc phục lỗi nguồn, mainboard, màn hình xanh (BSOD), vô nước, gãy bản lề laptop với kỹ thuật viên tay nghề cao.</p>
                    </div>
                </div>
            </div>
        </section>

        <%-- QUY TRÌNH 4 BƯỚC --%>
        <section class="section-block">
            <h3 class="section-heading reveal">Quy Trình Xử Lý Minh Bạch</h3>
            <p class="section-sub reveal delay-1">4 bước tiêu chuẩn giúp bạn an tâm tuyệt đối khi gửi gắm thiết bị</p>

            <div class="row g-4">
                <div class="col-lg-3 col-md-6 process-step reveal delay-1">
                    <div class="process-icon-wrapper">
                        <i class="bi bi-clipboard2-pulse"></i>
                    </div>
                    <div class="process-step-label">Bước 01</div>
                    <h5 class="process-title">Tiếp nhận & Kiểm tra</h5>
                    <p class="process-desc">Kỹ thuật viên lắng nghe tình trạng, kiểm tra tổng thể máy ngay trước mặt khách hàng.</p>
                </div>
                <div class="col-lg-3 col-md-6 process-step reveal delay-2">
                    <div class="process-icon-wrapper">
                        <i class="bi bi-tags"></i>
                    </div>
                    <div class="process-step-label">Bước 02</div>
                    <h5 class="process-title">Báo lỗi & Báo giá</h5>
                    <p class="process-desc">Đưa ra phương án xử lý tối ưu nhất kèm báo giá chi tiết. Khách đồng ý mới tiến hành làm.</p>
                </div>
                <div class="col-lg-3 col-md-6 process-step reveal delay-3">
                    <div class="process-icon-wrapper">
                        <i class="bi bi-wrench-adjustable"></i>
                    </div>
                    <div class="process-step-label">Bước 03</div>
                    <h5 class="process-title">Tiến hành sửa chữa</h5>
                    <p class="process-desc">Khách hàng có thể ký tên lên linh kiện hoặc trực tiếp ngồi xem kỹ thuật viên thao tác.</p>
                </div>
                <div class="col-lg-3 col-md-6 process-step reveal delay-4">
                    <div class="process-icon-wrapper">
                        <i class="bi bi-check2-all"></i>
                    </div>
                    <div class="process-step-label">Bước 04</div>
                    <h5 class="process-title">Bàn giao & Bảo hành</h5>
                    <p class="process-desc">Test lại máy tính ổn định, dán tem bảo hành, xuất phiếu thu và bàn giao lại cho khách.</p>
                </div>
            </div>
        </section>

        <%-- CAM KẾT --%>
        <section class="guarantee-section reveal delay-4">
            <div class="row justify-content-center">
                <div class="col-lg-10">
                    <div class="guarantee-box">
                        <div class="guarantee-header">
                            <i class="bi bi-shield-check"></i>
                            <h4>Cam Kết Từ Technomous</h4>
                        </div>
                        <ul class="guarantee-list">
                            <li><i class="bi bi-check2"></i><strong>Tuyệt đối không đánh tráo đồ:</strong> Khách hàng được ký tên lên toàn bộ linh kiện trước khi gửi máy lại.</li>
                            <li><i class="bi bi-check2"></i><strong>Báo đúng bệnh - Lấy đúng giá:</strong> Không vẽ thêm bệnh để thu thêm tiền.</li>
                            <li><i class="bi bi-check2"></i><strong>Bảo hành nghiêm chỉnh:</strong> Hỗ trợ xử lý miễn phí 100% nếu bệnh cũ tái phát trong thời gian bảo hành.</li>
                        </ul>
                    </div>
                </div>
            </div>
        </section>

    </div>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>