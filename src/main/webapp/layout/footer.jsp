<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
    body, .custom-footer, .custom-footer input, .custom-footer button, .custom-footer .modal {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif !important;
    }

    /* ===== CSS CHO FOOTER SÁNG ===== */
    .custom-footer {
        background-color: #ffffff; /* Nền trắng mặc định */
        color: #4a4a4a;            /* Màu chữ nội dung */
        padding-top: 50px;
        margin-top: 50px;
        border-top: 3px solid #007bff; /* Đường ngăn cách */
    }

    .custom-footer h5 {
        color: #333333;
        font-weight: 600;
        margin-bottom: 25px;
        text-transform: uppercase;
        font-size: 14px;
        letter-spacing: 1px;
    }

    .custom-footer a {
        display: flex;
        align-items: center;
        color: #4a4a4a;
        text-decoration: none;
        margin-bottom: 12px;
        transition: all 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94);
    }

    .custom-footer a:hover {
        color: #0d6efd !important;
        transform: translateY(-3px) translateX(5px);
        text-shadow: 0 4px 8px rgba(13, 110, 253, 0.15);
    }

    .custom-footer .contact-info p {
        color: #4a4a4a;
        margin-bottom: 12px;
        display: flex;
        align-items: center;
        transition: all 0.3s ease;
    }

    .custom-footer .contact-info p:hover {
        color: #333333;
        transform: translateY(-3px);
        cursor: default;
    }

    .custom-footer .contact-info i {
        color: #0d6efd;
        font-size: 1.1rem;
        width: 25px;
    }

    .custom-footer .social-icon {
        font-size: 1.2rem;
        margin-right: 10px;
        transition: all 0.3s ease;
    }

    .custom-footer a:hover .social-icon {
        transform: scale(1.2);
        filter: drop-shadow(0 2px 4px rgba(0,0,0,0.1));
    }

    /* ===== DÒNG BẢN QUYỀN ===== */
    .footer-copyright {
        background-color: #f8f9fa;
        padding: 25px 0;
        margin-top: 30px;
        border-top: 1px solid #eeeeee;
    }

    .footer-copyright p {
        margin-bottom: 0;
        font-size: 13px;
        color: #6c757d !important;
        letter-spacing: 0.5px;
    }

    /* Làm nổi tên thương hiệu */
    .footer-copyright .brand-name {
        color: #0d6efd;
        font-weight: bold;
        text-transform: uppercase;
    }

    /* ===== CSS CHO BONG BÓNG CHAT ===== */
    .fab-wrapper-right {
        position: fixed;
        top: 85%;
        right: 20px;
        transform: translateY(-50%);
        z-index: 9999;
        display: flex;
        flex-direction: row-reverse;
        align-items: center;
    }

    .fab-main-right {
        width: 50px;
        height: 50px;
        background: #007bff;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 20px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        cursor: pointer;
        transition: all 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        z-index: 10;
    }

    .fab-wrapper-right:hover .fab-main-right {
        transform: rotate(360deg);
        background: #0056b3;
    }

    .fab-options-right {
        display: flex;
        flex-direction: row-reverse;
        align-items: center;
        opacity: 0;
        visibility: hidden;
        transition: all 0.4s ease;
        transform: translateX(30px);
    }

    .fab-wrapper-right:hover .fab-options-right {
        opacity: 1;
        visibility: visible;
        transform: translateX(-10px);
    }

    .fab-item-right {
        width: 45px;
        height: 45px;
        border-radius: 50%;
        margin-right: 15px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 18px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.15);
        transition: all 0.3s ease;
        text-decoration: none;
        background-color: #fff;
    }

    .fab-phone {
        background-color: #2ecc71 !important;
        color: #ffffff !important;
        text-shadow: 0 1px 2px rgba(0,0,0,0.2);
    }

    .fab-chat {
        background-color: #ff9f43 !important;
        color: #ffffff !important;
        text-shadow: 0 1px 2px rgba(0,0,0,0.2);
    }

    .fab-zalo {
        background-color: #ffffff !important;
        border: 1px solid #0084FF;
    }

    .fab-item-right i {
        font-size: 22px;
        -webkit-text-stroke: 0.5px rgba(255,255,255,0.1);
    }

    @keyframes pulse-blue {
            0% { box-shadow: 0 0 0 0 rgba(0, 123, 255, 0.5); }
            70% { box-shadow: 0 0 0 15px rgba(0, 123, 255, 0); }
            100% { box-shadow: 0 0 0 0 rgba(0, 123, 255, 0); }
    }
    .fab-main-right {
        animation: pulse-blue 2s infinite;
    }

    .fab-item-right.fab-phone {
        position: relative;
    }

    .fab-item-right.fab-phone::after {
        content: "Hotline: 0912 216 427";
        position: absolute;
        right: 55px;
        background-color: #2ecc71;
        color: white;
        padding: 5px 15px;
        border-radius: 20px;
        font-size: 13px;
        font-weight: bold;
        white-space: nowrap;
        opacity: 0;
        visibility: hidden;
        transition: all 0.3s ease;
        box-shadow: 0 4px 10px rgba(0,0,0,0.15);
        pointer-events: none;
        font-family: 'Inter', sans-serif;
    }

    .fab-item-right.fab-phone:hover::after {
        opacity: 1;
        visibility: visible;
        transform: translateX(-10px);
    }

    @keyframes shake {
        0% { transform: rotate(0deg); }
        10% { transform: rotate(-10deg); }
        20% { transform: rotate(10deg); }
        30% { transform: rotate(-10deg); }
        40% { transform: rotate(10deg); }
        50% { transform: rotate(0deg); }
        100% { transform: rotate(0deg); }
    }

    .fab-phone i {
        animation: shake 2s infinite;
    }

    .fab-messenger {
        background-color: #0084FF !important;
        position: relative;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    .fab-messenger i {
        color: #ffffff !important;
        font-size: 24px !important;
        filter: drop-shadow(0 0 2px rgba(0,0,0,0.2));
    }

    .chat-label {
        position: absolute;
        top: 55px;
        left: 50%;
        transform: translateX(-50%) translateY(10px);
        background-color: white;
        padding: 6px 12px;
        border-radius: 8px;
        display: flex;
        flex-direction: column;
        align-items: center;
        box-shadow: 0 5px 15px rgba(0,0,0,0.15);
        opacity: 0;
        visibility: hidden;
        transition: all 0.3s ease;
        border: 1px solid #ddd;
        line-height: 1.2;
        z-index: 100;
    }

    .fab-messenger:hover .chat-label {
        opacity: 1;
        visibility: visible;
        transform: translateX(-50%) translateY(0);
    }

    .chat-label .text-upper {
        color: #333;
        font-weight: 700;
        font-size: 10px;
        text-transform: uppercase;
        white-space: nowrap;
    }

    .chat-label .text-red {
        color: #ff0000;
        font-weight: 700;
        font-size: 12px;
        text-transform: uppercase;
        white-space: nowrap;
    }

    .chat-label::after {
        content: "";
        position: absolute;
        top: -6px;
        left: 50%;
        transform: translateX(-50%);
        border-left: 6px solid transparent;
        border-right: 6px solid transparent;
        border-bottom: 6px solid white;
    }
</style>

<footer class="custom-footer">
    <div class="container">
        <div class="row">
            <%-- CỘT 1: Thông tin Technomous --%>
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Thông tin Technomous</h5>
                <div class="d-flex flex-column">
                    <a href="${pageContext.request.contextPath}/about">Về Technomous</a>
                    <a href="${pageContext.request.contextPath}/privacy_policy">Chính sách bảo mật</a>
                </div>
            </div>

            <%-- CỘT 2: Hỗ trợ khách hàng --%>
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Hỗ trợ khách hàng</h5>
                <div class="d-flex flex-column">
                    <a href="${pageContext.request.contextPath}/shopping_guide">Hướng dẫn mua online</a>
                    <a href="${pageContext.request.contextPath}/installment_policy">Chính sách trả góp</a>
                    <a href="${pageContext.request.contextPath}/repair_service">Dịch vụ sửa chữa</a>
                </div>
            </div>

            <%-- CỘT 3: Cộng đồng Technomous --%>
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Cộng đồng Technomous</h5>
                <div class="d-flex flex-column">
                    <a href="https://www.facebook.com/profile.php?id=61570753198558" target="_blank"><i class="bi bi-facebook social-icon text-primary"></i> Facebook</a>
                    <a href="https://www.instagram.com/technomous.coop/" target="_blank"><i class="bi bi-instagram social-icon text-danger"></i> Instagram</a>
                    <a href="#" data-bs-toggle="modal" data-bs-target="#zaloQrModal" class="d-flex align-items-center">
                        <img src="https://upload.wikimedia.org/wikipedia/commons/9/91/Icon_of_Zalo.svg"
                             alt="Zalo"
                             style="width: 20px; height: 20px; margin-right: 10px; object-fit: contain;">
                        Zalo (Quét QR)
                    </a>
                </div>
            </div>

            <%-- CỘT 4: Thông tin liên hệ --%>
            <div class="col-lg-3 col-md-6 mb-2 contact-info">
                <h5>Thông tin liên hệ</h5>
                <p><i class="bi bi-envelope-fill"></i> technomous.coop@gmail.com</p>
                <p><i class="bi bi-telephone-fill"></i> 0912 216 427</p>
                <p><i class="bi bi-geo-alt-fill"></i> Ninh Kiều, Cần Thơ</p>
            </div>
        </div>
    </div>

    <%-- DÒNG BẢN QUYỀN --%>
    <div class="footer-copyright">
        <div class="container">
            <div class="row">
                <div class="col-12 text-center">
                    <p>
                        &copy; 2026 <span class="brand-name">Technomous</span>.
                        Mọi quyền được bảo lưu.
                        <span class="d-none d-md-inline mx-2" style="color: #ddd;">|</span>
                        <span>Thiết kế bởi Đội ngũ Technomous</span>
                    </p>
                </div>
            </div>
        </div>
    </div>

    <%-- MODAL HIỂN THỊ MÃ QR ZALO --%>
    <div class="modal fade" id="zaloQrModal" tabindex="-1" aria-labelledby="zaloQrModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content border-0">
                <div class="modal-header bg-primary text-white py-2">
                    <h6 class="modal-title d-flex align-items-center fw-bold mb-0" id="zaloQrModalLabel">
                        <img src="https://upload.wikimedia.org/wikipedia/commons/9/91/Icon_of_Zalo.svg"
                             alt="Zalo"
                             style="width: 24px; height: 24px; margin-right: 8px;">
                        Kết bạn Zalo
                    </h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close" style="font-size: 0.8rem;"></button>
                </div>
                <div class="modal-body text-center p-4">
                    <p class="mb-3 text-muted" style="font-size: 0.9rem;">Quét mã QR bằng ứng dụng Zalo để được tư vấn nhanh nhất.</p>
                    <img src="${pageContext.request.contextPath}/images/zalo_qr/zalo_qr.png" alt="Zalo QR Code" class="img-fluid rounded shadow-sm" style="max-width: 180px;">
                    <p class="mt-3 mb-0 fw-bold text-dark">Hotline: 0912 216 427</p>
                </div>
            </div>
        </div>
    </div>

    <%-- Bong bóng chat liên hệ --%>
    <div class="fab-wrapper-right">
        <div class="fab-main-right">
            <i class="bi bi-chat-dots-fill"></i>
        </div>
        <div class="fab-options-right">
            <a href="#" data-bs-toggle="modal" data-bs-target="#zaloQrModal" class="fab-item-right fab-zalo">
                <img src="https://upload.wikimedia.org/wikipedia/commons/9/91/Icon_of_Zalo.svg" style="width: 25px;">
            </a>
            <a href="https://m.me/1098975919963414" target="_blank" class="fab-item-right fab-messenger">
                <i class="bi bi-messenger"></i>
                <div class="chat-label">
                    <span class="text-upper">Chat với</span>
                    <span class="text-red">Tư vấn viên</span>
                </div>
            </a>
            <a href="tel:0912216427" class="fab-item-right fab-phone">
                <i class="bi bi-telephone-fill"></i>
            </a>
        </div>
    </div>
</footer>