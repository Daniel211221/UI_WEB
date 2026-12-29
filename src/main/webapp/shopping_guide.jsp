<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hướng dẫn mua hàng - Technomous</title>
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

        /* --- STEPS GRID --- */
        .steps-section {
            padding: 90px 0 100px;
        }

        .step-card {
            position: relative;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 20px;
            padding: 40px 28px 36px;
            height: 100%;
            overflow: hidden;
            transition: transform 0.45s cubic-bezier(0.16, 1, 0.3, 1),
                        border-color 0.45s ease,
                        background-color 0.45s ease;
        }

        .step-card::before {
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

        .step-card:hover {
            transform: translateY(-10px);
            border-color: var(--border-hover);
            background-color: #1a1a1a;
        }

        .step-card:hover::before {
            opacity: 1;
        }

        /* Số thứ tự chìm cỡ lớn mang tính điện ảnh */
        .step-number-bg {
            position: absolute;
            top: 10px;
            right: 20px;
            font-size: 5rem;
            font-weight: 800;
            line-height: 1;
            color: rgba(255, 255, 255, 0.04);
            letter-spacing: -0.05em;
            pointer-events: none;
            transition: color 0.45s ease, transform 0.45s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .step-card:hover .step-number-bg {
            color: rgba(255, 255, 255, 0.09);
            transform: scale(1.06);
        }

        .step-icon-wrap {
            width: 56px;
            height: 56px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: rgba(255, 255, 255, 0.03);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
            color: #ffffff;
            margin-bottom: 32px;
            transition: background-color 0.35s ease, color 0.35s ease, border-color 0.35s ease;
        }

        .step-card:hover .step-icon-wrap {
            background-color: #ffffff;
            color: #000000;
            border-color: #ffffff;
        }

        .step-label {
            font-size: 0.72rem;
            font-weight: 600;
            letter-spacing: 0.2em;
            text-transform: uppercase;
            color: var(--text-muted);
            margin-bottom: 10px;
        }

        .step-title {
            font-size: 1.3rem;
            font-weight: 600;
            letter-spacing: -0.01em;
            color: var(--text-primary);
            margin-bottom: 14px;
        }

        .step-desc {
            color: var(--text-muted);
            font-size: 0.95rem;
            line-height: 1.65;
            margin-bottom: 0;
        }

        /* --- SUPPORT CTA BANNER --- */
        .cta-panel {
            margin-top: 64px;
            background: linear-gradient(145deg, #161616 0%, #0e0e0e 100%);
            border: 1px solid var(--border-subtle);
            border-radius: 24px;
            padding: 40px 44px;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 24px;
        }

        .cta-title {
            font-size: 1.45rem;
            font-weight: 600;
            letter-spacing: -0.01em;
            margin-bottom: 6px;
        }

        .cta-desc {
            color: var(--text-muted);
            margin-bottom: 0;
            font-size: 0.98rem;
        }

        .btn-pill-light {
            background-color: #ffffff;
            color: #000000;
            border: 1px solid #ffffff;
            border-radius: 999px;
            padding: 13px 30px;
            font-weight: 600;
            font-size: 0.92rem;
            letter-spacing: 0.02em;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            transition: transform 0.25s ease, background-color 0.25s ease;
        }

        .btn-pill-light:hover {
            background-color: #e5e5e5;
            color: #000000;
            transform: scale(1.03);
        }

        .btn-pill-ghost {
            background-color: transparent;
            color: #ffffff;
            border: 1px solid var(--border-hover);
            border-radius: 999px;
            padding: 13px 28px;
            font-weight: 500;
            font-size: 0.92rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: background-color 0.25s ease, color 0.25s ease;
        }

        .btn-pill-ghost:hover {
            background-color: rgba(255, 255, 255, 0.08);
            color: #ffffff;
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
            <span class="hero-eyebrow reveal">Technomous Guide</span>
            <h1 class="hero-title reveal delay-1">Hướng dẫn mua hàng</h1>
            <p class="hero-subtitle reveal delay-2">
                Sở hữu dàn PC trong mơ chỉ với 4 bước tinh gọn, minh bạch và an toàn tuyệt đối tại Technomous.
            </p>
        </div>
    </section>

    <%-- CÁC BƯỚC MUA HÀNG --%>
    <section class="steps-section">
        <div class="container" style="max-width: 1200px;">
            <div class="row g-4">

                <%-- Bước 1 --%>
                <div class="col-lg-3 col-md-6 reveal delay-1">
                    <div class="step-card">
                        <span class="step-number-bg">01</span>
                        <div class="step-icon-wrap">
                            <i class="bi bi-search"></i>
                        </div>
                        <div class="step-label">Bước 01</div>
                        <h4 class="step-title">Tìm kiếm sản phẩm</h4>
                        <p class="step-desc">Duyệt qua các danh mục linh kiện PC hoặc sử dụng thanh tìm kiếm để chọn sản phẩm bạn ưng ý nhất.</p>
                    </div>
                </div>

                <%-- Bước 2 --%>
                <div class="col-lg-3 col-md-6 reveal delay-2">
                    <div class="step-card">
                        <span class="step-number-bg">02</span>
                        <div class="step-icon-wrap">
                            <i class="bi bi-bag-plus"></i>
                        </div>
                        <div class="step-label">Bước 02</div>
                        <h4 class="step-title">Thêm vào giỏ hàng</h4>
                        <p class="step-desc">Kiểm tra kỹ thông số, số lượng và nhấn "Thêm vào giỏ" hoặc "Mua ngay" để tiến hành đặt hàng.</p>
                    </div>
                </div>

                <%-- Bước 3 --%>
                <div class="col-lg-3 col-md-6 reveal delay-3">
                    <div class="step-card">
                        <span class="step-number-bg">03</span>
                        <div class="step-icon-wrap">
                            <i class="bi bi-credit-card"></i>
                        </div>
                        <div class="step-label">Bước 03</div>
                        <h4 class="step-title">Thanh toán</h4>
                        <p class="step-desc">Nhập địa chỉ nhận hàng và chọn phương thức thanh toán phù hợp: COD, Chuyển khoản hoặc Thẻ tín dụng.</p>
                    </div>
                </div>

                <%-- Bước 4 --%>
                <div class="col-lg-3 col-md-6 reveal delay-4">
                    <div class="step-card">
                        <span class="step-number-bg">04</span>
                        <div class="step-icon-wrap">
                            <i class="bi bi-box-seam"></i>
                        </div>
                        <div class="step-label">Bước 04</div>
                        <h4 class="step-title">Nhận hàng tận tay</h4>
                        <p class="step-desc">Technomous sẽ đóng gói chống sốc cẩn thận và giao đến tận nhà bạn trong thời gian sớm nhất.</p>
                    </div>
                </div>

            </div>

            <%-- Hỗ trợ & CTA --%>
            <div class="cta-panel reveal delay-4">
                <div>
                    <h5 class="cta-title">Cần tư vấn cấu hình phù hợp?</h5>
                    <p class="cta-desc">Đội ngũ kỹ thuật luôn sẵn sàng hỗ trợ qua Zalo hoặc Hotline <strong>0912 216 427</strong>.</p>
                </div>
                <div class="d-flex flex-wrap gap-3">
                    <a href="tel:0912216427" class="btn-pill-light">
                        <i class="bi bi-telephone-fill"></i> Gọi 0912 216 427
                    </a>
                    <a href="home" class="btn-pill-ghost">
                        Khám phá sản phẩm <i class="bi bi-arrow-right"></i>
                    </a>
                </div>
            </div>
        </div>
    </section>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>