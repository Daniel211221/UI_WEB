<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Phân tích hành vi SVM - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <style>
        body { min-height: 100vh; background: #f8fafc; margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; color: #334155; }
        .main-content { margin-left: 250px; padding: 24px 28px; min-height: 100vh; }
        .metric-card { border: 1px solid #eaecf0; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,.03); background: #ffffff; transition: transform 0.15s ease, box-shadow 0.15s ease; }
        .metric-card:hover { transform: translateY(-1px); box-shadow: 0 4px 12px rgba(0,0,0,.06); }
        .metric-icon { width: 40px; height: 40px; border-radius: 10px; display: inline-flex; align-items: center; justify-content: center; }
        .panel { border: 1px solid #eaecf0; border-radius: 12px; box-shadow: 0 1px 3px rgba(0,0,0,.03); background: #ffffff; }
        .session-table td, .session-table th { vertical-align: middle; white-space: nowrap; font-size: 13px; }
        .session-table .customer { white-space: normal; min-width: 150px; font-weight: 500; }
        .sessions-table-viewport {
            max-height: min(65vh, 620px);
            overflow: auto;
            border: 1px solid #eaecf0;
            border-radius: 10px;
            background: #ffffff;
            scrollbar-width: thin;
            scrollbar-color: #cbd5e1 transparent;
        }
        .sessions-table-viewport::-webkit-scrollbar {
            width: 5px;
            height: 5px;
        }
        .sessions-table-viewport::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 9999px;
        }
        .sessions-table-viewport::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }
        /* CỐ ĐỊNH DUY NHẤT HÀNG 4 THẺ CHỈ SỐ KPI THEO YÊU CẦU */
        .sticky-kpi-wrapper {
            position: sticky;
            top: 0;
            z-index: 1020;
            background: #f8fafc;
            padding-top: 10px;
            padding-bottom: 12px;
            margin-bottom: 20px;
            border-bottom: 1px solid #e2e8f0;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.03);
        }

        /* KHÔNG CỐ ĐỊNH TIÊU ĐỀ BẢNG HAY PHẦN TỬ PHÍA DƯỚI (CUỘN TỰ NHIÊN DƯỚI THANH KPI) */
        .session-table thead th {
            background: #f8fafc;
            font-size: 12px;
            font-weight: 600;
            color: #475569;
            border-bottom: 2px solid #e2e8f0;
            padding: 10px 12px;
        }
        .session-filter-bar {
            flex-shrink: 0;
        }
        .session-filter-bar .input-group-text,
        .session-filter-bar .form-control,
        .session-filter-bar .form-select {
            border-color: #cbd5e1;
            font-size: 12.5px;
            box-shadow: 0 1px 2px rgba(0,0,0,0.03);
        }
        .session-filter-bar .form-control:focus,
        .session-filter-bar .form-select:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12);
        }
        @media (max-width: 768px) {
            .session-filter-bar {
                width: 100%;
                justify-content: flex-start;
                margin-top: 6px;
            }
            .session-filter-bar .session-search-box {
                flex: 1 1 auto;
                min-width: 0;
            }
            .session-filter-bar .form-select {
                width: 140px !important;
            }
        }
        .session-detail-modal .timeline::-webkit-scrollbar,
        .session-detail-modal .prediction-history::-webkit-scrollbar {
            width: 5px;
            height: 5px;
        }
        .session-detail-modal .timeline::-webkit-scrollbar-thumb,
        .session-detail-modal .prediction-history::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 9999px;
        }
        .session-detail-modal .timeline::-webkit-scrollbar-thumb:hover,
        .session-detail-modal .prediction-history::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }
        .session-table tbody td { padding: 9px 12px; border-bottom: 1px solid #f1f5f9; }
        .session-page-note { font-size: .82rem; color: #64748b; }
        .session-detail-modal .modal-dialog { max-width: min(1500px, calc(100vw - 2rem)); }
        .session-detail-modal .modal-body { background: #f8fafc; }
        .session-detail-modal .card { box-shadow: 0 2px 8px rgba(0,0,0,.04); border: 1px solid #eaecf0; border-radius: 12px; }
        .session-detail-modal .timeline { max-height: 65vh; overflow-y: auto; padding-right: 6px; }
        .session-detail-modal .prediction-history { max-height: 65vh; overflow-y: auto; padding-right: 6px; }
        body.modal-open { padding-right: 0 !important; }
        .badge-browsing { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; font-weight: 500; font-size: 11.5px; padding: 3px 8px; border-radius: 6px; white-space: nowrap; }
        .badge-cart { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; font-weight: 500; font-size: 11.5px; padding: 3px 8px; border-radius: 6px; white-space: nowrap; }
        .badge-purchase { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; font-weight: 500; font-size: 11.5px; padding: 3px 8px; border-radius: 6px; white-space: nowrap; }
        .badge-unknown { background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0; font-weight: 500; font-size: 11.5px; padding: 3px 8px; border-radius: 6px; white-space: nowrap; }
        .badge-source { font-family: SFMono-Regular, Consolas, Menlo, monospace; font-size: 10.5px; padding: 2px 7px; border-radius: 4px; font-weight: 600; display: inline-flex; align-items: center; white-space: nowrap; }
        .badge-source.python { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }
        .badge-source.jvm { background: #f8fafc; color: #64748b; border: 1px solid #e2e8f0; }
        .badge-source.fallback { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .timeline { position: relative; padding-left: 24px; }
        .timeline:before { content: ''; position: absolute; left: 8px; top: 8px; bottom: 8px; width: 2px; background: #e2e8f0; }
        .timeline-item { position: relative; padding: 0 0 16px 8px; }
        .timeline-item:before { content: ''; position: absolute; left: -21px; top: 6px; width: 10px; height: 10px; background: #2563eb; border-radius: 50%; box-shadow: 0 0 0 3px #dbeafe; }
        .feature-grid { display: grid; grid-template-columns: repeat(2, minmax(0,1fr)); gap: 10px; }
        .feature-chip { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 8px 12px; }
        .feature-chip .label { color: #64748b; font-size: .75rem; margin-bottom: 2px; }
        .feature-chip .value { color: #0f172a; font-weight: 600; font-size: .88rem; }
        .technical-details { margin-top: 10px; }
        .technical-details summary { cursor: pointer; color: #2563eb; font-size: .84rem; font-weight: 600; user-select: none; }
        .technical-box { background: #0f172a; color: #cbd5e1; border-radius: 8px; padding: 12px; margin-top: 8px; font-size: .76rem; overflow-wrap: anywhere; }
        .technical-row { display: grid; grid-template-columns: minmax(130px, .8fr) minmax(0, 2fr); gap: 10px; padding: 5px 0; border-bottom: 1px solid rgba(255,255,255,.08); }
        .technical-row:last-child { border-bottom: 0; }
        .technical-key { color: #93c5fd; }
        .raw-json { white-space: pre-wrap; word-break: break-word; color: #34d399; margin: 0; max-height: 160px; overflow: auto; }
        .model-pill { font-family: SFMono-Regular, Consolas, Menlo, monospace; font-size: .75rem; }
        @media (max-width: 992px) { .main-content { margin-left: 0; padding: 16px; } }
    </style>
</head>
<body>
<jsp:include page="/admin_layout/sidebar.jsp">
    <jsp:param name="active" value="behavior" />
</jsp:include>

<div class="main-content">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
        <div>
            <h4 class="fw-bold mb-1 text-dark">Phân tích hành vi khách hàng</h4>
            <p class="text-muted small mb-0">Hệ thống phân tích và dự đoán phiên người dùng bằng mô hình RBF SVM.</p>
        </div>
        <div class="d-flex align-items-center gap-2">
            <span class="text-muted small">Trạng thái:</span>
            <c:choose>
                <c:when test="${behaviorModelReady}">
                    <span class="badge bg-success-subtle text-success border border-success-subtle model-pill px-2.5 py-1">
                        <i class="bi bi-check-circle-fill me-1"></i>${behaviorModelVersion}
                    </span>
                </c:when>
                <c:otherwise>
                    <span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2.5 py-1">
                        <i class="bi bi-x-circle-fill me-1"></i>Mô hình chưa tải
                    </span>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <c:if test="${!behaviorSchemaReady}">
        <div class="alert alert-danger border-0 rounded-3 shadow-sm">
            <strong>Cấu trúc dữ liệu hành vi chưa sẵn sàng.</strong> Vui lòng kiểm tra các bảng
            CustomerBehaviorSession, CustomerBehaviorEvent và CustomerBehaviorPrediction trong cơ sở dữ liệu.
        </div>
    </c:if>

    <c:if test="${behaviorSchemaReady}">
        <%-- CỐ ĐỊNH DUY NHẤT 4 THẺ CHỈ SỐ KPI TINH GỌN KHI CUỘN TRANG --%>
        <div class="sticky-kpi-wrapper">
            <div class="row g-3 mb-0">
                <div class="col-md-6 col-xl-3">
                    <div class="card metric-card h-100">
                        <div class="card-body p-3.5">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="text-muted small fw-medium">Tổng phiên truy cập</div>
                                    <div class="fs-3 fw-bold text-dark mt-1">${summary.totalSessions}</div>
                                    <div class="text-muted" style="font-size: 11.5px;">Toàn bộ phiên ghi nhận</div>
                                </div>
                                <span class="metric-icon bg-primary-subtle text-primary"><i class="bi bi-collection"></i></span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-xl-3">
                    <div class="card metric-card h-100">
                        <div class="card-body p-3.5">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="text-muted small fw-medium">Lướt xem (Browsing)</div>
                                    <div class="fs-3 fw-bold text-primary mt-1">${summary.browsingPredictions}</div>
                                    <div class="text-muted" style="font-size: 11.5px;">
                                        <strong class="text-primary">${summary.totalSessions > 0 ? String.format("%.1f", (summary.browsingPredictions * 100.0) / summary.totalSessions) : 0}%</strong> tổng số phiên
                                    </div>
                                </div>
                                <span class="metric-icon bg-info-subtle text-info"><i class="bi bi-eye"></i></span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-xl-3">
                    <div class="card metric-card h-100">
                        <div class="card-body p-3.5">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="text-muted small fw-medium">Bỏ giỏ (Cart No Purchase)</div>
                                    <div class="fs-3 fw-bold text-warning mt-1">${summary.cartNoPurchasePredictions}</div>
                                    <div class="text-muted" style="font-size: 11.5px;">
                                        <strong class="text-warning">${summary.totalSessions > 0 ? String.format("%.1f", (summary.cartNoPurchasePredictions * 100.0) / summary.totalSessions) : 0}%</strong> tổng số phiên
                                    </div>
                                </div>
                                <span class="metric-icon bg-warning-subtle text-warning"><i class="bi bi-cart-x"></i></span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 col-xl-3">
                    <div class="card metric-card h-100">
                        <div class="card-body p-3.5">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <div class="text-muted small fw-medium">Xu hướng mua (Purchase)</div>
                                    <div class="fs-3 fw-bold text-success mt-1">${summary.purchasePredictions}</div>
                                    <div class="text-muted" style="font-size: 11.5px;">
                                        <strong class="text-success">${summary.totalSessions > 0 ? String.format("%.1f", (summary.purchasePredictions * 100.0) / summary.totalSessions) : 0}%</strong> tổng số phiên
                                    </div>
                                </div>
                                <span class="metric-icon bg-success-subtle text-success"><i class="bi bi-bag-check"></i></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <%-- THANH ĐÁNH GIÁ ĐỘ KHỚP DỰ ĐOÁN TINH GỌN (ACCURACY & HEALTH BAR) --%>
        <div class="card panel mb-4">
            <div class="card-body p-3 d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div class="d-flex align-items-center gap-3 flex-wrap">
                    <div class="d-flex align-items-center gap-2">
                        <span class="fw-semibold text-dark" style="font-size: 13.5px;">Độ khớp dự đoán online:</span>
                        <c:choose>
                            <c:when test="${summary.liveMatchRate != null}">
                                <span class="badge bg-success-subtle text-success border border-success-subtle px-2.5 py-1 rounded-pill fw-bold" style="font-size: 13px;">
                                    <fmt:formatNumber value="${summary.liveMatchRate}" maxFractionDigits="1"/>%
                                </span>
                                <span class="text-muted small">(${summary.matchedFinalizedPredictions}/${summary.finalizedWithPrediction} phiên khớp)</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-light text-muted border px-2.5 py-1 rounded-pill small">Đang thu thập</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:if test="${summary.liveMatchRate != null}">
                        <div class="progress d-none d-md-block" style="width: 140px; height: 6px; background-color: #e2e8f0; border-radius: 3px;">
                            <div class="progress-bar bg-success" style="width: ${summary.liveMatchRate}%;"></div>
                        </div>
                    </c:if>
                </div>

                <div class="d-flex align-items-center gap-3 text-muted small">
                    <span>Đã mua thực tế: <strong class="text-success">${summary.actualPurchases}</strong></span>
                    <span>·</span>
                    <span>Phiên đã chốt: <strong class="text-dark">${summary.finalizedSessions}</strong></span>
                    <span class="d-inline-flex" data-bs-toggle="tooltip" data-bs-placement="top" 
                          title="Với phiên có mua: chỉ tính dự đoán mới nhất trước sự kiện PURCHASE đầu tiên. Với phiên chưa mua: chấm khi phiên ngừng hoạt động 30 phút. Số liệu online kiểm tra hệ thống, không phải Accuracy offline.">
                        <i class="bi bi-info-circle text-secondary" style="cursor: pointer;"></i>
                    </span>
                </div>
            </div>
        </div>

        <%-- KHU VỰC BIỂU ĐỒ & ĐỀ XUẤT CHUYỂN ĐỔI THEO MÔ HÌNH SVM --%>
        <div class="row g-3 mb-4">
            <div class="col-lg-5">
                <div class="card panel h-100">
                    <div class="card-header bg-white border-0 pt-3.5 px-3.5 pb-0 d-flex justify-content-between align-items-center">
                        <div>
                            <h6 class="fw-bold mb-0 text-dark" style="font-size: 14.5px;">Phân bổ 3 nhóm hành vi</h6>
                            <small class="text-muted" style="font-size: 11.5px;">Tỷ lệ dự đoán phiên người dùng</small>
                        </div>
                        <div class="d-flex align-items-center gap-1.5">
                            <button type="button" class="btn btn-sm btn-outline-success rounded-pill py-1 px-2.5" id="behaviorPollToggle" onclick="toggleBehaviorPolling()" style="font-size: 11.5px;">
                                <i class="bi bi-play-circle me-1"></i>Auto: BẬT
                            </button>
                            <button class="btn btn-sm btn-outline-secondary rounded-pill py-1 px-2.5" onclick="refreshBehaviorChart()" style="font-size: 11.5px;">
                                <i class="bi bi-arrow-clockwise"></i>
                            </button>
                        </div>
                    </div>
                    <div class="card-body d-flex flex-column align-items-center justify-content-center p-3">
                        <div style="position: relative; height: 230px; width: 100%; max-width: 270px;">
                            <canvas id="behaviorDoughnutChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-7">
                <div class="card panel h-100">
                    <div class="card-header bg-white border-0 pt-3.5 px-3.5 pb-0">
                        <h6 class="fw-bold mb-0 text-dark" style="font-size: 14.5px;">Đề xuất chuyển đổi theo cụm hành vi SVM</h6>
                        <small class="text-muted" style="font-size: 11.5px;">Khuyến nghị tự động theo trạng thái phiên của mô hình RBF SVM</small>
                    </div>
                    <div class="card-body p-3.5">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border h-100" style="border-left: 3px solid #2563eb !important;">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="text-primary fw-semibold small">Lướt xem</span>
                                        <span class="fs-5 fw-bold text-dark" id="statBrowsing">${summary.browsingPredictions}</span>
                                    </div>
                                    <div class="text-muted" style="font-size: 11.5px; line-height: 1.5;">Khách chỉ xem sản phẩm, tỷ lệ chuyển đổi thấp. Tự động gợi ý sản phẩm cùng phân khúc và ưu đãi nổi bật.</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border h-100" style="border-left: 3px solid #f59e0b !important;">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="text-warning fw-semibold small">Thêm giỏ chưa mua</span>
                                        <span class="fs-5 fw-bold text-dark" id="statCartNoPurchase">${summary.cartNoPurchasePredictions}</span>
                                    </div>
                                    <div class="text-muted" style="font-size: 11.5px; line-height: 1.5;">Khách có ý định mua cao nhưng còn đắn đo. Kích hoạt voucher giảm giá hoặc chính sách miễn phí vận chuyển.</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border h-100" style="border-left: 3px solid #10b981 !important;">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="text-success fw-semibold small">Xu hướng mua</span>
                                        <span class="fs-5 fw-bold text-dark" id="statPurchase">${summary.purchasePredictions}</span>
                                    </div>
                                    <div class="text-muted" style="font-size: 11.5px; line-height: 1.5;">Khách có khả năng chuyển đổi rất cao. Tối ưu quy trình thanh toán nhanh và ưu tiên hỗ trợ giao vận.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <%-- BẢNG DANH SÁCH PHIÊN HIỆN ĐẠI (MODERN SESSIONS TABLE) --%>
        <div class="card panel mb-4">
            <div class="card-header bg-white border-0 pt-3.5 px-3.5 pb-2">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                    <div>
                        <h6 class="fw-bold mb-0 text-dark" style="font-size: 15px;">Danh sách phiên truy cập</h6>
                        <small class="text-muted" style="font-size: 11.5px;">Theo dõi thời gian thực hành vi từng phiên khách hàng</small>
                    </div>
                    <div class="d-flex align-items-center gap-2 flex-nowrap session-filter-bar">
                        <div class="input-group input-group-sm session-search-box" style="width: 235px;">
                            <span class="input-group-text bg-white border-end-0 text-muted" style="border-radius: 8px 0 0 8px; border-color: #cbd5e1; height: 34px;">
                                <i class="bi bi-search text-secondary" style="font-size: 12px;"></i>
                            </span>
                            <input type="text" id="sessionSearchInput" class="form-control border-start-0 ps-1" placeholder="Tìm theo phiên, tên khách..." style="border-radius: 0 8px 8px 0; border-color: #cbd5e1; font-size: 12.5px; height: 34px;">
                        </div>
                        <form method="get" action="${pageContext.request.contextPath}/admin/behavior" class="d-flex align-items-center m-0">
                            <div class="input-group input-group-sm" style="width: 185px;">
                                <span class="input-group-text bg-white border-end-0 text-muted" style="border-radius: 8px 0 0 8px; border-color: #cbd5e1; height: 34px;">
                                    <i class="bi bi-funnel text-secondary" style="font-size: 12px;"></i>
                                </span>
                                <select name="prediction" class="form-select form-select-sm border-start-0 ps-1" onchange="this.form.submit()" style="border-radius: 0 8px 8px 0; border-color: #cbd5e1; font-size: 12.5px; height: 34px; cursor: pointer;">
                                    <option value="ALL" ${predictionFilter == 'ALL' ? 'selected' : ''}>Tất cả nhãn</option>
                                    <option value="BROWSING" ${predictionFilter == 'BROWSING' ? 'selected' : ''}>Lướt xem</option>
                                    <option value="CART_NO_PURCHASE" ${predictionFilter == 'CART_NO_PURCHASE' ? 'selected' : ''}>Thêm giỏ chưa mua</option>
                                    <option value="PURCHASE" ${predictionFilter == 'PURCHASE' ? 'selected' : ''}>Xu hướng mua</option>
                                </select>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
            <div class="card-body p-3.5 pt-1">
                <div class="sessions-table-viewport" id="sessionsTableViewport" tabindex="0" aria-label="Danh sách phiên có thể cuộn độc lập">
                    <table class="table table-hover session-table align-middle mb-0">
                        <thead>
                        <tr class="text-nowrap">
                            <th style="min-width: 60px;">Phiên</th>
                            <th style="min-width: 140px;">Khách hàng</th>
                            <th class="text-center" style="min-width: 50px;">Xem</th>
                            <th class="text-center" style="min-width: 50px;">Giỏ</th>
                            <th class="text-center" style="min-width: 50px;">Xóa</th>
                            <th style="min-width: 120px;">Dự đoán SVM</th>
                            <th style="min-width: 80px;">Nguồn</th>
                            <th style="min-width: 100px;">Thực tế</th>
                            <th style="min-width: 90px;">So khớp</th>
                            <th style="min-width: 120px;">Hoạt động cuối</th>
                            <th class="text-end" style="min-width: 80px;">Thao tác</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="s" items="${sessions}">
                            <tr class="${selectedSession != null && selectedSession.sessionId == s.sessionId ? 'table-primary' : ''}" data-session-row="true" data-session-id="${s.sessionId}">
                                <td><strong>#${s.sessionId}</strong></td>
                                <td class="customer">${s.customerDisplay}</td>
                                <td class="text-center">${s.viewCount}</td>
                                <td class="text-center">${s.addToCartCount}</td>
                                <td class="text-center">${s.removeFromCartCount}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.latestPrediction == 'BROWSING'}"><span class="badge badge-browsing">Lướt xem</span></c:when>
                                        <c:when test="${s.latestPrediction == 'CART_NO_PURCHASE'}"><span class="badge badge-cart">Bỏ giỏ</span></c:when>
                                        <c:when test="${s.latestPrediction == 'PURCHASE'}"><span class="badge badge-purchase">Xu hướng mua</span></c:when>
                                        <c:otherwise><span class="badge badge-unknown">Chưa dự đoán</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.inferenceSource == 'PYTHON_API'}">
                                            <span class="badge-source python" title="Dự đoán qua Python FastAPI">PYTHON_API</span>
                                        </c:when>
                                        <c:when test="${s.inferenceSource == 'IN_JVM_FALLBACK'}">
                                            <span class="badge-source fallback" title="Phòng vệ Circuit Breaker">FALLBACK</span>
                                        </c:when>
                                        <c:when test="${s.inferenceSource == 'IN_JVM'}">
                                            <span class="badge-source jvm" title="Suy luận nội bộ Java">IN_JVM</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small">—</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.observedLabel == 'PURCHASE'}"><span class="badge badge-purchase">Đã mua</span></c:when>
                                        <c:when test="${s.observedLabel == 'CART_NO_PURCHASE'}"><span class="badge badge-cart">Đã thêm giỏ</span></c:when>
                                        <c:otherwise><span class="badge badge-browsing">Chỉ xem</span></c:otherwise>
                                    </c:choose>
                                    <c:if test="${!s.finalized}"><small class="text-muted ms-1">(đang mở)</small></c:if>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.predictionMatchesOutcome == true}"><span class="badge bg-success-subtle text-success"><i class="bi bi-check-circle-fill me-1"></i>Đúng</span></c:when>
                                        <c:when test="${s.predictionMatchesOutcome == false}"><span class="badge bg-danger-subtle text-danger"><i class="bi bi-x-circle-fill me-1"></i>Sai</span></c:when>
                                        <c:otherwise><span class="badge bg-light text-muted border">Chưa chốt</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td><small class="text-muted"><fmt:formatDate value="${s.lastActivityAt}" pattern="dd/MM HH:mm:ss"/></small></td>
                                <td class="text-end">
                                    <a class="btn btn-sm btn-outline-primary py-0.5 px-2.5 rounded session-detail-link" href="${pageContext.request.contextPath}/admin/behavior?prediction=${predictionFilter}&sessionId=${s.sessionId}" style="font-size: 12px;">
                                        Chi tiết
                                    </a>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty sessions}">
                            <tr class="empty-session-row"><td colspan="11" class="text-center text-muted py-4">Không có phiên phù hợp với bộ lọc.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <%-- PHÂN TRANG GẮN LIỀN CHÂN BẢNG (TABLE FOOTER CONTROLS) --%>
                <div class="session-list-controls d-flex flex-wrap justify-content-between align-items-center gap-2 mt-3 pt-2 border-top">
                    <div id="sessionsPageInfo" class="session-page-note" aria-live="polite">Đang tải danh sách phiên...</div>
                    <div class="d-flex align-items-center gap-2">
                        <label for="sessionsPageSize" class="small text-muted mb-0">Hiển thị</label>
                        <select id="sessionsPageSize" class="form-select form-select-sm" style="width:auto">
                            <option value="20" selected>20 phiên</option>
                            <option value="30">30 phiên</option>
                            <option value="50">50 phiên</option>
                        </select>
                        <button type="button" id="sessionsPrevPage" class="btn btn-sm btn-outline-secondary py-0.5 px-2.5"><i class="bi bi-chevron-left"></i> Trước</button>
                        <span id="sessionsPageCounter" class="small text-muted text-nowrap">1 / 1</span>
                        <button type="button" id="sessionsNextPage" class="btn btn-sm btn-outline-secondary py-0.5 px-2.5">Sau <i class="bi bi-chevron-right"></i></button>
                    </div>
                </div>
            </div>
        </div>
            </div>
        </div>

        <c:if test="${selectedSession != null}">
            <div class="modal fade session-detail-modal" id="sessionDetailModal" tabindex="-1" aria-labelledby="sessionDetailModalLabel" aria-hidden="true">
                <div class="modal-dialog modal-xl modal-dialog-scrollable">
                    <div class="modal-content">
                        <div class="modal-header">
                            <div>
                                <h5 class="modal-title fw-bold" id="sessionDetailModalLabel">Chi tiết phiên ${selectedSession.sessionId}</h5>
                                <div class="small text-muted">${selectedSession.customerDisplay}</div>
                            </div>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                        </div>
                        <div class="modal-body">
                            <div class="row g-4" id="session-detail" tabindex="-1">
                <div class="col-xl-6">
                    <div class="card panel h-100">
                        <div class="card-header bg-white border-0 pt-4 px-4">
                            <h5 class="fw-bold mb-1">Dòng thời gian phiên ${selectedSession.sessionId}</h5>
                            <div class="small text-muted">${selectedSession.customerDisplay}</div>
                        </div>
                        <div class="card-body px-4">
                            <div class="timeline">
                                <c:forEach var="e" items="${selectedEvents}">
                                    <div class="timeline-item">
                                        <div class="d-flex justify-content-between gap-3">
                                            <strong>
                                                <c:choose>
                                                    <c:when test="${e.eventType == 'PRODUCT_VIEW'}">Xem sản phẩm</c:when>
                                                    <c:when test="${e.eventType == 'ADD_TO_CART'}">Thêm vào giỏ</c:when>
                                                    <c:when test="${e.eventType == 'REMOVE_FROM_CART'}">Xóa khỏi giỏ</c:when>
                                                    <c:when test="${e.eventType == 'CART_VIEW'}">Xem giỏ hàng</c:when>
                                                    <c:when test="${e.eventType == 'CHECKOUT_START'}">Bắt đầu thanh toán</c:when>
                                                    <c:when test="${e.eventType == 'PURCHASE'}">Mua hàng</c:when>
                                                    <c:otherwise>${e.eventType}</c:otherwise>
                                                </c:choose>
                                            </strong>
                                            <span class="text-muted small"><fmt:formatDate value="${e.eventTime}" pattern="HH:mm:ss"/></span>
                                        </div>
                                        <div class="small text-muted">
                                            <c:if test="${e.productId != null}">Sản phẩm ID ${e.productId}</c:if>
                                            <c:if test="${e.orderId != null}"> · Đơn hàng ${e.orderId}</c:if>
                                            <c:if test="${e.quantity != null}"> · Số lượng ${e.quantity}</c:if>
                                            <c:if test="${e.cartValue != null}"> · Giá trị giỏ <fmt:formatNumber value="${e.cartValue}" type="number"/> đ</c:if>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-xl-6">
                    <div class="card panel h-100">
                        <div class="card-header bg-white border-0 pt-4 px-4">
                            <h5 class="fw-bold mb-1">Lịch sử dự đoán</h5>
                            <div class="small text-muted">Mô hình thay đổi dự đoán theo hành vi tích lũy trong phiên. Dự đoán sau sự kiện mua hàng vẫn hiện ở lịch sử để gỡ lỗi nhưng không được dùng tính độ khớp.</div>
                        </div>
                        <div class="card-body px-4 prediction-history">
                            <c:forEach var="p" items="${selectedPredictions}" varStatus="status">
                                <div class="border rounded-3 p-3 mb-3">
                                    <div class="d-flex justify-content-between align-items-center gap-2 mb-2">
                                        <div>
                                            <span class="text-muted small">Lần dự đoán ${status.count}</span>
                                            <c:choose>
                                                <c:when test="${p.predictedLabel == 'BROWSING'}"><span class="badge badge-browsing ms-1">BROWSING</span></c:when>
                                                <c:when test="${p.predictedLabel == 'CART_NO_PURCHASE'}"><span class="badge badge-cart ms-1">CART_NO_PURCHASE</span></c:when>
                                                <c:otherwise><span class="badge badge-purchase ms-1">PURCHASE</span></c:otherwise>
                                            </c:choose>
                                            <c:if test="${selectedSession.selectedPredictionId != null and selectedSession.selectedPredictionId == p.predictionId}">
                                                <span class="badge text-bg-dark ms-1"><c:choose><c:when test="${selectedSession.finalized}">Dùng đối chiếu</c:when><c:otherwise>Dự đoán hiện tại</c:otherwise></c:choose></span>
                                            </c:if>
                                        </div>
                                        <span class="small text-muted"><fmt:formatDate value="${p.predictedAt}" pattern="dd/MM HH:mm:ss"/></span>
                                    </div>
                                    <div class="prediction-summary text-muted small">Đang đọc dữ liệu đầu vào của mô hình...</div>
                                    <div class="prediction-snapshot-source d-none"><c:out value="${p.featureSnapshot}"/></div>
                                    <details class="technical-details">
                                        <summary><i class="bi bi-code-slash me-1"></i>Chi tiết kỹ thuật mô hình</summary>
                                        <div class="technical-box">
                                            <div class="small text-light-emphasis mb-2">
                                                Các giá trị dưới đây dùng để giải thích cách RBF SVM đưa ra quyết định; không phải xác suất.
                                            </div>
                                            <div class="technical-content">Chưa có dữ liệu kỹ thuật.</div>
                                            <details class="mt-2">
                                                <summary class="text-info">Dữ liệu JSON gốc</summary>
                                                <pre class="raw-json mt-2"></pre>
                                            </details>
                                        </div>
                                    </details>
                                </div>
                            </c:forEach>
                            <c:if test="${empty selectedPredictions}"><div class="text-muted">Phiên này chưa có dự đoán.</div></c:if>
                        </div>
                    </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>
    </c:if>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
(function () {
    function numberValue(value, digits) {
        if (value === null || value === undefined || Number.isNaN(Number(value))) return '—';
        return Number(value).toLocaleString('vi-VN', {
            minimumFractionDigits: 0,
            maximumFractionDigits: digits
        });
    }

    function secondsValue(value) {
        if (value === null || value === undefined || Number.isNaN(Number(value))) return '—';
        const n = Number(value);
        if (n < 0) return 'Chưa thêm giỏ';
        return numberValue(n, 2) + ' giây';
    }

    function yesNo(value) {
        return Number(value) === 1 ? 'Có' : 'Không';
    }

    function chip(label, value) {
        return '<div class="feature-chip">' +
            '<div class="label">' + label + '</div>' +
            '<div class="value">' + value + '</div>' +
            '</div>';
    }

    function esc(value) {
        return String(value ?? '—')
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;')
            .replaceAll("'", '&#039;');
    }

    document.querySelectorAll('.prediction-snapshot-source').forEach(function (source) {
        const card = source.closest('.border');
        if (!card) return;
        const summary = card.querySelector('.prediction-summary');
        const technical = card.querySelector('.technical-content');
        const rawJson = card.querySelector('.raw-json');
        const raw = source.textContent.trim();

        if (rawJson) rawJson.textContent = raw;

        let data;
        try {
            data = JSON.parse(raw);
        } catch (e) {
            if (summary) summary.innerHTML = '<span class="text-danger">Không đọc được feature snapshot.</span>';
            if (technical) technical.textContent = raw || 'Không có dữ liệu.';
            return;
        }

        if (summary) {
            summary.innerHTML = '<div class="feature-grid">' +
                chip('Thời lượng phiên', secondsValue(data.duration_sec)) +
                chip('Lượt xem sản phẩm', numberValue(data.view_count, 0)) +
                chip('Số lần thêm giỏ', numberValue(data.addtocart_count, 0)) +
                chip('Sản phẩm khác nhau', numberValue(data.unique_items, 0)) +
                chip('Số hành vi dùng làm đầu vào', numberValue(data.event_count, 0)) +
                chip('Thời gian đến lần thêm giỏ đầu tiên', secondsValue(data.time_to_first_cart_sec)) +
                chip('Khách quay lại', yesNo(data.is_returning)) +
                chip('Phiên cuối tuần', yesNo(data.weekend)) +
                '</div>';
        }

        if (technical) {
            const votes = Array.isArray(data.votes) ? '[' + data.votes.join(', ') + ']' : '—';
            const decisions = Array.isArray(data.pairwise_decision_values)
                ? '[' + data.pairwise_decision_values.map(function (v) { return numberValue(v, 5); }).join(', ') + ']'
                : '—';

            technical.innerHTML =
                '<div class="technical-row"><div class="technical-key">Khoảng cách trung bình giữa các hành vi (giây)</div><div>' + esc(numberValue(data.mean_gap_sec, 3)) + '</div></div>' +
                '<div class="technical-row"><div class="technical-key">Khoảng cách lớn nhất giữa các hành vi (giây)</div><div>' + esc(numberValue(data.max_gap_sec, 3)) + '</div></div>' +
                '<div class="technical-row"><div class="technical-key">Số phiếu phân loại</div><div>' + esc(votes) + '</div></div>' +
                '<div class="technical-row"><div class="technical-key">Giá trị quyết định giữa từng cặp lớp</div><div>' + esc(decisions) + '</div></div>';
        }
    });

    // Keep the session list compact: 20, 30, or 50 rows per page, with its own scroll area and live search.
    const tableBody = document.querySelector('.session-table tbody');
    const viewport = document.getElementById('sessionsTableViewport');
    const pageSizeSelect = document.getElementById('sessionsPageSize');
    const pageInfo = document.getElementById('sessionsPageInfo');
    const pageCounter = document.getElementById('sessionsPageCounter');
    const prevButton = document.getElementById('sessionsPrevPage');
    const nextButton = document.getElementById('sessionsNextPage');
    const searchInput = document.getElementById('sessionSearchInput');
    const query = new URLSearchParams(window.location.search);
    let currentPage = 1;
    const sessionRows = tableBody
        ? Array.from(tableBody.querySelectorAll('tr[data-session-row="true"]'))
        : [];
    const emptyRow = tableBody ? tableBody.querySelector('.empty-session-row') : null;

    function renderSessionsPage(resetScroll) {
        if (!pageSizeSelect || !pageInfo || !pageCounter || !prevButton || !nextButton) return;
        const pageSize = Number(pageSizeSelect.value) || 20;
        
        const visibleRows = sessionRows.filter(function (row) {
            return row.dataset.matchesSearch !== 'false';
        });

        const total = visibleRows.length;
        const totalPages = Math.max(1, Math.ceil(total / pageSize));
        currentPage = Math.min(Math.max(currentPage, 1), totalPages);
        const start = (currentPage - 1) * pageSize;
        const end = Math.min(start + pageSize, total);

        sessionRows.forEach(function (row) {
            row.hidden = true;
        });
        visibleRows.forEach(function (row, index) {
            row.hidden = !(index >= start && index < end);
        });
        if (emptyRow) emptyRow.hidden = total !== 0;

        pageInfo.textContent = total === 0
            ? 'Không có phiên trong bộ lọc hiện tại.'
            : 'Đang hiển thị ' + (start + 1) + '–' + end + ' / ' + total + ' phiên';
        pageCounter.textContent = currentPage + ' / ' + totalPages;
        prevButton.disabled = currentPage <= 1;
        nextButton.disabled = currentPage >= totalPages;
        if (resetScroll && viewport) viewport.scrollTop = 0;
    }

    if (searchInput) {
        searchInput.addEventListener('input', function () {
            const term = this.value.trim().toLowerCase();
            sessionRows.forEach(function (row) {
                const text = row.textContent.toLowerCase();
                row.dataset.matchesSearch = (!term || text.includes(term)) ? 'true' : 'false';
            });
            currentPage = 1;
            renderSessionsPage(true);
        });
    }

    if (pageSizeSelect) {
        pageSizeSelect.addEventListener('change', function () {
            currentPage = 1;
            renderSessionsPage(true);
        });
    }
    if (prevButton) prevButton.addEventListener('click', function () {
        currentPage -= 1;
        renderSessionsPage(true);
    });
    if (nextButton) nextButton.addEventListener('click', function () {
        currentPage += 1;
        renderSessionsPage(true);
    });

    // Save the internal list scroll before navigating to a session's details.
    document.querySelectorAll('.session-detail-link').forEach(function (link) {
        link.addEventListener('click', function () {
            if (viewport && window.sessionStorage) {
                sessionStorage.setItem('behaviorSessionsScrollTop', String(viewport.scrollTop));
            }
        });
    });

    // When a selected session is requested, put its row on the right page and open a modal.
    const requestedSessionId = query.get('sessionId');
    if (requestedSessionId && sessionRows.length > 0) {
        const selectedIndex = sessionRows.findIndex(function (row) {
            return row.dataset.sessionId === requestedSessionId;
        });
        if (selectedIndex >= 0 && pageSizeSelect) {
            currentPage = Math.floor(selectedIndex / (Number(pageSizeSelect.value) || 20)) + 1;
        }
    }
    renderSessionsPage(false);

    if (requestedSessionId && viewport && window.sessionStorage) {
        const savedScroll = sessionStorage.getItem('behaviorSessionsScrollTop');
        if (savedScroll !== null) {
            viewport.scrollTop = Number(savedScroll) || 0;
            sessionStorage.removeItem('behaviorSessionsScrollTop');
        }
        const selectedRow = sessionRows.find(function (row) {
            return row.dataset.sessionId === requestedSessionId;
        });
        if (selectedRow) selectedRow.scrollIntoView({ block: 'nearest' });
    } else if (viewport && window.sessionStorage) {
        const savedScroll = sessionStorage.getItem('behaviorSessionsScrollTop');
        if (savedScroll !== null) {
            viewport.scrollTop = Number(savedScroll) || 0;
            sessionStorage.removeItem('behaviorSessionsScrollTop');
        }
    }

    const modalElement = document.getElementById('sessionDetailModal');
    if (requestedSessionId && modalElement && window.bootstrap) {
        bootstrap.Modal.getOrCreateInstance(modalElement).show();
        modalElement.addEventListener('hidden.bs.modal', function () {
            const url = new URL(window.location.href);
            url.searchParams.delete('sessionId');
            window.history.replaceState({}, '', url.toString());
        });
    }

    // Initialize Bootstrap tooltips
    if (window.bootstrap) {
        document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach(function (el) {
            new bootstrap.Tooltip(el);
        });
    }
})();
</script>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
<script>
    let behaviorChart = null;
    let behaviorPollInterval = null;
    let isBehaviorPollingActive = true;

    function initOrUpdateBehaviorChart(data) {
        const ctx = document.getElementById('behaviorDoughnutChart');
        if (!ctx) return;

        const chartData = {
            labels: ['Lướt xem', 'Thêm giỏ chưa mua', 'Xu hướng mua', 'Chưa có dự đoán'],
            datasets: [{
                data: [
                    data.browsing || 0,
                    data.cartNoPurchase || 0,
                    data.purchase || 0,
                    data.unpredicted || 0
                ],
                backgroundColor: ['#2563eb', '#f59e0b', '#10b981', '#94a3b8'],
                hoverOffset: 6,
                borderWidth: 2,
                borderColor: '#ffffff'
            }]
        };

        if (!behaviorChart) {
            behaviorChart = new Chart(ctx, {
                type: 'doughnut',
                data: chartData,
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom',
                            labels: {
                                boxWidth: 11,
                                padding: 12,
                                font: { size: 11, family: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif' }
                            }
                        }
                    },
                    cutout: '70%'
                }
            });
        } else {
            behaviorChart.data.labels = chartData.labels;
            behaviorChart.data.datasets[0].data = chartData.datasets[0].data;
            behaviorChart.update();
        }

        const elB = document.getElementById('statBrowsing');
        if (elB && data.browsing !== undefined) elB.textContent = data.browsing;
        const elC = document.getElementById('statCartNoPurchase');
        if (elC && data.cartNoPurchase !== undefined) elC.textContent = data.cartNoPurchase;
        const elP = document.getElementById('statPurchase');
        if (elP && data.purchase !== undefined) elP.textContent = data.purchase;
    }

    function refreshBehaviorChart() {
        fetch('${pageContext.request.contextPath}/api/admin/behavior-chart')
            .then(res => res.json())
            .then(data => {
                if (data && data.status === 'ok') {
                    initOrUpdateBehaviorChart(data);
                }
            })
            .catch(err => console.warn('Lỗi cập nhật biểu đồ behavior:', err));
    }

    function toggleBehaviorPolling() {
        const btn = document.getElementById('behaviorPollToggle');
        if (isBehaviorPollingActive) {
            if (behaviorPollInterval) clearInterval(behaviorPollInterval);
            behaviorPollInterval = null;
            isBehaviorPollingActive = false;
            if (btn) {
                btn.className = 'btn btn-sm btn-outline-secondary rounded-pill px-2.5';
                btn.innerHTML = '<i class="bi bi-pause-circle me-1"></i>Tự động cập nhật: TẮT';
            }
        } else {
            refreshBehaviorChart();
            behaviorPollInterval = setInterval(refreshBehaviorChart, 5000);
            isBehaviorPollingActive = true;
            if (btn) {
                btn.className = 'btn btn-sm btn-success rounded-pill px-2.5';
                btn.innerHTML = '<i class="bi bi-play-circle me-1"></i>Tự động cập nhật: BẬT';
            }
        }
    }

    refreshBehaviorChart();
    behaviorPollInterval = setInterval(refreshBehaviorChart, 5000);

    // Tự động tạm dừng khi tab ẩn để tiết kiệm tài nguyên (Page Visibility API)
    document.addEventListener('visibilitychange', function() {
        if (document.hidden) {
            if (behaviorPollInterval) clearInterval(behaviorPollInterval);
            behaviorPollInterval = null;
        } else {
            if (isBehaviorPollingActive && !behaviorPollInterval) {
                refreshBehaviorChart();
                behaviorPollInterval = setInterval(refreshBehaviorChart, 5000);
            }
        }
    });
</script>
</body>
</html>
