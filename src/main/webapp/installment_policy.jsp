<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chính sách trả góp - Technomous</title>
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
            max-width: 580px;
            margin: 0 auto;
            font-weight: 400;
            line-height: 1.6;
        }

        /* --- INSTALLMENT CARDS --- */
        .content-section {
            padding: 90px 0 100px;
        }

        .installment-card {
            position: relative;
            background: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 24px;
            padding: 44px 36px;
            height: 100%;
            overflow: hidden;
            transition: transform 0.45s cubic-bezier(0.16, 1, 0.3, 1),
                        border-color 0.45s ease,
                        background-color 0.45s ease;
        }

        .installment-card::before {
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

        .installment-card:hover {
            transform: translateY(-8px);
            border-color: var(--border-hover);
            background-color: #191919;
        }

        .installment-card:hover::before {
            opacity: 1;
        }

        .card-badge {
            display: inline-block;
            font-size: 0.7rem;
            font-weight: 600;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            color: var(--text-muted);
            border: 1px solid var(--border-subtle);
            padding: 5px 14px;
            border-radius: 999px;
            margin-bottom: 24px;
        }

        .card-icon-wrap {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: rgba(255, 255, 255, 0.03);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.6rem;
            color: #ffffff;
            margin-bottom: 24px;
            transition: background-color 0.35s ease, color 0.35s ease, border-color 0.35s ease;
        }

        .installment-card:hover .card-icon-wrap {
            background-color: #ffffff;
            color: #000000;
            border-color: #ffffff;
        }

        .card-title-custom {
            font-size: 1.55rem;
            font-weight: 700;
            letter-spacing: -0.02em;
            color: var(--text-primary);
            margin-bottom: 28px;
        }

        .feature-list {
            list-style-type: none;
            padding-left: 0;
            margin-bottom: 0;
        }

        .feature-list li {
            margin-bottom: 16px;
            padding-left: 32px;
            position: relative;
            color: var(--text-muted);
            font-size: 0.96rem;
            line-height: 1.6;
        }

        .feature-list li:last-child {
            margin-bottom: 0;
        }

        .feature-list li strong {
            color: #e5e5e7;
            font-weight: 600;
        }

        .feature-list li i {
            position: absolute;
            left: 0;
            top: 3px;
            color: #ffffff;
            font-size: 1.05rem;
            opacity: 0.85;
        }

        /* --- FAQ ACCORDION --- */
        .faq-section {
            margin-top: 90px;
        }

        .faq-heading {
            font-size: 2rem;
            font-weight: 700;
            letter-spacing: -0.02em;
            text-align: center;
            margin-bottom: 12px;
        }

        .faq-sub {
            color: var(--text-muted);
            text-align: center;
            margin-bottom: 44px;
            font-size: 1rem;
        }

        .accordion-cinematic .accordion-item {
            background-color: var(--bg-card);
            border: 1px solid var(--border-subtle);
            border-radius: 16px !important;
            margin-bottom: 16px;
            overflow: hidden;
            transition: border-color 0.3s ease;
        }

        .accordion-cinematic .accordion-item:hover {
            border-color: var(--border-hover);
        }

        .accordion-cinematic .accordion-button {
            background-color: transparent;
            color: var(--text-primary);
            font-weight: 600;
            font-size: 1.05rem;
            padding: 22px 28px;
            box-shadow: none !important;
        }

        .accordion-cinematic .accordion-button:not(.collapsed) {
            background-color: rgba(255, 255, 255, 0.03);
            color: #ffffff;
            border-bottom: 1px solid var(--border-subtle);
        }

        .accordion-cinematic .accordion-button::after {
            filter: invert(1) grayscale(100%) brightness(200%);
        }

        .accordion-cinematic .accordion-body {
            padding: 22px 28px 26px;
            color: var(--text-muted);
            font-size: 0.96rem;
            line-height: 1.7;
        }

        .accordion-cinematic .accordion-body strong {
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
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- CINEMATIC HERO --%>
    <section class="hero-cinematic">
        <div class="container">
            <span class="hero-eyebrow reveal">Technomous Finance</span>
            <h1 class="hero-title reveal delay-1">Chính sách trả góp</h1>
            <p class="hero-subtitle reveal delay-2">
                Sở hữu ngay siêu phẩm công nghệ — Thanh toán nhẹ nhàng mỗi tháng với lãi suất ưu đãi và thủ tục tinh gọn.
            </p>
        </div>
    </section>

    <section class="content-section">
        <div class="container" style="max-width: 1140px;">

            <%-- LỰA CHỌN TRẢ GÓP --%>
            <div class="row g-4">
                <%-- Hình thức 1: Thẻ tín dụng --%>
                <div class="col-md-6 reveal delay-1">
                    <div class="installment-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div class="card-icon-wrap">
                                <i class="bi bi-credit-card-2-front"></i>
                            </div>
                            <span class="card-badge">Lựa chọn 01</span>
                        </div>
                        <h3 class="card-title-custom">Trả góp 0% qua Thẻ tín dụng</h3>
                        <ul class="feature-list">
                            <li><i class="bi bi-check2-circle"></i><strong>Lãi suất:</strong> 0% trong suốt kỳ hạn.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Kỳ hạn linh hoạt:</strong> 3, 6, 9, 12 tháng.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Không cần trả trước:</strong> Quẹt thẻ 100% giá trị sản phẩm (nếu hạn mức đủ).</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Thủ tục:</strong> Không cần duyệt hồ sơ, làm online mất 5 phút.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Hỗ trợ:</strong> Hơn 25 ngân hàng (Vietcombank, Techcombank, VPBank, Sacombank...).</li>
                        </ul>
                    </div>
                </div>

                <%-- Hình thức 2: Công ty tài chính --%>
                <div class="col-md-6 reveal delay-2">
                    <div class="installment-card">
                        <div class="d-flex justify-content-between align-items-start">
                            <div class="card-icon-wrap">
                                <i class="bi bi-file-earmark-person"></i>
                            </div>
                            <span class="card-badge">Lựa chọn 02</span>
                        </div>
                        <h3 class="card-title-custom">Qua Công ty tài chính</h3>
                        <ul class="feature-list">
                            <li><i class="bi bi-check2-circle"></i><strong>Lãi suất:</strong> Ưu đãi từ 0% - 1.5% tùy sản phẩm.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Kỳ hạn:</strong> 6, 9, 12 tháng.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Mức trả trước:</strong> Chỉ từ 10% - 30% giá trị sản phẩm.</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Thủ tục:</strong> Chỉ cần CCCD gắn chip (Không cần chứng minh thu nhập).</li>
                            <li><i class="bi bi-check2-circle"></i><strong>Hỗ trợ:</strong> Home Credit, HD Saison, Mcredit.</li>
                        </ul>
                    </div>
                </div>
            </div>

            <%-- ĐIỀU KIỆN & GIẤY TỜ (Accordion) --%>
            <div class="faq-section reveal delay-3">
                <div class="row justify-content-center">
                    <div class="col-lg-10">
                        <h3 class="faq-heading">Câu hỏi thường gặp & Điều kiện</h3>
                        <p class="faq-sub">Giải đáp nhanh những thắc mắc phổ biến trước khi bạn đăng ký trả góp</p>

                        <div class="accordion accordion-cinematic" id="accordionInstallment">
                            <div class="accordion-item">
                                <h2 class="accordion-header" id="headingOne">
                                    <button class="accordion-button" type="button" data-bs-toggle="collapse" data-bs-target="#collapseOne" aria-expanded="true" aria-controls="collapseOne">
                                        1. Sinh viên có được hỗ trợ trả góp không?
                                    </button>
                                </h2>
                                <div id="collapseOne" class="accordion-collapse collapse show" aria-labelledby="headingOne" data-bs-parent="#accordionInstallment">
                                    <div class="accordion-body">
                                        <strong>Có.</strong> Khách hàng là sinh viên từ 18 tuổi trở lên hoàn toàn có thể tham gia trả góp qua các công ty tài chính. Thủ tục chỉ cần CCCD gắn chip và Thẻ sinh viên. Mức trả trước tối thiểu thường là 30%.
                                    </div>
                                </div>
                            </div>

                            <div class="accordion-item">
                                <h2 class="accordion-header" id="headingTwo">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapseTwo" aria-expanded="false" aria-controls="collapseTwo">
                                        2. Thẻ ATM thông thường có trả góp được không?
                                    </button>
                                </h2>
                                <div id="collapseTwo" class="accordion-collapse collapse" aria-labelledby="headingTwo" data-bs-parent="#accordionInstallment">
                                    <div class="accordion-body">
                                        <strong>Không.</strong> Để áp dụng hình thức trả góp 0%, bạn bắt buộc phải có <strong>Thẻ tín dụng (Credit Card)</strong> mang thương hiệu Visa, Mastercard hoặc JCB. Thẻ ATM nội địa (Napas) hoặc thẻ ghi nợ (Debit Card) không áp dụng được hình thức này.
                                    </div>
                                </div>
                            </div>

                            <div class="accordion-item">
                                <h2 class="accordion-header" id="headingThree">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#collapseThree" aria-expanded="false" aria-controls="collapseThree">
                                        3. Tôi có thể làm hồ sơ trả góp online không?
                                    </button>
                                </h2>
                                <div id="collapseThree" class="accordion-collapse collapse" aria-labelledby="headingThree" data-bs-parent="#accordionInstallment">
                                    <div class="accordion-body">
                                        Đối với thẻ tín dụng, bạn có thể thanh toán và chuyển đổi trả góp 100% online ngay tại website. Đối với công ty tài chính, bạn có thể gửi hồ sơ online để xét duyệt trước, sau khi được duyệt, bạn chỉ cần mang CCCD gốc đến cửa hàng Technomous gần nhất (tại Cần Thơ) để đối chiếu và nhận máy.
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>
                </div>
            </div>

        </div>
    </section>

    <jsp:include page="layout/footer.jsp" />

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>