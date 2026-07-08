<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<style>
    /* CSS cho Footer */
    .custom-footer {
        background-color: #212529; /* Màu nền tối */
        color: #adb5bd;
        padding-top: 50px;
        margin-top: 50px;
        border-top: 3px solid #0d6efd; /* Thêm đường kẻ xanh */
    }
    .custom-footer h5 {
        color: rgba(255, 255, 255, 0.7);
        font-weight: 600;
        margin-bottom: 25px;
        text-transform: uppercase;
        font-size: 13px;
        letter-spacing: 1px;
    }
    .custom-footer a {
            display: flex;
            align-items: center;
            color: #adb5bd;
            text-decoration: none;
            margin-bottom: 12px;
            transition: all 0.3s cubic-bezier(0.25, 0.46, 0.45, 0.94); /* Hiệu ứng mượt hơn */
    }
    .custom-footer a:hover {
            color: #ffffff !important;
            transform: translateY(-3px) translateX(5px); /* Nổi lên và nhích sang phải */
            text-shadow: 0 4px 8px rgba(13, 110, 253, 0.3);
    }
    .custom-footer a {
        display: flex; /* Sử dụng flex để icon và chữ luôn thẳng hàng */
        align-items: center;
        color: #adb5bd;
        text-decoration: none;
        margin-bottom: 12px;
        transition: all 0.3s ease;
    }
    .custom-footer .contact-info p {
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            transition: all 0.3s ease; /* Giúp hover chuyển động mượt hơn */
    }
    .custom-footer .contact-info p:hover {
            color: #ffffff;
            transform: translateY(-3px);
            cursor: default;
    }
    .custom-footer .contact-info i {
        color: #0d6efd;
        font-size: 1.1rem;
        width: 25px; /* Cố định độ rộng icon */
    }
    .custom-footer .social-icon {
        font-size: 1.2rem;
        margin-right: 10px;ư
        transition: all 0.3s ease;
    }
    .custom-footer a:hover .social-icon {
            transform: scale(1.2);
            filter: drop-shadow(0 0 5px rgba(255,255,255,0.2));
    }

    /* Dòng bản quyền */
        .footer-copyright {
            background-color: #111111; /* Đen sâu hơn để làm nổi bật chữ */
            padding: 25px 0;
            margin-top: 30px;
            border-top: 1px solid #333; /* Đường kẻ mảnh để tách biệt nhẹ nhàng */
        }

        .footer-copyright p {
            margin-bottom: 0;
            font-size: 13px;
            color: #cccccc !important; /* Xám sáng - Đảm bảo nhìn rõ 100% */
            letter-spacing: 0.5px;
        }

        /* Làm nổi tên thương hiệu */
        .footer-copyright .brand-name {
            color: #a6cfff;
            font-weight: bold;
            text-transform: uppercase;
        }

    /* CSS cho bong bóng chat */
    .fab-wrapper-right {
        position: fixed;
        top: 85%;
        right: 20px;
        transform: translateY(-50%); /* Căn giữa */
        z-index: 9999;
        display: flex;
        flex-direction: row-reverse; /* Bung nút con sang bên trái của nút chính */
        align-items: center;
    }

    /* Nút chính */
    .fab-main-right {
        width: 50px;
        height: 50px;
        background: #0d6efd;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 20px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.3);
        cursor: pointer;
        transition: all 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        z-index: 10;
    }

    /* Hiệu ứng xoay khi trỏ vào */
    .fab-wrapper-right:hover .fab-main-right {
        transform: rotate(360deg);
        background: #0056b3;
    }

    /* Vùng chứa các nút con */
    .fab-options-right {
        display: flex;
        flex-direction: row-reverse;
        align-items: center;
        opacity: 0;
        visibility: hidden;
        transition: all 0.4s ease;
        transform: translateX(30px); /* Nút con ẩn sau nút chính */
    }

    /* Hiện nút con */
    .fab-wrapper-right:hover .fab-options-right {
        opacity: 1;
        visibility: visible;
        transform: translateX(-10px); /* Nút con trượt sang trái */
    }

    /* Định dạng nút con */
    .fab-item-right {
        width: 45px;
        height: 45px;
        border-radius: 50%;
        margin-right: 15px; /* Khoảng cách giữa các nút con */
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 18px;
        box-shadow: 0 3px 10px rgba(0,0,0,0.2);
        transition: all 0.3s ease;
        text-decoration: none;
        background-color: #fff;
    }

    /* Màu sắc nút con */
    /* Nút gọi thoại */
    .fab-phone {
        background-color: #2ecc71 !important;
        color: #ffffff !important;
        text-shadow: 0 1px 2px rgba(0,0,0,0.2); /* Tạo độ nổi cho icon */
    }
    /* Nút chat trực tiếp */
    .fab-chat {
        background-color: #ff9f43 !important;
        color: #ffffff !important;
        text-shadow: 0 1px 2px rgba(0,0,0,0.2);
    }
    /* Nút Zalo */
    .fab-zalo {
        background-color: #ffffff !important;
        border: 1px solid #0084FF;
    }

    /* Hiệu chỉnh icon */
    .fab-item-right i {
        font-size: 22px;
        -webkit-text-stroke: 0.5px rgba(255,255,255,0.1); /* Làm nét icon */
    }

    /* Thêm hiệu ứng nhịp đập */
    @keyframes pulse-blue {
        0% { box-shadow: 0 0 0 0 rgba(13, 110, 253, 0.7); }
        70% { box-shadow: 0 0 0 15px rgba(13, 110, 253, 0); }
        100% { box-shadow: 0 0 0 0 rgba(13, 110, 253, 0); }
    }
    .fab-main-right {
        animation: pulse-blue 2s infinite;
    }

    /* Container cho nhãn số điện thoại */
    .fab-item-right.fab-phone {
        position: relative;
    }

    /* Tạo nhãn số điện thoại Pop-up */
    .fab-item-right.fab-phone::after {
        content: "Hotline: 0912 216 427"; /* Nội dung hiển thị */
        position: absolute;
        right: 55px; /* Đẩy sang bên trái của nút tròn */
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
    }

    /* Hiệu ứng hiện nhãn khi hover */
    .fab-item-right.fab-phone:hover::after {
        opacity: 1;
        visibility: visible;
        transform: translateX(-10px); /* Trượt nhẹ sang trái */
    }

    /* Hiệu ứng rung cho nút điện thoại */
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
        animation: shake 2s infinite; /* Icon điện thoại sẽ rung nhẹ mỗi 2 giây */
    }

    /* Nút Messenger */
    .fab-messenger {
        background-color: #0084FF !important; /* Xanh dương */
        position: relative;
        display: flex;
        align-items: center;
        justify-content: center;
    }

    /* Icon trắng sáng và nổi bật hơn */
    .fab-messenger i {
        color: #ffffff !important;
        font-size: 24px !important;
        filter: drop-shadow(0 0 2px rgba(0,0,0,0.2)); /* Tạo bóng đổ nhẹ để nổi icon */
    }

    /* Định dạng nhãn chữ hiện dưới nút */
    .chat-label {
        position: absolute;
        top: 55px; /* Đẩy xuống dưới nút tròn */
        left: 50%;
        transform: translateX(-50%) translateY(10px); /* Căn giữa theo nút và ẩn nấp */
        background-color: white;
        padding: 6px 12px;
        border-radius: 8px;
        display: flex;
        flex-direction: column;
        align-items: center; /* Căn chữ giữa nhãn */
        box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        opacity: 0;
        visibility: hidden;
        transition: all 0.3s ease;
        border: 1px solid #ddd;
        line-height: 1.2;
        z-index: 100;
    }

    /* Hiện nhãn khi hover vào nút Messenger */
    .fab-messenger:hover .chat-label {
        opacity: 1;
        visibility: visible;
        transform: translateX(-50%) translateY(0); /* Trượt nhẹ lên vị trí chuẩn */
    }

    /* Chữ CHAT VỚI */
    .chat-label .text-upper {
        color: #333;
        font-weight: 800;
        font-size: 10px;
        text-transform: uppercase;
        white-space: nowrap;
    }

    /* Chữ TƯ VẤN VIÊN màu đỏ */
    .chat-label .text-red {
        color: #ff0000;
        font-weight: 800;
        font-size: 12px;
        text-transform: uppercase;
        white-space: nowrap;
    }

    /* Mũi tên nhỏ trỏ vào nút */
    .chat-label::after {
        content: "";
        position: absolute;
        top: -6px; /* Nằm ở mép trên của nhãn */
        left: 50%;
        transform: translateX(-50%);
        border-left: 6px solid transparent;
        border-right: 6px solid transparent;
        border-bottom: 6px solid white; /* Mũi tên hướng lên */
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
                            <span class="d-none d-md-inline mx-2" style="color: #555;">|</span>
                            <span style="color: #aaa;">Thiết kế bởi Đội ngũ Technomous</span>
                        </p>
                    </div>
                </div>
            </div>
    </div>

    <%-- MODAL HIỂN THỊ MÃ QR ZALO --%>
    <div class="modal fade" id="zaloQrModal" tabindex="-1" aria-labelledby="zaloQrModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content border-0">

                <div class="modal-header bg-info text-white py-2">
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
                <i class="bi bi-messenger"></i> <div class="chat-label">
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