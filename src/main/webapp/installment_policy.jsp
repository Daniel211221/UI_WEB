<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chính sách trả góp - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; }

        .page-header {
            background: linear-gradient(135deg, #198754 0%, #20c997 100%); /* Màu xanh lá tạo cảm giác an tâm về tài chính */
            color: white;
            padding: 60px 0;
            text-align: center;
            margin-bottom: 50px;
        }

        .installment-card {
            background: #ffffff;
            border: none;
            border-radius: 12px;
            padding: 30px;
            height: 100%;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
            transition: all 0.3s ease;
        }

        .installment-card:hover {
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
        }

        .card-icon {
            font-size: 3rem;
            margin-bottom: 15px;
        }

        .feature-list {
            list-style-type: none;
            padding-left: 0;
        }

        .feature-list li {
            margin-bottom: 10px;
            padding-left: 30px;
            position: relative;
        }

        .feature-list li i {
            position: absolute;
            left: 0;
            top: 2px;
            color: #198754;
            font-size: 1.2rem;
        }
    </style>
</head>
<body>

    <jsp:include page="layout/header.jsp" />

    <%-- BANNER --%>
    <div class="page-header shadow-sm">
        <div class="container">
            <h1 class="display-5 fw-bold text-uppercase"><i class="bi bi-wallet2 me-2"></i>Chính sách trả góp</h1>
            <p class="lead mt-3">Sở hữu ngay siêu phẩm công nghệ - Thanh toán nhẹ nhàng mỗi tháng</p>
        </div>
    </div>

    <div class="container my-5">

        <%-- LỰA CHỌN TRẢ GÓP --%>
        <div class="row g-4 mb-5">
            <%-- Hình thức 1: Thẻ tín dụng --%>
            <div class="col-md-6">
                <div class="installment-card border-top border-4 border-primary">
                    <div class="text-center">
                        <i class="bi bi-credit-card-2-front text-primary card-icon"></i>
                        <h3 class="fw-bold mb-4">Trả góp 0% qua Thẻ tín dụng</h3>
                    </div>
                    <ul class="feature-list text-muted">
                        <li><i class="bi bi-check-circle-fill"></i><strong>Lãi suất:</strong> 0% trong suốt kỳ hạn.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Kỳ hạn linh hoạt:</strong> 3, 6, 9, 12 tháng.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Không cần trả trước:</strong> Quẹt thẻ 100% giá trị sản phẩm (nếu hạn mức đủ).</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Thủ tục:</strong> Không cần duyệt hồ sơ, làm online mất 5 phút.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Hỗ trợ:</strong> Hơn 25 ngân hàng (Vietcombank, Techcombank, VPBank, Sacombank...).</li>
                    </ul>
                </div>
            </div>

            <%-- Hình thức 2: Công ty tài chính --%>
            <div class="col-md-6">
                <div class="installment-card border-top border-4 border-warning">
                    <div class="text-center">
                        <i class="bi bi-file-earmark-person text-warning card-icon"></i>
                        <h3 class="fw-bold mb-4">Qua Công ty tài chính</h3>
                    </div>
                    <ul class="feature-list text-muted">
                        <li><i class="bi bi-check-circle-fill"></i><strong>Lãi suất:</strong> Ưu đãi từ 0% - 1.5% tùy sản phẩm.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Kỳ hạn:</strong> 6, 9, 12 tháng.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Mức trả trước:</strong> Chỉ từ 10% - 30% giá trị sản phẩm.</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Thủ tục:</strong> Chỉ cần CCCD gắn chip (Không cần chứng minh thu nhập).</li>
                        <li><i class="bi bi-check-circle-fill"></i><strong>Hỗ trợ:</strong> Home Credit, HD Saison, Mcredit.</li>
                    </ul>
                </div>
            </div>
        </div>

        <%-- ĐIỀU KIỆN & GIẤY TỜ (Dùng Accordion) --%>
        <div class="row justify-content-center">
            <div class="col-lg-10">
                <h3 class="fw-bold text-center mb-4 border-bottom pb-2">Câu hỏi thường gặp & Điều kiện</h3>

                <div class="accordion shadow-sm" id="accordionInstallment">
                    <div class="accordion-item">
                        <h2 class="accordion-header" id="headingOne">
                            <button class="accordion-button fw-bold" type="button" data-bs-toggle="collapse" data-bs-target="#collapseOne" aria-expanded="true" aria-controls="collapseOne">
                                1. Sinh viên có được hỗ trợ trả góp không?
                            </button>
                        </h2>
                        <div id="collapseOne" class="accordion-collapse collapse show" aria-labelledby="headingOne" data-bs-parent="#accordionInstallment">
                            <div class="accordion-body text-muted">
                                <strong>Có.</strong> Khách hàng là sinh viên từ 18 tuổi trở lên hoàn toàn có thể tham gia trả góp qua các công ty tài chính. Thủ tục chỉ cần CCCD gắn chip và Thẻ sinh viên. Mức trả trước tối thiểu thường là 30%.
                            </div>
                        </div>
                    </div>

                    <div class="accordion-item">
                        <h2 class="accordion-header" id="headingTwo">
                            <button class="accordion-button collapsed fw-bold" type="button" data-bs-toggle="collapse" data-bs-target="#collapseTwo" aria-expanded="false" aria-controls="collapseTwo">
                                2. Thẻ ATM thông thường có trả góp được không?
                            </button>
                        </h2>
                        <div id="collapseTwo" class="accordion-collapse collapse" aria-labelledby="headingTwo" data-bs-parent="#accordionInstallment">
                            <div class="accordion-body text-muted">
                                <strong>Không.</strong> Để áp dụng hình thức trả góp 0%, bạn bắt buộc phải có <strong>Thẻ tín dụng (Credit Card)</strong> mang thương hiệu Visa, Mastercard hoặc JCB. Thẻ ATM nội địa (Napas) hoặc thẻ ghi nợ (Debit Card) không áp dụng được hình thức này.
                            </div>
                        </div>
                    </div>

                    <div class="accordion-item">
                        <h2 class="accordion-header" id="headingThree">
                            <button class="accordion-button collapsed fw-bold" type="button" data-bs-toggle="collapse" data-bs-target="#collapseThree" aria-expanded="false" aria-controls="collapseThree">
                                3. Tôi có thể làm hồ sơ trả góp online không?
                            </button>
                        </h2>
                        <div id="collapseThree" class="accordion-collapse collapse" aria-labelledby="headingThree" data-bs-parent="#accordionInstallment">
                            <div class="accordion-body text-muted">
                                Đối với thẻ tín dụng, bạn có thể thanh toán và chuyển đổi trả góp 100% online ngay tại website. Đối với công ty tài chính, bạn có thể gửi hồ sơ online để xét duyệt trước, sau khi được duyệt, bạn chỉ cần mang CCCD gốc đến cửa hàng Technomous gần nhất (tại Cần Thơ) để đối chiếu và nhận máy.
                            </div>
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