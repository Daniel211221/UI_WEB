<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản trị - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body { background-color: #f8f9fa; margin: 0; }

        /* Đảm bảo nội dung chính luôn cách lề trái một khoảng bằng Sidebar */
        .main-content {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
        }

        .stat-card {
            border-radius: 10px;
            color: white;
            padding: 25px;
            position: relative;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
            border: none;
        }

        .stat-card i {
            position: absolute;
            right: 15px;
            bottom: 10px;
            font-size: 3rem;
            opacity: 0.2;
        }

        .user-header {
            background: white;
            padding: 15px 30px;
            margin: -30px -30px 30px -30px; /* Tràn viền header */
            border-bottom: 1px solid #dee2e6;
        }

        /* CSS cho nút Xuất Excel */
        .btn-excel {
            background-color: #107c41;
            color: white;
            border: none;
            border-radius: 8px; /* Bo góc  */
            transition: all 0.3s ease; /* Hiệu ứng chuyển động */
            padding: 8px 16px;
        }

        .btn-excel:hover {
            background-color: #0c5e31; /* Đậm hơn khi di chuột */
            color: white;
            transform: translateY(-2px); /* Hiệu ứng nảy lên */
            box-shadow: 0 6px 12px rgba(16, 124, 65, 0.3) !important; /* Đổ bóng xịn xò */
        }
    </style>
</head>
<body>

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-content">

        <%-- HEADER --%>
        <div class="user-header d-flex justify-content-between align-items-center shadow-sm">

            <div class="d-flex align-items-center">
                <h4 class="m-0 fw-bold text-secondary me-4">Bảng điều khiển (Dashboard)</h4>

                <a href="admin-export" class="btn btn-excel btn-sm fw-bold shadow-sm d-flex align-items-center">
                    <i class="bi bi-file-earmark-excel-fill fs-5 me-2"></i> Xuất File Excel
                </a>
            </div>

            <div class="d-flex align-items-center">
                <span class="me-3 fw-semibold">Xin chào, admin (Admin)</span>
                <div class="bg-primary text-white rounded-circle d-flex align-items-center justify-content-center shadow-sm" style="width: 40px; height: 40px;">AD</div>
            </div>

        </div>

        <div class="row g-4 mb-4">
            <div class="col-md-3">
                <div class="stat-card bg-primary">
                    <p class="mb-1 opacity-75">Doanh thu tháng</p>
                    <h3 class="fw-bold m-0"><fmt:formatNumber value="${totalRevenue}" pattern="#,###"/>đ</h3>
                    <i class="bi bi-currency-dollar"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-success">
                    <p class="mb-1 opacity-75">Đơn hàng mới</p>
                    <h3 class="fw-bold m-0">${newOrders}</h3>
                    <i class="bi bi-bag-check"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-warning text-dark">
                    <p class="mb-1 opacity-75">Tổng sản phẩm</p>
                    <h3 class="fw-bold m-0">${totalProducts}</h3>
                    <i class="bi bi-box"></i>
                </div>
            </div>
            <div class="col-md-3">
                <div class="stat-card bg-danger">
                    <p class="mb-1 opacity-75">Khách hàng</p>
                    <h3 class="fw-bold m-0">${totalUsers}</h3>
                    <i class="bi bi-people"></i>
                </div>
            </div>
        </div>

        <%-- KHU VỰC BIỂU ĐỒ DOANH THU --%>
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3">
                <h5 class="m-0 fw-bold"><i class="bi bi-bar-chart-line-fill me-2 text-primary"></i>Biểu đồ doanh thu năm nay</h5>
            </div>
            <div class="card-body p-4">
                <canvas id="revenueChart" height="80"></canvas>
            </div>
        </div>
    </div> <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <script>
        // Lấy dữ liệu chuỗi từ Servlet và đưa vào mảng Javascript
        const rawData = [${chartData}];

        // Khởi tạo và vẽ biểu đồ
        const ctx = document.getElementById('revenueChart').getContext('2d');
        new Chart(ctx, {
            type: 'line', // Kiểu biểu đồ dạng cột thì dùng bar, đường thì dùng line
            data: {
                labels: ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
                    'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'],
                datasets: [{
                    label: 'Doanh thu (VNĐ)',
                    data: rawData,
                    backgroundColor: 'rgba(13, 110, 253, 0.7)', // Màu cột
                    borderColor: 'rgba(13, 110, 253, 1)',       // Màu viền cột
                    borderWidth: 1,
                    borderRadius: 4
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { display: false }, // Ẩn label
                    tooltip: {
                        callbacks: {
                            // Format lại số tiền trong ô tooltip khi di chuột vào cột
                            label: function(context) {
                                let value = context.raw || 0;
                                return value.toLocaleString('vi-VN') + ' đ';
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: {
                            // Format số tiền ở trục Y bên trái
                            callback: function(value) {
                                if(value >= 1000000) return (value / 1000000) + ' Triệu';
                                if(value >= 1000) return (value / 1000) + 'k';
                                return value;
                            }
                        }
                    }
                }
            }
        });
    </script>
</body>
</html>