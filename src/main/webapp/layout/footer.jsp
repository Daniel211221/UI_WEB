<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
    body, .custom-footer, .custom-footer input, .custom-footer button, .custom-footer .modal {
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif !important;
    }

    /* ===== CSS CHO FOOTER NIKE STYLE (ĐEN TUYỀN) ===== */
    .custom-footer {
        background-color: #111111 !important;
        color: #7e7e7e !important;
        padding-top: 50px;
        margin-top: 50px;
        border-top: none !important;
    }

    .custom-footer h5 {
        color: #ffffff !important;
        font-weight: 500;
        margin-bottom: 25px;
        text-transform: uppercase;
        font-size: 13px;
        letter-spacing: 0.5px;
    }

    .custom-footer a {
        display: flex; align-items: center; color: #7e7e7e !important; text-decoration: none; margin-bottom: 12px; transition: color 0.3s ease;
    }
    .custom-footer a:hover {
        color: #ffffff !important;
        transform: none !important;
        text-shadow: none !important;
    }

    .custom-footer .contact-info p, .custom-footer .contact-info i {
        color: #7e7e7e !important; margin-bottom: 12px; transition: color 0.3s ease;
    }
    .custom-footer .contact-info p:hover { color: #ffffff !important; cursor: default; }
    .custom-footer .contact-info i { font-size: 1.1rem; width: 25px; }

    .custom-footer .social-icon { font-size: 1.2rem; margin-right: 10px; color: #7e7e7e !important; }
    .custom-footer a:hover .social-icon { color: #ffffff !important; transform: none; filter: none; }

    /* ===== DÒNG BẢN QUYỀN ===== */
    .footer-copyright {
        background-color: #111111 !important;
        padding: 25px 0; margin-top: 30px;
        border-top: 1px solid #333333 !important;
    }
    .footer-copyright p { margin-bottom: 0; font-size: 12px; color: #7e7e7e !important; }
    .footer-copyright .brand-name { color: #ffffff !important; font-weight: bold; text-transform: uppercase; }

    /* ===== BONG BÓNG CHAT ===== */
    .fab-wrapper-right {
        position: fixed; top: 85%; right: 20px; transform: translateY(-50%); z-index: 9999; display: flex; flex-direction: row-reverse; align-items: center;
    }
    .fab-main-right {
        width: 50px; height: 50px; background: #111111; /* Đổi nút chính thành màu đen */
        border-radius: 50%; display: flex; align-items: center; justify-content: center;
        color: white; font-size: 20px; box-shadow: 0 4px 15px rgba(0,0,0,0.3); cursor: pointer; transition: all 0.3s ease; z-index: 10;
    }
    .fab-wrapper-right:hover .fab-main-right { transform: rotate(360deg); background: #333333; }

    .fab-options-right { display: flex; flex-direction: row-reverse; align-items: center; opacity: 0; visibility: hidden; transition: all 0.4s ease; transform: translateX(30px); }
    .fab-wrapper-right:hover .fab-options-right { opacity: 1; visibility: visible; transform: translateX(-10px); }
    .fab-item-right {
        width: 45px; height: 45px; border-radius: 50%; margin-right: 15px; display: flex; align-items: center; justify-content: center;
        color: white; font-size: 18px; box-shadow: 0 3px 10px rgba(0,0,0,0.2); transition: all 0.3s ease; text-decoration: none; background-color: #fff;
    }

    .fab-phone { background-color: #2ecc71 !important; color: #ffffff !important; position: relative; }
    .fab-messenger { background-color: #0084FF !important; position: relative; }
    .fab-zalo { background-color: #ffffff !important; border: 1px solid #e5e5e5; }

    .fab-item-right.fab-phone::after {
        content: "Hotline: 0912 216 427"; position: absolute; right: 55px; background-color: #111111; color: white;
        padding: 5px 15px; border-radius: 20px; font-size: 13px; font-weight: bold; white-space: nowrap;
        opacity: 0; visibility: hidden; transition: all 0.3s ease; pointer-events: none;
    }
    .fab-item-right.fab-phone:hover::after { opacity: 1; visibility: visible; transform: translateX(-10px); }
    .chat-label {
        position: absolute; top: 55px; left: 50%; transform: translateX(-50%) translateY(10px); background-color: #111111;
        padding: 6px 12px; border-radius: 8px; display: flex; flex-direction: column; align-items: center;
        opacity: 0; visibility: hidden; transition: all 0.3s ease; color: white; z-index: 100;
    }
    .fab-messenger:hover .chat-label { opacity: 1; visibility: visible; transform: translateX(-50%) translateY(0); }
    .chat-label .text-upper { font-weight: 500; font-size: 10px; text-transform: uppercase; white-space: nowrap; }
    .chat-label .text-red { font-weight: 700; font-size: 12px; text-transform: uppercase; white-space: nowrap; }
    .chat-label::after {
        content: ""; position: absolute; top: -6px; left: 50%; transform: translateX(-50%);
        border-left: 6px solid transparent; border-right: 6px solid transparent; border-bottom: 6px solid #111111;
    }
</style>

<footer class="custom-footer">
    <div class="container">
        <div class="row">
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Thông tin Technomous</h5>
                <div class="d-flex flex-column">
                    <a href="${pageContext.request.contextPath}/about">Về chúng tôi</a>
                    <a href="${pageContext.request.contextPath}/privacy_policy">Chính sách bảo mật</a>
                </div>
            </div>
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Hỗ trợ khách hàng</h5>
                <div class="d-flex flex-column">
                    <a href="${pageContext.request.contextPath}/shopping_guide">Hướng dẫn mua sắm</a>
                    <a href="${pageContext.request.contextPath}/installment_policy">Chính sách thanh toán</a>
                    <a href="${pageContext.request.contextPath}/repair_service">Dịch vụ bảo hành</a>
                </div>
            </div>
            <div class="col-lg-3 col-md-6 mb-2">
                <h5>Theo dõi chúng tôi</h5>
                <div class="d-flex flex-column">
                    <a href="https://www.facebook.com/profile.php?id=61570753198558" target="_blank"><i class="bi bi-facebook social-icon"></i> Facebook</a>
                    <a href="https://www.instagram.com/technomous.coop/" target="_blank"><i class="bi bi-instagram social-icon"></i> Instagram</a>
                    <a href="#" data-bs-toggle="modal" data-bs-target="#zaloQrModal" class="d-flex align-items-center">
                        <img src="https://upload.wikimedia.org/wikipedia/commons/9/91/Icon_of_Zalo.svg" alt="Zalo" style="width: 18px; height: 18px; margin-right: 10px; filter: grayscale(100%); opacity: 0.7;"> Zalo (Quét QR)
                    </a>
                </div>
            </div>
            <div class="col-lg-3 col-md-6 mb-2 contact-info">
                <h5>Liên hệ</h5>
                <p><i class="bi bi-envelope-fill"></i> technomous.coop@gmail.com</p>
                <p><i class="bi bi-telephone-fill"></i> 0912 216 427</p>
                <p><i class="bi bi-geo-alt-fill"></i> Ninh Kiều, Cần Thơ</p>
            </div>
        </div>
    </div>
    <div class="footer-copyright">
        <div class="container">
            <div class="row">
                <div class="col-12 text-center">
                    <p>&copy; 2026 <span class="brand-name">Technomous</span>. Mọi quyền được bảo lưu. <span class="d-none d-md-inline mx-2" style="color: #444;">|</span> <span>Thiết kế bởi Đội ngũ Technomous</span></p>
                </div>
            </div>
        </div>
    </div>

    <%-- MODAL HIỂN THỊ MÃ QR ZALO --%>
    <div class="modal fade" id="zaloQrModal" tabindex="-1" aria-labelledby="zaloQrModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content border-0 rounded-4">
                <div class="modal-header bg-dark text-white py-3 border-0">
                    <h6 class="modal-title d-flex align-items-center fw-bold mb-0"><i class="bi bi-qr-code-scan me-2"></i> Quét mã Zalo</h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center p-4 bg-white text-dark">
                    <img src="${pageContext.request.contextPath}/images/zalo_qr/zalo_qr.png" alt="Zalo QR Code" class="img-fluid rounded shadow-sm mb-3" style="max-width: 180px;">
                    <p class="mb-0 fw-bold">Hotline: 0912 216 427</p>
                </div>
            </div>
        </div>
    </div>

    <div class="fab-wrapper-right">
        <div class="fab-main-right"><i class="bi bi-chat-dots-fill"></i></div>
        <div class="fab-options-right">
            <a href="#" data-bs-toggle="modal" data-bs-target="#zaloQrModal" class="fab-item-right fab-zalo"><img src="https://upload.wikimedia.org/wikipedia/commons/9/91/Icon_of_Zalo.svg" style="width: 25px;"></a>
            <a href="https://m.me/1098975919963414" target="_blank" class="fab-item-right fab-messenger">
                <i class="bi bi-messenger"></i>
                <div class="chat-label"><span class="text-upper">Chat với</span><span class="text-red">Tư vấn viên</span></div>
            </a>
            <a href="tel:0912216427" class="fab-item-right fab-phone"><i class="bi bi-telephone-fill"></i></a>
        </div>
    </div>
</footer>

<script>
(function () {
    function createEventId() {
        if (window.crypto && typeof window.crypto.randomUUID === 'function') return window.crypto.randomUUID();
        return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function (c) {
            const r = Math.random() * 16 | 0;
            return (c === 'x' ? r : (r & 0x3 | 0x8)).toString(16);
        });
    }

    // Each intentional cart +/- click gets its own key; a browser/request retry reuses the URL.
    document.addEventListener('click', function (event) {
        const link = event.target && event.target.closest ? event.target.closest('a[href]') : null;
        if (!link) return;
        let url;
        try { url = new URL(link.href, window.location.href); } catch (ignore) { return; }
        if (!/\/process-cart$/.test(url.pathname)) return;
        url.searchParams.set('behavior_event_id', createEventId());
        link.href = url.toString();
    }, true);

    // The initial cart -> checkout POST records CHECKOUT_START. The final confirmation
    // uses the committed order ID as the PURCHASE idempotency key on the server.
    document.addEventListener('submit', function (event) {
        const form = event.target;
        if (!(form instanceof HTMLFormElement)) return;
        let url;
        try { url = new URL(form.action || window.location.href, window.location.href); } catch (ignore) { return; }
        if (!/\/checkout$/.test(url.pathname)) return;
        let field = form.querySelector('input[name="behavior_event_id"]');
        if (!field) {
            field = document.createElement('input');
            field.type = 'hidden';
            field.name = 'behavior_event_id';
            form.appendChild(field);
        }
        if (!field.value) field.value = createEventId();
    }, true);
})();
</script>