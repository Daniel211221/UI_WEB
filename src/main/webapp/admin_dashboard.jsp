<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản trị - Technomous</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-body: #f5f5f7;
            --bg-surface: #ffffff;
            --bg-subtle: #f7f7f7;
            --ink-primary: #111111;
            --ink-secondary: #6e6e73;
            --ink-muted: #8e8e93;
            --border-subtle: #e5e5e7;
            --radius-card: 20px;
            --radius-pill: 999px;
        }

        body {
            background-color: var(--bg-body);
            color: var(--ink-primary);
            font-family: 'Helvetica Neue', 'Inter', -apple-system, BlinkMacSystemFont, Arial, sans-serif;
            margin: 0;
            -webkit-font-smoothing: antialiased;
        }

        .main-content {
            margin-left: 250px;
            padding: 32px;
            min-height: 100vh;
        }

        @media (max-width: 992px) {
            .main-content {
                margin-left: 0;
                padding: 20px 16px;
            }
        }

        /* --- TOP HEADER --- */
        .user-header {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 18px 28px;
            margin-bottom: 28px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
        }

        .brand-eyebrow {
            display: block;
            font-size: 0.65rem;
            font-weight: 700;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            margin-bottom: 2px;
        }

        .page-title {
            font-size: 1.4rem;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: var(--ink-primary);
            margin: 0;
        }

        .btn-excel {
            background-color: var(--ink-primary);
            color: #ffffff;
            border: 1px solid var(--ink-primary);
            border-radius: var(--radius-pill);
            padding: 9px 20px;
            font-size: 0.85rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: all 0.25s ease;
        }

        .btn-excel:hover {
            background-color: #107c41;
            border-color: #107c41;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(16, 124, 65, 0.22);
        }

        .admin-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--ink-primary);
            color: #ffffff;
            font-size: 0.82rem;
            font-weight: 700;
            letter-spacing: 0.04em;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }

        /* --- KPI STAT CARDS --- */
        .stat-card {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            padding: 24px 26px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.02);
            transition: all 0.25s ease;
            height: 100%;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 28px rgba(0, 0, 0, 0.06);
            border-color: #d1d1d6;
        }

        .stat-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }

        .stat-label {
            font-size: 0.78rem;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            color: var(--ink-secondary);
            margin: 0;
        }

        .stat-icon-wrap {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background: var(--bg-subtle);
            border: 1px solid var(--border-subtle);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: var(--ink-primary);
            font-size: 1.05rem;
        }

        .stat-value {
            font-size: 1.75rem;
            font-weight: 800;
            letter-spacing: -0.03em;
            color: var(--ink-primary);
            margin: 0;
            line-height: 1.1;
        }

        /* Featured dark KPI card for Revenue */
        .stat-card-dark {
            background: var(--ink-primary);
            border-color: var(--ink-primary);
        }

        .stat-card-dark .stat-label {
            color: rgba(255, 255, 255, 0.65);
        }

        .stat-card-dark .stat-value {
            color: #ffffff;
        }

        .stat-card-dark .stat-icon-wrap {
            background: rgba(255, 255, 255, 0.12);
            border-color: rgba(255, 255, 255, 0.16);
            color: #ffffff;
        }

        /* --- CHART CARD --- */
        .chart-card {
            background: var(--bg-surface);
            border: 1px solid var(--border-subtle);
            border-radius: var(--radius-card);
            box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
            overflow: hidden;
        }

        .chart-card-header {
            padding: 22px 28px;
            border-bottom: 1px solid var(--border-subtle);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 14px;
        }

        .chart-title {
            font-size: 1.08rem;
            font-weight: 700;
            letter-spacing: -0.01em;
            color: var(--ink-primary);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .chart-select {
            border-radius: var(--radius-pill);
            border: 1px solid var(--border-subtle);
            background-color: var(--bg-subtle);
            color: var(--ink-primary);
            font-size: 0.85rem;
            font-weight: 600;
            padding: 8px 34px 8px 16px;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .chart-select:focus {
            background-color: var(--bg-surface);
            border-color: var(--ink-primary);
            box-shadow: 0 0 0 3px rgba(17, 17, 17, 0.08);
        }

        .chart-card-body {
            padding: 28px;
        }
    </style>
</head>
<body>

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="dashboard" />
    </jsp:include>

    <div class="main-content">

        <%-- HEADER --%>
        <div class="user-header">
            <div class="d-flex align-items-center flex-wrap gap-3">
                <div>
                    <span class="brand-eyebrow">Technomous Admin</span>
                    <h4 class="page-title">Bảng điều khiển</h4>
                </div>
                <a href="admin-export" class="btn-excel">
                    <i class="bi bi-file-earmark-excel-fill"></i> Xuất File Excel
                </a>
            </div>

            <div class="d-flex align-items-center gap-3">
                <div class="text-end d-none d-sm-block">
                    <div class="fw-bold" style="font-size: 0.9rem; line-height: 1.2;">admin</div>
                    <small class="text-muted" style="font-size: 0.76rem;">Quản trị viên</small>
                </div>
                <div class="admin-avatar">AD</div>
            </div>
        </div>

        <%-- 4 KPI STAT CARDS --%>
        <div class="row g-4 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="stat-card stat-card-dark">
                    <div class="stat-top">
                        <p class="stat-label">Doanh thu tháng</p>
                        <span class="stat-icon-wrap"><i class="bi bi-currency-dollar"></i></span>
                    </div>
                    <h3 class="stat-value"><fmt:formatNumber value="${totalRevenue}" pattern="#,###"/>đ</h3>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div class="stat-top">
                        <p class="stat-label">Đơn hàng mới</p>
                        <span class="stat-icon-wrap"><i class="bi bi-bag-check"></i></span>
                    </div>
                    <h3 class="stat-value">${newOrders}</h3>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div class="stat-top">
                        <p class="stat-label">Tổng sản phẩm</p>
                        <span class="stat-icon-wrap"><i class="bi bi-box"></i></span>
                    </div>
                    <h3 class="stat-value">${totalProducts}</h3>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div class="stat-top">
                        <p class="stat-label">Khách hàng</p>
                        <span class="stat-icon-wrap"><i class="bi bi-people"></i></span>
                    </div>
                    <h3 class="stat-value">${totalUsers}</h3>
                </div>
            </div>
        </div>

        <%-- KHU VỰC BIỂU ĐỒ DOANH THU --%>
        <div class="chart-card mb-4">
            <div class="chart-card-header">
                <h5 class="chart-title">
                    <i class="bi bi-bar-chart-line"></i>
                    Biểu đồ doanh thu ${viewType == 'daily' ? 'các ngày trong tháng này' : 'các tháng trong năm nay'}
                </h5>

                <%-- Dropdown chọn chế độ --%>
                <form action="admin" method="GET" class="m-0">
                    <select name="viewType" class="form-select chart-select shadow-none" onchange="this.form.submit()">
                        <option value="monthly" ${viewType != 'daily' ? 'selected' : ''}>Xem theo tháng (Năm nay)</option>
                        <option value="daily" ${viewType == 'daily' ? 'selected' : ''}>Xem theo ngày (Tháng này)</option>
                    </select>
                </form>
            </div>
            <div class="chart-card-body">
                <canvas id="revenueChart" height="80"></canvas>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <script>
        // Lấy dữ liệu chuỗi từ Servlet
        const rawData = [${chartData}];
        const viewType = "${viewType}";
        let chartLabels = [];

        // Logic tạo nhãn (Labels) dưới chân biểu đồ
        if (viewType === 'daily') {
            for (let i = 1; i <= rawData.length; i++) {
                chartLabels.push("Ngày " + i);
            }
        } else {
            chartLabels = ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
                           'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'];
        }

        // Vẽ biểu đồ với tông màu Đen/Xám tối giản
        const ctx = document.getElementById('revenueChart').getContext('2d');
        new Chart(ctx, {
            type: viewType === 'daily' ? 'bar' : 'line',
            data: {
                labels: chartLabels,
                datasets: [{
                    label: 'Doanh thu (VNĐ)',
                    data: rawData,
                    backgroundColor: viewType === 'daily' ? '#111111' : 'rgba(17, 17, 17, 0.08)',
                    borderColor: '#111111',
                    borderWidth: 2,
                    borderRadius: viewType === 'daily' ? 6 : 0,
                    pointBackgroundColor: '#111111',
                    pointBorderColor: '#ffffff',
                    pointBorderWidth: 2,
                    pointRadius: 4,
                    fill: true,
                    tension: 0.35
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        backgroundColor: '#111111',
                        titleFont: { weight: '600' },
                        padding: 10,
                        cornerRadius: 8,
                        callbacks: {
                            label: function(context) {
                                return (context.raw || 0).toLocaleString('vi-VN') + ' đ';
                            }
                        }
                    }
                },
                scales: {
                    x: {
                        grid: { display: false },
                        ticks: { color: '#6e6e73', font: { size: 12 } }
                    },
                    y: {
                        beginAtZero: true,
                        grid: { color: '#f0f0f2' },
                        border: { display: false },
                        ticks: {
                            color: '#6e6e73',
                            font: { size: 12 },
                            callback: function(value) {
                                if(value >= 1000000) return (value / 1000000) + ' Tr';
                                if(value >= 1000) return (value / 1000) + ' k';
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