<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chính sách bảo mật - Technomous</title>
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
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            overflow-x: hidden;
            -webkit-font-smoothing: antialiased;
        }

        /* --- CINEMATIC HERO BANNER --- */
        .hero-cinematic {
            position: relative;
            padding: 120px 20px 135px;
            text-align: center;
            color: #ffffff;
            background: radial-gradient(circle at 50% 0%, #27272a 0%, #09090b 75%);
            overflow: hidden;
        }

        .hero-cinematic::after {
            content: "";
            position: absolute;
            inset: 0;
            background: linear-gradient(180deg, rgba(9, 9, 11, 0.2) 0%, rgba(9, 9, 11, 0.85) 100%);
            pointer-events: none;
        }

        .hero-cinematic .container {
            position: relative;
            z-index: 2;
        }

        .hero-eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 0.72rem;
            font-weight: 700;
            letter-spacing: 0.24em;
            text-transform: uppercase;
            color: rgba(255, 255, 255, 0.88);
            padding: 7px 18px;
            border: 1px solid rgba(255, 255, 255, 0.22);
            border-radius: var(--radius-pill);
            margin-bottom: 24px;
            background: rgba(255, 255, 255, 0.07);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
        }

        .hero-title {
            font-size: clamp(2.4rem, 5.8vw, 4.4rem);
            font-weight: 900;
            letter-spacing: -0.04em;
            line-height: 1.02;
            margin-bottom: 20px;
            color: #ffffff;
        }

        .hero-meta {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: rgba(255, 255, 255, 0.75);
            font-size: 0.88rem;
            font-weight: 500;
            padding: 8px 20px;
            border-radius: var(--radius-pill);
            background: rgba(255, 255, 255, 0.06);
            border: 1px solid rgba(255, 255, 255, 0.14);
        }

        /* --- POLICY CONTENT --- */
        .policy-section {
            padding: 0 0 96px;
            margin-top: -64px;
            position: relative;
            z-index: 10;
        }

        .policy-intro {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 36px 40px;
            margin-bottom: 24px;
            color: var(--ink-secondary);
            font-size: 1.06rem;
            line-height: 1.8;
            box-shadow: 0 20px 48px rgba(0, 0, 0, 0.06);
        }

        .policy-intro strong {
            color: var(--ink-primary);
            font-weight: 700;
        }

        .policy-card {
            position: relative;
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 36px 40px 34px;
            margin-bottom: 20px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
            transition: transform 0.35s cubic-bezier(0.16, 1, 0.3, 1),
                        box-shadow 0.35s ease,
                        border-color 0.35s ease;
        }

        .policy-card:hover {
            transform: translateY(-4px);
            border-color: #d1d1d6;
            box-shadow: 0 16px 36px rgba(0, 0, 0, 0.06);
        }

        .policy-number-bg {
            position: absolute;
            top: 10px;
            right: 26px;
            font-size: 4.5rem;
            font-weight: 900;
            line-height: 1;
            color: rgba(17, 17, 17, 0.04);
            letter-spacing: -0.05em;
            pointer-events: none;
            transition: color 0.35s ease;
        }

        .policy-card:hover .policy-number-bg {
            color: rgba(17, 17, 17, 0.08);
        }

        .policy-card-header {
            display: flex;
            align-items: center;
            gap: 16px;
            margin-bottom: 18px;
        }

        .policy-icon-wrap {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            border: 1px solid var(--border-subtle);
            background: var(--bg-subtle);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
            color: var(--ink-primary);
            flex-shrink: 0;
            transition: background-color 0.3s ease, color 0.3s ease, border-color 0.3s ease;
        }

        .policy-card:hover .policy-icon-wrap {
            background-color: var(--ink-primary);
            border-color: var(--ink-primary);
            color: #ffffff;
        }

        .policy-card h3 {
            font-size: 1.32rem;
            font-weight: 700;
            letter-spacing: -0.02em;
            margin: 0;
            color: var(--ink-primary);
        }

        .policy-card p {
            color: var(--ink-secondary);
            font-size: 0.98rem;
            line-height: 1.75;
            margin-bottom: 14px;
        }

        .policy-card p:last-child {
            margin-bottom: 0;
        }

        .policy-list {
            list-style: none;
            padding-left: 0;
            margin-bottom: 0;
        }

        .policy-list li {
            position: relative;
            padding-left: 28px;
            margin-bottom: 12px;
            color: var(--ink-secondary);
            font-size: 0.96rem;
            line-height: 1.7;
        }

        .policy-list li:last-child {
            margin-bottom: 0;
        }

        .policy-list li i {
            position: absolute;
            left: 0;
            top: 4px;
            color: var(--ink-primary);
            font-size: 1rem;
        }

        .policy-list li strong {
            color: var(--ink-primary);
            font-weight: 600;
        }

        /* --- CONTACT CTA (DARK CONTRAST CARD) --- */
        .contact-panel {
            margin-top: 32px;
            background: var(--ink-primary);
            color: #ffffff;
            border: 1px solid var(--ink-primary);
            border-radius: var(--radius-card);
            padding: 40px 44px;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 24px;
            box-shadow: 0 20px 48px rgba(0, 0, 0, 0.14);
        }

        .contact-panel h5 {
            font-size: 1.35rem;
            font-weight: 700;
            letter-spacing: -0.02em;
            margin-bottom: 6px;
            color: #ffffff;
        }

        .contact-panel p {
            color: rgba(255, 255, 255, 0.72);
            margin-bottom: 0;
            font-size: 0.95rem;
        }

        .btn-pill-light {
            background-color: #ffffff;
            color: var(--ink-primary);
            border: 1px solid #ffffff;
            border-radius: var(--radius-pill);
            padding: 12px 28px;
            font-weight: 600;
            font-size: 0.92rem;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            transition: transform 0.25s ease, background-color 0.25s ease;
        }

        .btn-pill-light:hover {
            background-color: #e5e5e7;
            color: var(--ink-primary);
            transform: translateY(-2px);
        }

        /* --- FADE-IN ANIMATION --- */
        @keyframes fadeUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .reveal {
            animation: fadeUp 0.75s cubic-bezier(0.16, 1, 0.3, 1) forwards;
            opacity: 0;
        }
        .delay-1 { animation-delay: 0.08s; }
        .delay-2 { animation-delay: 0.16s; }
        .delay-3 { animation-delay: 0.24s; }
        .delay-4 { animation-delay: 0.32s; }

        @media (max-width: 768px) {
            .hero-cinematic { padding: 90px 16px 110px; }
            .policy-section { margin-top: -48px; }
            .policy-intro, .policy-card, .contact-panel { padding: 28px 22px; border-radius: 20px; }
        }
    </style>
</head>
<body>
    <jsp:include page="layout/header.jsp" />

    <%-- CINEMATIC HERO --%>
    <section class="hero-cinematic">
        <div class="container">
            <span class="hero-eyebrow reveal"><i class="bi bi-shield-check"></i> Technomous Privacy</span>
            <h1 class="hero-title reveal delay-1">Chính sách bảo mật</h1>
            <div class="hero-meta reveal delay-2">
                <i class="bi bi-clock-history"></i>
                <span>Cập nhật lần cuối: Ngày 16 tháng 04 năm 2026</span>
            </div>
        </div>
    </section>

    <section class="policy-section">
        <div class="container" style="max-width: 960px;">

            <%-- Lời mở đầu --%>
            <div class="policy-intro reveal delay-1">
                Chào mừng bạn đến với <strong>Technomous</strong>. Chúng tôi tôn trọng quyền riêng tư của bạn và cam kết bảo vệ dữ liệu cá nhân của bạn. Chính sách này sẽ cho bạn biết cách chúng tôi xử lý dữ liệu của bạn khi bạn truy cập trang web của chúng tôi.
            </div>

            <%-- Mục 1 --%>
            <div class="policy-card reveal delay-1">
                <span class="policy-number-bg">01</span>
                <div class="policy-card-header">
                    <div class="policy-icon-wrap">
                        <i class="bi bi-database"></i>
                    </div>
                    <h3>1. Thông tin chúng tôi thu thập</h3>
                </div>
                <p>Chúng tôi có thể thu thập, sử dụng và lưu trữ các loại dữ liệu cá nhân khác nhau về bạn bao gồm:</p>
                <ul class="policy-list">
                    <li><i class="bi bi-check2"></i><strong>Dữ liệu định danh:</strong> Họ tên, tên người dùng.</li>
                    <li><i class="bi bi-check2"></i><strong>Dữ liệu liên hệ:</strong> Địa chỉ email, số điện thoại và địa chỉ giao hàng.</li>
                    <li><i class="bi bi-check2"></i><strong>Dữ liệu giao dịch:</strong> Chi tiết về các sản phẩm bạn đã mua từ chúng tôi.</li>
                </ul>
            </div>

            <%-- Mục 2 --%>
            <div class="policy-card reveal delay-2">
                <span class="policy-number-bg">02</span>
                <div class="policy-card-header">
                    <div class="policy-icon-wrap">
                        <i class="bi bi-gear"></i>
                    </div>
                    <h3>2. Cách chúng tôi sử dụng thông tin</h3>
                </div>
                <p>Technomous sử dụng thông tin của bạn để:</p>
                <ul class="policy-list">
                    <li><i class="bi bi-check2"></i>Xử lý đơn hàng và giao sản phẩm đến tận tay bạn.</li>
                    <li><i class="bi bi-check2"></i>Quản lý tài khoản và hỗ trợ kỹ thuật.</li>
                    <li><i class="bi bi-check2"></i>Gửi thông báo về các chương trình khuyến mãi (nếu bạn đồng ý).</li>
                </ul>
            </div>

            <%-- Mục 3 --%>
            <div class="policy-card reveal delay-3">
                <span class="policy-number-bg">03</span>
                <div class="policy-card-header">
                    <div class="policy-icon-wrap">
                        <i class="bi bi-shield-lock"></i>
                    </div>
                    <h3>3. Bảo mật dữ liệu</h3>
                </div>
                <p>Chúng tôi đã thiết lập các biện pháp bảo mật phù hợp để ngăn chặn dữ liệu cá nhân của bạn bị mất, sử dụng hoặc truy cập trái phép. Mọi thông tin thanh toán đều được mã hóa theo tiêu chuẩn an toàn cao nhất.</p>
            </div>

            <%-- Mục 4 --%>
            <div class="policy-card reveal delay-4">
                <span class="policy-number-bg">04</span>
                <div class="policy-card-header">
                    <div class="policy-icon-wrap">
                        <i class="bi bi-person-check"></i>
                    </div>
                    <h3>4. Quyền của bạn</h3>
                </div>
                <p>Bạn có quyền yêu cầu truy cập, sửa đổi hoặc xóa dữ liệu cá nhân mà chúng tôi đang nắm giữ. Nếu bạn có bất kỳ câu hỏi nào, vui lòng liên hệ với chúng tôi qua email: <strong class="text-dark">technomous.coop@gmail.com</strong></p>
            </div>

            <%-- Contact CTA --%>
            <div class="contact-panel reveal delay-4">
                <div>
                    <h5>Bạn có câu hỏi về dữ liệu cá nhân?</h5>
                    <p>Đội ngũ Technomous luôn sẵn sàng tiếp nhận và hỗ trợ bạn.</p>
                </div>
                <a href="mailto:technomous.coop@gmail.com" class="btn-pill-light">
                    <i class="bi bi-envelope-fill"></i> technomous.coop@gmail.com
                </a>
            </div>

        </div>
    </section>

    <jsp:include page="layout/footer.jsp" />
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>