<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chính sách bảo mật - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; color: #444; }
        .policy-container {
            background: white;
            padding: 50px;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            margin-top: 40px;
            margin-bottom: 60px;
        }
        h1 { color: #212529; font-weight: 700; margin-bottom: 30px; border-bottom: 3px solid #0d6efd; display: inline-block; padding-bottom: 10px; }
        h3 { color: #0d6efd; font-weight: 600; margin-top: 30px; }
        .last-updated { font-style: italic; color: #888; margin-bottom: 40px; }
        p, li { line-height: 1.8; }
    </style>
</head>
<body>
    <jsp:include page="layout/header.jsp" />

    <div class="container">
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="policy-container">
                    <h1>Chính sách bảo mật</h1>
                    <p class="last-updated">Cập nhật lần cuối: Ngày 16 tháng 04 năm 2026</p>

                    <p>Chào mừng bạn đến với <strong>Technomous</strong>. Chúng tôi tôn trọng quyền riêng tư của bạn và cam kết bảo vệ dữ liệu cá nhân của bạn. Chính sách này sẽ cho bạn biết cách chúng tôi xử lý dữ liệu của bạn khi bạn truy cập trang web của chúng tôi.</p>

                    <h3>1. Thông tin chúng tôi thu thập</h3>
                    <p>Chúng tôi có thể thu thập, sử dụng và lưu trữ các loại dữ liệu cá nhân khác nhau về bạn bao gồm:</p>
                    <ul>
                        <li><strong>Dữ liệu định danh:</strong> Họ tên, tên người dùng.</li>
                        <li><strong>Dữ liệu liên hệ:</strong> Địa chỉ email, số điện thoại và địa chỉ giao hàng.</li>
                        <li><strong>Dữ liệu giao dịch:</strong> Chi tiết về các sản phẩm bạn đã mua từ chúng tôi.</li>
                    </ul>

                    <h3>2. Cách chúng tôi sử dụng thông tin</h3>
                    <p>Technomous sử dụng thông tin của bạn để:</p>
                    <ul>
                        <li>Xử lý đơn hàng và giao sản phẩm đến tận tay bạn.</li>
                        <li>Quản lý tài khoản và hỗ trợ kỹ thuật.</li>
                        <li>Gửi thông báo về các chương trình khuyến mãi (nếu bạn đồng ý).</li>
                    </ul>

                    <h3>3. Bảo mật dữ liệu</h3>
                    <p>Chúng tôi đã thiết lập các biện pháp bảo mật phù hợp để ngăn chặn dữ liệu cá nhân của bạn bị mất, sử dụng hoặc truy cập trái phép. Mọi thông tin thanh toán đều được mã hóa theo tiêu chuẩn an toàn cao nhất.</p>

                    <h3>4. Quyền của bạn</h3>
                    <p>Bạn có quyền yêu cầu truy cập, sửa đổi hoặc xóa dữ liệu cá nhân mà chúng tôi đang nắm giữ. Nếu bạn có bất kỳ câu hỏi nào, vui lòng liên hệ với chúng tôi qua email: <strong>technomous.coop@gmail.com</strong></p>
                </div>
            </div>
        </div>
    </div>

    <jsp:include page="layout/footer.jsp" />
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>