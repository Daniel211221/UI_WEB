<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quản Lý Đánh Giá &amp; Cảm Xúc - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">

    <style>
        body {
            min-height: 100vh;
            background: #f8fafc;
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            color: #334155;
        }

        .main-content {
            margin-left: 250px;
            padding: 24px 28px;
            min-height: 100vh;
        }

        .metric-card {
            border: 1px solid #eaecf0;
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,.03);
            background: #ffffff;
            transition: transform 0.15s ease, box-shadow 0.15s ease;
        }
        .metric-card:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0,0,0,.06);
        }
        .metric-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .panel {
            border: 1px solid #eaecf0;
            border-radius: 12px;
            box-shadow: 0 1px 3px rgba(0,0,0,.03);
            background: #ffffff;
        }

        /* Avatar khách hàng đa sắc nhẹ nhàng */
        .user-avatar {
            width: 34px;
            height: 34px;
            border-radius: 50%;
            font-weight: 600;
            font-size: 13px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            border: 1px solid transparent;
        }
        .user-avatar.avatar-0 { background: #eff6ff; color: #1d4ed8; border-color: #bfdbfe; }
        .user-avatar.avatar-1 { background: #ecfdf5; color: #047857; border-color: #a7f3d0; }
        .user-avatar.avatar-2 { background: #faf5ff; color: #7e22ce; border-color: #e9d5ff; }
        .user-avatar.avatar-3 { background: #fffbeb; color: #b45309; border-color: #fde68a; }
        .user-avatar.avatar-4 { background: #fff1f2; color: #be123c; border-color: #fecdd3; }
        .user-avatar.avatar-5 { background: #f0fdfa; color: #0f766e; border-color: #99f6e4; }

        /* Thẻ cảm xúc nhã nhặn (Soft Semantic Badges) */
        .badge-sentiment {
            font-weight: 500;
            font-size: 11.5px;
            padding: 3.5px 9px;
            border-radius: 6px;
            display: inline-flex;
            align-items: center;
            line-height: 1.3;
            white-space: nowrap; /* Tuyệt đối không để vỡ chữ xuống dòng (vd: Trung / tính) */
        }
        .badge-sentiment.positive {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
        }
        .badge-sentiment.neutral {
            background: #fffbeb;
            color: #b45309;
            border: 1px solid #fde68a;
        }
        .badge-sentiment.negative {
            background: #fef2f2;
            color: #b91c1c;
            border: 1px solid #fecaca;
        }
        .badge-sentiment.pending {
            background: #f8fafc;
            color: #64748b;
            border: 1px solid #e2e8f0;
        }

        /* Nút vi chỉnh sửa nhãn cảm xúc cân đối */
        .btn-edit-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 22px;
            height: 22px;
            padding: 0;
            border-radius: 5px;
            border: 1px solid #e2e8f0;
            background-color: #ffffff;
            color: #64748b;
            font-size: 11px;
            line-height: 1;
            transition: all 0.15s ease-in-out;
            cursor: pointer;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
            flex-shrink: 0;
        }
        .btn-edit-badge:hover {
            background-color: #f1f5f9;
            color: #1e293b;
            border-color: #cbd5e1;
            transform: translateY(-0.5px);
        }

        /* Nguồn suy luận mô hình SVM */
        .badge-source {
            font-family: SFMono-Regular, Consolas, Menlo, monospace;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 4px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }
        .badge-source.python {
            background: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
        }
        .badge-source.jvm {
            background: #f8fafc;
            color: #64748b;
            border: 1px solid #e2e8f0;
        }

        /* Huy hiệu mua hàng */
        .badge-purchased {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
            font-weight: 500;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 4px;
            white-space: nowrap;
        }
        .badge-not-purchased {
            background: #f8fafc;
            color: #64748b;
            border: 1px solid #e2e8f0;
            font-weight: 500;
            font-size: 10px;
            padding: 2px 6px;
            border-radius: 4px;
            white-space: nowrap;
        }

        /* Sao đánh giá */
        .star-filled { color: #f59e0b; }
        .star-empty { color: #e2e8f0; }

        /* Khối phản hồi Admin */
        .admin-reply-box {
            background-color: #f8fafc;
            border-left: 3px solid #2563eb;
            border-radius: 6px;
            padding: 8px 10px;
            font-size: 12px;
        }

        /* Bảng & Phân trang */
        .feedback-table-viewport {
            max-height: min(70vh, 680px);
            overflow-y: auto;
            overflow-x: auto;
            border: 1px solid #eaecf0;
            border-radius: 10px;
            background: #ffffff;
            scrollbar-width: thin;
            scrollbar-color: #cbd5e1 transparent;
        }
        .feedback-table-viewport::-webkit-scrollbar {
            width: 5px;
            height: 5px;
        }
        .feedback-table-viewport::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 9999px;
        }
        .feedback-table-viewport::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }

        /* CỐ ĐỊNH DUY NHẤT HÀNG 5 THẺ CHỈ SỐ KPI THEO YÊU CẦU */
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

        /* DataTables Toolbar Styling: Cân đối thanh công cụ lọc và tìm kiếm */
        .feedback-toolbar-wrapper {
            padding: 0 2px;
        }
        .dataTables_wrapper .dataTables_length {
            padding-left: 0;
        }
        .dataTables_wrapper .dataTables_length label {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            color: #475569;
            margin-bottom: 0;
            font-weight: 500;
        }
        .dataTables_wrapper .dataTables_length select {
            height: 36px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            font-size: 13px;
            padding: 4px 28px 4px 10px;
            box-shadow: 0 1px 2px rgba(0,0,0,0.03);
            background-color: #ffffff;
        }
        .dataTables_wrapper .dataTables_filter {
            margin-bottom: 0;
            padding-right: 0;
        }
        .dataTables_wrapper .dataTables_filter label {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 13px;
            color: #475569;
            margin-bottom: 0;
            width: auto;
        }
        .dataTables_wrapper .dataTables_filter input {
            height: 36px;
            border-radius: 8px;
            border: 1px solid #cbd5e1;
            font-size: 13px;
            padding: 6px 14px;
            width: 250px;
            min-width: 220px;
            margin-left: 0 !important;
            box-shadow: 0 1px 2px rgba(0,0,0,0.03);
            background-color: #ffffff;
        }
        .dataTables_wrapper .dataTables_filter input:focus,
        .dataTables_wrapper .dataTables_length select:focus,
        #sentimentFilter:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12);
            outline: none;
        }

        /* KHÔNG CỐ ĐỊNH BẢNG HAY PHẦN TỬ PHÍA DƯỚI (CUỘN TỰ NHIÊN DƯỚI THANH KPI) */
        #feedbackTable thead th {
            background: #f8fafc;
            font-size: 12px;
            font-weight: 600;
            color: #475569;
            border-bottom: 2px solid #e2e8f0;
            padding: 10px 12px;
            vertical-align: middle;
        }
        #feedbackTable tbody td {
            padding: 10px 12px;
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
            font-size: 13px;
        }
        .dataTables_wrapper .dataTables_paginate .page-link {
            border-radius: 6px;
            margin: 0 2px;
            font-size: 12.5px;
            color: #475569;
        }
        .dataTables_wrapper .dataTables_paginate .page-item.active .page-link {
            background-color: #2563eb;
            border-color: #2563eb;
        }

        /* Nhóm nút thao tác dạng thanh liền khối */
        .action-btn-group {
            display: inline-flex;
            align-items: center;
            background: #f8fafc;
            border: 1px solid #eaecf0;
            border-radius: 8px;
            overflow: hidden;
            padding: 1px;
        }
        .action-btn {
            border: none;
            background: transparent;
            padding: 4px 8px;
            font-size: 12px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 6px;
            transition: all 0.15s ease;
            cursor: pointer;
            color: #64748b;
        }
        .action-btn:hover {
            background: #ffffff;
            box-shadow: 0 1px 3px rgba(0,0,0,0.06);
        }
        .action-btn.btn-reply:hover { color: #2563eb; }
        .action-btn.btn-hide:hover { color: #475569; }
        .action-btn.btn-show:hover { color: #16a34a; }
        .action-btn.btn-delete:hover { color: #dc2626; }

        .model-pill {
            font-family: SFMono-Regular, Consolas, Menlo, monospace;
            font-size: .75rem;
        }

        @media (max-width: 992px) {
            .main-content { margin-left: 0; padding: 16px; }
        }
    </style>
</head>
<body>

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="feedback" />
    </jsp:include>

    <div class="main-content">

        <%-- TIÊU ĐỀ TRANG & THANH HÀNH ĐỘNG HỆ THỐNG --%>
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h4 class="fw-bold mb-1 text-dark">Quản lý đánh giá &amp; cảm xúc</h4>
                <p class="text-muted small mb-0">Giám sát phản hồi khách hàng, phân tích cảm xúc qua Linear SVM và điều phối tương tác.</p>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <span class="text-muted small">Mô hình:</span>
                <c:choose>
                    <c:when test="${sentimentModelReady}">
                        <span class="badge bg-success-subtle text-success border border-success-subtle model-pill px-2.5 py-1">
                            <i class="bi bi-check-circle-fill me-1"></i>${sentimentModelVersion}
                        </span>
                    </c:when>
                    <c:otherwise>
                        <span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2.5 py-1">
                            <i class="bi bi-x-circle-fill me-1"></i>Mô hình chưa tải
                        </span>
                    </c:otherwise>
                </c:choose>
                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="d-inline">
                    <input type="hidden" name="action" value="reanalyzeAll">
                    <button type="submit" class="btn btn-sm btn-primary rounded-pill px-3"
                            ${!analysisTableReady || !sentimentModelReady ? 'disabled' : ''}>
                        <i class="bi bi-arrow-repeat me-1"></i>Phân tích lại toàn bộ
                    </button>
                </form>
            </div>
        </div>

        <%-- THÔNG BÁO HỆ THỐNG --%>
        <c:if test="${not empty sessionScope.successSvm}">
            <div class="alert alert-success alert-dismissible fade show border-0 rounded-3 shadow-sm mb-3" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i>${sessionScope.successSvm}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="successSvm" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.errorSvm}">
            <div class="alert alert-danger alert-dismissible fade show border-0 rounded-3 shadow-sm mb-3" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>${sessionScope.errorSvm}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="errorSvm" scope="session"/>
        </c:if>
        <c:if test="${!analysisTableReady}">
            <div class="alert alert-warning border-0 rounded-3 shadow-sm mb-3">
                <i class="bi bi-database-exclamation me-2"></i>
                Chưa có bảng <code>FeedbackAnalysis</code>. Hãy chạy file
                <code>database/feedback_sentiment_svm.sql</code> trên SQL Server.
            </div>
        </c:if>
        <c:if test="${!sentimentModelReady}">
            <div class="alert alert-warning border-0 rounded-3 shadow-sm mb-3">
                <i class="bi bi-cpu me-2"></i>Không tải được mô hình SVM. Kiểm tra cấu hình và dịch vụ Python / tài nguyên.
            </div>
        </c:if>

        <%-- TÍNH TOÁN DỮ LIỆU THỐNG KÊ --%>
        <c:set var="total" value="0"/>
        <c:set var="positive" value="0"/>
        <c:set var="neutral" value="0"/>
        <c:set var="negative" value="0"/>
        <c:set var="pending" value="0"/>
        <c:set var="attention" value="0"/>
        <c:forEach var="f" items="${allFeedbacks}">
            <c:set var="total" value="${total + 1}"/>
            <c:choose>
                <c:when test="${empty f.analysis}"><c:set var="pending" value="${pending + 1}"/></c:when>
                <c:when test="${f.analysis.effectiveLabel == 'POSITIVE'}"><c:set var="positive" value="${positive + 1}"/></c:when>
                <c:when test="${f.analysis.effectiveLabel == 'NEUTRAL'}"><c:set var="neutral" value="${neutral + 1}"/></c:when>
                <c:when test="${f.analysis.effectiveLabel == 'NEGATIVE'}"><c:set var="negative" value="${negative + 1}"/></c:when>
            </c:choose>
            <c:if test="${not empty f.analysis && f.analysis.needsAttention}">
                <c:set var="attention" value="${attention + 1}"/>
            </c:if>
        </c:forEach>

        <%-- CỐ ĐỊNH DUY NHẤT 5 THẺ CHỈ SỐ KPI ĐIỀU HÀNH KHI CUỘN TRANG --%>
        <div class="sticky-kpi-wrapper">
            <div class="row row-cols-2 row-cols-md-3 row-cols-xl-5 g-3 mb-0">
                <%-- Thẻ 1: Tổng đánh giá --%>
                <div class="col">
                    <div class="card metric-card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="text-muted small fw-medium">Tổng đánh giá</div>
                                <h3 class="fw-bold text-dark mt-1 mb-0">${total}</h3>
                                <div class="text-muted mt-1" style="font-size: 11.5px;">100% cơ sở dữ liệu</div>
                            </div>
                            <div class="metric-icon" style="background: #eff6ff; color: #2563eb;">
                                <i class="bi bi-chat-left-text fs-5"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Thẻ 2: Tích cực --%>
                <div class="col">
                    <div class="card metric-card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="text-muted small fw-medium">Tích cực</div>
                                <h3 class="fw-bold text-dark mt-1 mb-0">${positive}</h3>
                                <div class="text-success mt-1 fw-medium" style="font-size: 11.5px;">
                                    ${total > 0 ? String.format('%.1f', positive * 100.0 / total) : '0.0'}% tổng số
                                </div>
                            </div>
                            <div class="metric-icon" style="background: #ecfdf5; color: #059669;">
                                <i class="bi bi-emoji-smile fs-5"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Thẻ 3: Trung tính --%>
                <div class="col">
                    <div class="card metric-card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="text-muted small fw-medium">Trung tính</div>
                                <h3 class="fw-bold text-dark mt-1 mb-0">${neutral}</h3>
                                <div class="text-warning mt-1 fw-medium" style="font-size: 11.5px;">
                                    ${total > 0 ? String.format('%.1f', neutral * 100.0 / total) : '0.0'}% tổng số
                                </div>
                            </div>
                            <div class="metric-icon" style="background: #fffbeb; color: #d97706;">
                                <i class="bi bi-dash-circle fs-5"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Thẻ 4: Tiêu cực --%>
                <div class="col">
                    <div class="card metric-card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="text-muted small fw-medium">Tiêu cực</div>
                                <h3 class="fw-bold text-dark mt-1 mb-0">${negative}</h3>
                                <div class="text-danger mt-1 fw-medium" style="font-size: 11.5px;">
                                    ${total > 0 ? String.format('%.1f', negative * 100.0 / total) : '0.0'}% tổng số
                                </div>
                            </div>
                            <div class="metric-icon" style="background: #fef2f2; color: #dc2626;">
                                <i class="bi bi-emoji-frown fs-5"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Thẻ 5: Cần xử lý / phản hồi --%>
                <div class="col">
                    <div class="card metric-card h-100 p-3">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <div class="text-muted small fw-medium">Cần phản hồi</div>
                                <h3 class="fw-bold text-dark mt-1 mb-0">${attention}</h3>
                                <div class="text-muted mt-1" style="font-size: 11.5px;">
                                    <c:choose>
                                        <c:when test="${pending > 0}">${pending} chưa phân tích</c:when>
                                        <c:otherwise>Cần CSKH chăm sóc</c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                            <div class="metric-icon" style="background: #fff1f2; color: #e11d48;">
                                <i class="bi bi-bell fs-5"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <%-- BIỂU ĐỒ PHÂN BỐ CẢM XÚC THEO THƯƠNG HIỆU (Chart.js + AJAX Polling 5s) --%>
        <div class="panel p-4 mb-4">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                <div>
                    <h6 class="fw-bold mb-0 text-dark">Phân bố cảm xúc theo thương hiệu (SVM)</h6>
                    <div class="text-muted small">Tỷ lệ đánh giá tích cực, trung tính và tiêu cực được phân loại tự động bởi mô hình SVM.</div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <button type="button" class="btn btn-sm btn-outline-success rounded-pill px-3 py-1" id="sentimentPollToggle" onclick="toggleSentimentPolling()" style="font-size: 12px;">
                        Tự động cập nhật: BẬT
                    </button>
                    <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3 py-1" onclick="refreshSentimentChart()" style="font-size: 12px;">
                        <i class="bi bi-arrow-clockwise me-1"></i>Làm mới
                    </button>
                </div>
            </div>
            <div style="position: relative; height: 260px; width: 100%;">
                <canvas id="brandSentimentChart"></canvas>
            </div>
        </div>

        <%-- BẢNG DỮ LIỆU ĐÁNH GIÁ CHI TIẾT --%>
        <div class="panel p-4">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 pb-3 mb-3 border-bottom">
                <div>
                    <div class="d-flex align-items-center gap-2">
                        <h6 class="fw-bold mb-0 text-dark" style="font-size: 15px;">Danh sách đánh giá chi tiết</h6>
                        <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle" style="font-size: 11px;">${total} đánh giá</span>
                    </div>
                    <small class="text-muted" style="font-size: 11.5px;">Theo dõi phản hồi khách hàng và phân tích cảm xúc tự động bằng Linear SVM</small>
                </div>
            </div>

            <%-- CỤM BỘ LỌC CẢM XÚC ĐƯỢC CHÈN TRỰC TIẾP VÀO CẠNH Ô TÌM KIẾM DATATABLES --%>
            <div id="sentimentFilterSlot" class="d-none">
                <div class="d-flex align-items-center me-2">
                    <div class="input-group input-group-sm" style="width: 175px;">
                        <span class="input-group-text bg-white border-end-0 text-muted" style="border-radius: 8px 0 0 8px; border-color: #cbd5e1; height: 36px;">
                            <i class="bi bi-funnel text-secondary" style="font-size: 12px;"></i>
                        </span>
                        <select id="sentimentFilter" class="form-select form-select-sm border-start-0 ps-1" style="border-radius: 0 8px 8px 0; border-color: #cbd5e1; font-size: 12.5px; height: 36px; cursor: pointer;">
                            <option value="">Tất cả cảm xúc</option>
                            <option value="POSITIVE">Tích cực</option>
                            <option value="NEUTRAL">Trung tính</option>
                            <option value="NEGATIVE">Tiêu cực</option>
                            <option value="PENDING">Chưa phân tích</option>
                        </select>
                    </div>
                </div>
            </div>

            <table id="feedbackTable" class="table table-hover align-middle mb-0">
                    <thead>
                        <tr>
                            <th style="width: 4%; min-width: 48px;">ID</th>
                            <th style="width: 13%; min-width: 125px;">Khách hàng</th>
                            <th style="width: 6%; min-width: 65px;">Sản phẩm</th>
                            <th style="width: 9%; min-width: 90px;">Đánh giá</th>
                            <th style="width: 25%; min-width: 180px;">Nội dung bình luận</th>
                            <th style="width: 9%; min-width: 105px;">Ngày tạo</th>
                            <th style="width: 19%; min-width: 165px;">Cảm xúc SVM</th>
                            <th style="width: 6%; min-width: 75px;">Trạng thái</th>
                            <th style="width: 9%; min-width: 95px; text-align: center;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="fb" items="${allFeedbacks}">
                            <tr>
                                <%-- ID --%>
                                <td>
                                    <span class="fw-semibold text-muted">#${fb.feedback_id}</span>
                                </td>

                                <%-- Khách hàng: Avatar tròn đa sắc + Tên + Badge mua hàng (bỏ icon thừa) --%>
                                <td>
                                    <div class="d-flex align-items-center gap-2">
                                        <c:set var="avatarVariant" value="${fb.user_id % 6}" />
                                        <div class="user-avatar avatar-${avatarVariant}">
                                            <c:set var="initial" value="${not empty fb.fullname ? fn:toUpperCase(fn:substring(fb.fullname, 0, 1)) : 'U'}" />
                                            ${initial}
                                        </div>
                                        <div style="min-width: 0;">
                                            <div class="fw-semibold text-dark text-truncate" style="max-width: 125px;" title="${fb.fullname}">
                                                ${fb.fullname}
                                            </div>
                                            <div class="d-flex align-items-center gap-1 mt-0.5">
                                                <span class="text-muted" style="font-size: 11px;">ID: ${fb.user_id}</span>
                                                <c:choose>
                                                    <c:when test="${fb.purchased}">
                                                        <span class="badge badge-purchased">Đã mua</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-not-purchased">Chưa mua</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>
                                    </div>
                                </td>

                                <%-- Sản phẩm: Link tinh gọn --%>
                                <td>
                                    <a href="${pageContext.request.contextPath}/detail?pid=${fb.product_id}" target="_blank"
                                       class="text-decoration-none fw-semibold text-primary" style="font-size: 12px;">
                                        SP #${fb.product_id}
                                    </a>
                                </td>

                                <%-- Điểm & Tương tác: 5 sao + Cảnh báo lệch sao nếu có --%>
                                <td>
                                    <div class="text-nowrap">
                                        <c:forEach var="i" begin="1" end="5">
                                            <i class="bi bi-star-fill ${i <= fb.rating ? 'star-filled' : 'star-empty'}" style="font-size: 11.5px;"></i>
                                        </c:forEach>
                                    </div>
                                    <div class="mt-0.5 small text-muted text-nowrap" style="font-size: 10.5px;">
                                        <span class="me-2"><i class="bi bi-hand-thumbs-up me-0.5 text-primary"></i>${fb.likes}</span>
                                        <span><i class="bi bi-hand-thumbs-down me-0.5 text-danger"></i>${fb.dislikes}</span>
                                    </div>
                                    <c:if test="${not empty fb.analysis && ((fb.analysis.effectiveLabel == 'NEGATIVE' && fb.rating >= 4) || (fb.analysis.effectiveLabel == 'POSITIVE' && fb.rating <= 2))}">
                                        <div class="text-warning fw-medium mt-0.5" style="font-size: 10.5px;" title="Số sao và nội dung bình luận mâu thuẫn">
                                            Lệch sao &amp; ý
                                        </div>
                                    </c:if>
                                </td>

                                <%-- Nội dung bình luận: Cho phép xuống dòng linh hoạt --%>
                                <td>
                                    <div class="text-dark" style="line-height: 1.45; font-size: 13px; word-break: break-word; overflow-wrap: anywhere;">
                                        ${fb.comment}
                                    </div>
                                    <c:if test="${fb.edit_count > 0}">
                                        <div class="text-muted mt-1" style="font-size: 10.5px;">
                                            Đã sửa ${fb.edit_count} lần
                                        </div>
                                    </c:if>
                                    <c:if test="${not empty fb.reply_text}">
                                        <div class="admin-reply-box mt-2">
                                            <div class="fw-semibold text-primary mb-0.5" style="font-size: 11px;">
                                                Phản hồi từ Admin:
                                            </div>
                                            <div class="text-secondary" style="word-break: break-word; font-size: 12px;">
                                                ${fb.reply_text}
                                            </div>
                                        </div>
                                    </c:if>
                                </td>

                                <%-- Ngày tạo --%>
                                <td class="text-nowrap">
                                    <span class="text-muted" style="font-size: 11.5px;">
                                        <fmt:formatDate value="${fb.created_at}" pattern="dd/MM/yyyy HH:mm"/>
                                    </span>
                                </td>

                                <%-- Cảm xúc SVM: Không gian rộng rãi, không bị đùn hay vỡ nhãn --%>
                                <td class="text-nowrap">
                                    <c:choose>
                                        <c:when test="${empty fb.analysis}">
                                            <span class="d-none">PENDING</span>
                                            <div class="d-inline-flex align-items-center flex-nowrap" style="gap: 6px;">
                                                <span class="badge-sentiment pending">Chưa phân tích</span>
                                                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="d-inline m-0">
                                                    <input type="hidden" name="action" value="reanalyzeOne">
                                                    <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                    <button class="btn-edit-badge" type="submit"
                                                            ${!analysisTableReady || !sentimentModelReady ? 'disabled' : ''} title="Phân tích ngay bằng SVM">
                                                        <i class="bi bi-arrow-clockwise"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="d-none">${fb.analysis.effectiveLabel}</span>

                                            <%-- Nhãn cảm xúc + Nút bút chì cân đối chuẩn tỉ lệ --%>
                                            <div class="d-inline-flex align-items-center flex-nowrap" style="gap: 6px;">
                                                <c:choose>
                                                    <c:when test="${fb.analysis.effectiveLabel == 'POSITIVE'}">
                                                        <span class="badge-sentiment positive">Tích cực</span>
                                                    </c:when>
                                                    <c:when test="${fb.analysis.effectiveLabel == 'NEUTRAL'}">
                                                        <span class="badge-sentiment neutral">Trung tính</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge-sentiment negative">Tiêu cực</span>
                                                    </c:otherwise>
                                                </c:choose>

                                                <div class="dropdown d-inline">
                                                    <button class="btn-edit-badge" type="button" data-bs-toggle="dropdown" title="Thay đổi nhãn cảm xúc">
                                                        <i class="bi bi-pencil"></i>
                                                    </button>
                                                    <ul class="dropdown-menu dropdown-menu-end shadow-sm" style="font-size: 12px; min-width: 130px; border-radius: 8px;">
                                                        <li><h6 class="dropdown-header py-1" style="font-size: 10.5px;">Ghi đè nhãn:</h6></li>
                                                        <li>
                                                            <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="m-0">
                                                                <input type="hidden" name="action" value="overrideSentiment">
                                                                <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                                <input type="hidden" name="finalLabel" value="POSITIVE">
                                                                <button type="submit" class="dropdown-item py-1 text-success">Tích cực</button>
                                                            </form>
                                                        </li>
                                                        <li>
                                                            <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="m-0">
                                                                <input type="hidden" name="action" value="overrideSentiment">
                                                                <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                                <input type="hidden" name="finalLabel" value="NEUTRAL">
                                                                <button type="submit" class="dropdown-item py-1 text-warning">Trung tính</button>
                                                            </form>
                                                        </li>
                                                        <li>
                                                            <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="m-0">
                                                                <input type="hidden" name="action" value="overrideSentiment">
                                                                <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                                <input type="hidden" name="finalLabel" value="NEGATIVE">
                                                                <button type="submit" class="dropdown-item py-1 text-danger">Tiêu cực</button>
                                                            </form>
                                                        </li>
                                                        <c:if test="${fb.analysis.overridden}">
                                                            <li><hr class="dropdown-divider my-1"></li>
                                                            <li>
                                                                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="m-0">
                                                                    <input type="hidden" name="action" value="clearSentimentOverride">
                                                                    <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                                    <button type="submit" class="dropdown-item py-1 text-muted">Khôi phục SVM</button>
                                                                </form>
                                                            </li>
                                                        </c:if>
                                                    </ul>
                                                </div>
                                            </div>

                                            <%-- Thông số biên và nguồn AI gọn nhẹ --%>
                                            <div class="text-muted mt-0.5 text-nowrap" style="font-size: 11px;">
                                                Biên: <fmt:formatNumber value="${fb.analysis.decisionMargin}" pattern="0.000"/>
                                                <span class="text-secondary opacity-75">· ${fb.analysis.inferenceSource == 'PYTHON_API' ? 'Python' : 'JVM'}</span>
                                            </div>

                                            <%-- Trạng thái phụ (chỉ hiện khi có) --%>
                                            <c:if test="${fb.analysis.overridden || fb.analysis.needsAttention}">
                                                <div class="d-flex align-items-center gap-1.5 mt-0.5 flex-nowrap">
                                                    <c:if test="${fb.analysis.overridden}">
                                                        <span class="text-primary text-nowrap" style="font-size: 10px; font-weight: 500;" title="Nhãn do quản trị viên điều chỉnh thủ công">• Đã sửa</span>
                                                    </c:if>
                                                    <c:if test="${fb.analysis.needsAttention}">
                                                        <span class="text-danger text-nowrap" style="font-size: 10px; font-weight: 500;" title="Đánh giá tiêu cực: Cần đội ngũ CSKH liên hệ hỗ trợ hoặc bấm nút Phản hồi để hoàn tất xử lý">• Cần CSKH</span>
                                                    </c:if>
                                                </div>
                                            </c:if>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <%-- Trạng thái: Thuần text nhã nhặn, bỏ icon con mắt --%>
                                <td class="text-nowrap">
                                    <c:choose>
                                        <c:when test="${fb.status_fb == '1'}">
                                            <span class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1 text-nowrap" style="font-size: 11px;">
                                                Hiển thị
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle px-2 py-1 text-nowrap" style="font-size: 11px;">
                                                Đang ẩn
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>

                                <%-- Thao tác: Nhóm nút Segmented Pill hiện đại --%>
                                <td class="text-center text-nowrap">
                                    <div class="d-flex justify-content-center">
                                        <div class="action-btn-group">
                                            <button type="button" class="action-btn btn-reply" title="Phản hồi ý kiến"
                                                    onclick="openReplyModal('${fb.feedback_id}', '${fn:escapeXml(fb.fullname)}')">
                                                <i class="bi bi-reply"></i>
                                            </button>

                                            <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="d-inline m-0">
                                                <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                <c:choose>
                                                    <c:when test="${fb.status_fb == '1'}">
                                                        <input type="hidden" name="action" value="hide">
                                                        <button type="submit" class="action-btn btn-hide" title="Tạm ẩn bình luận">
                                                            <i class="bi bi-eye-slash"></i>
                                                        </button>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <input type="hidden" name="action" value="show">
                                                        <button type="submit" class="action-btn btn-show" title="Hiển thị lại">
                                                            <i class="bi bi-eye"></i>
                                                        </button>
                                                    </c:otherwise>
                                                </c:choose>
                                            </form>

                                            <button type="button" class="action-btn btn-delete" title="Xóa vĩnh viễn"
                                                    onclick="confirmDelete('${fb.feedback_id}')">
                                                <i class="bi bi-trash"></i>
                                            </button>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
        </div>

        <div class="mt-4 text-center text-muted small">
            &copy; 2026 Technomous Admin &middot; Quản lý đánh giá khách hàng
            <c:if test="${sentimentModelReady}"> &middot; SVM ${sentimentModelVersion}</c:if>
        </div>
    </div>

    <%-- MODAL PHẢN HỒI Ý KIẾN --%>
    <div class="modal fade" id="replyModal" tabindex="-1" aria-labelledby="replyModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4">
                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post">
                    <input type="hidden" name="action" value="reply">
                    <input type="hidden" name="feedbackId" id="modalFeedbackId">

                    <div class="modal-header border-bottom py-3 px-4">
                        <h6 class="modal-title fw-bold text-dark" id="replyModalLabel">
                            <i class="bi bi-reply-all me-1.5 text-primary"></i>Phản hồi đánh giá
                        </h6>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label text-muted small mb-1">Khách hàng được phản hồi</label>
                            <input type="text" class="form-control bg-light fw-semibold text-dark border-0" id="modalCustomerName" readonly>
                        </div>
                        <div class="mb-2">
                            <label for="replyText" class="form-label fw-medium text-dark small mb-1">
                                Nội dung phản hồi từ Admin <span class="text-danger">*</span>
                            </label>
                            <textarea class="form-control" name="replyText" id="replyText" rows="4"
                                      placeholder="Nhập nội dung phản hồi chính thức từ cửa hàng..." required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer bg-light border-top py-2.5 px-4">
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-pill px-3" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-sm btn-primary rounded-pill px-4">
                            <i class="bi bi-send me-1"></i>Gửi phản hồi
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>

    <script>
        let sentimentChart = null;
        let sentimentPollInterval = null;
        let isSentimentPollingActive = true;

        function initOrUpdateSentimentChart(data) {
            const ctx = document.getElementById('brandSentimentChart');
            if (!ctx) return;

            const chartData = {
                labels: data.labels && data.labels.length > 0 ? data.labels : ['Chưa có dữ liệu'],
                datasets: [
                    {
                        label: 'Tích cực',
                        data: data.positive && data.positive.length > 0 ? data.positive : [0],
                        backgroundColor: '#10b981',
                        hoverBackgroundColor: '#059669',
                        borderRadius: 6
                    },
                    {
                        label: 'Trung tính',
                        data: data.neutral && data.neutral.length > 0 ? data.neutral : [0],
                        backgroundColor: '#f59e0b',
                        hoverBackgroundColor: '#d97706',
                        borderRadius: 6
                    },
                    {
                        label: 'Tiêu cực',
                        data: data.negative && data.negative.length > 0 ? data.negative : [0],
                        backgroundColor: '#f43f5e',
                        hoverBackgroundColor: '#e11d48',
                        borderRadius: 6
                    }
                ]
            };

            if (!sentimentChart) {
                sentimentChart = new Chart(ctx, {
                    type: 'bar',
                    data: chartData,
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        scales: {
                            x: {
                                stacked: true,
                                grid: { display: false },
                                ticks: { font: { size: 12 } }
                            },
                            y: {
                                stacked: true,
                                beginAtZero: true,
                                grid: { color: '#f1f5f9' },
                                ticks: { stepSize: 1, precision: 0, font: { size: 11 } }
                            }
                        },
                        plugins: {
                            legend: {
                                position: 'top',
                                labels: {
                                    boxWidth: 12,
                                    usePointStyle: true,
                                    pointStyle: 'circle',
                                    font: { size: 12 }
                                }
                            },
                            tooltip: {
                                mode: 'index',
                                intersect: false,
                                padding: 10,
                                cornerRadius: 8
                            }
                        }
                    }
                });
            } else {
                sentimentChart.data.labels = chartData.labels;
                sentimentChart.data.datasets[0].data = chartData.datasets[0].data;
                sentimentChart.data.datasets[1].data = chartData.datasets[1].data;
                sentimentChart.data.datasets[2].data = chartData.datasets[2].data;
                sentimentChart.update();
            }
        }

        function refreshSentimentChart() {
            fetch('${pageContext.request.contextPath}/api/admin/sentiment-chart')
                .then(res => res.json())
                .then(data => {
                    if (data && data.status === 'ok') {
                        initOrUpdateSentimentChart(data);
                    }
                })
                .catch(err => console.warn('Lỗi cập nhật biểu đồ sentiment:', err));
        }

        function toggleSentimentPolling() {
            const btn = document.getElementById('sentimentPollToggle');
            if (isSentimentPollingActive) {
                if (sentimentPollInterval) clearInterval(sentimentPollInterval);
                sentimentPollInterval = null;
                isSentimentPollingActive = false;
                if (btn) {
                    btn.className = 'btn btn-sm btn-outline-secondary rounded-pill px-3 py-1';
                    btn.innerHTML = 'Tự động cập nhật: TẮT';
                }
            } else {
                refreshSentimentChart();
                sentimentPollInterval = setInterval(refreshSentimentChart, 5000);
                isSentimentPollingActive = true;
                if (btn) {
                    btn.className = 'btn btn-sm btn-outline-success rounded-pill px-3 py-1';
                    btn.innerHTML = 'Tự động cập nhật: BẬT';
                }
            }
        }

        // Tự động tải biểu đồ lần đầu và thiết lập chu kỳ 5 giây
        refreshSentimentChart();
        sentimentPollInterval = setInterval(refreshSentimentChart, 5000);

        // Tự động tạm dừng khi tab ẩn để tối ưu hiệu năng trình duyệt
        document.addEventListener('visibilitychange', function() {
            if (document.hidden) {
                if (sentimentPollInterval) clearInterval(sentimentPollInterval);
                sentimentPollInterval = null;
            } else {
                if (isSentimentPollingActive && !sentimentPollInterval) {
                    refreshSentimentChart();
                    sentimentPollInterval = setInterval(refreshSentimentChart, 5000);
                }
            }
        });

        $(document).ready(function() {
            const table = $('#feedbackTable').DataTable({
                "order": [[ 0, "desc" ]],
                "autoWidth": false,
                "dom": '<"feedback-toolbar-wrapper mb-3 px-1"<"row align-items-center g-2"<"col-sm-12 col-md-4"l><"col-sm-12 col-md-8 d-flex justify-content-md-end align-items-center gap-2 flex-nowrap"f>>><"table-responsive feedback-table-viewport"rt><"feedback-pagination-wrapper mt-3 px-1"<"row align-items-center"<"col-sm-12 col-md-5"i><"col-sm-12 col-md-7"p>>>',
                "language": {
                    "lengthMenu": "Hiển thị _MENU_ dòng mỗi trang",
                    "zeroRecords": "Không tìm thấy đánh giá nào phù hợp",
                    "info": "Đang hiển thị _PAGE_ / _PAGES_ trang",
                    "infoEmpty": "Không có dữ liệu",
                    "infoFiltered": "(lọc từ _MAX_ đánh giá)",
                    "search": "",
                    "searchPlaceholder": "Tìm khách hàng, nội dung...",
                    "paginate": {
                        "next": "Sau",
                        "previous": "Trước"
                    }
                },
                "initComplete": function() {
                    const filterContent = $('#sentimentFilterSlot').children();
                    $('#feedbackTable_filter').addClass('d-flex align-items-center justify-content-md-end gap-2 m-0 flex-nowrap');
                    $('#feedbackTable_filter').prepend(filterContent);
                }
            });

            $(document).on('change', '#sentimentFilter', function() {
                table.column(6).search(this.value).draw();
            });
        });

        function openReplyModal(feedbackId, customerName) {
            document.getElementById('modalFeedbackId').value = feedbackId;
            document.getElementById('modalCustomerName').value = customerName;
            document.getElementById('replyText').value = '';

            var myModal = new bootstrap.Modal(document.getElementById('replyModal'));
            myModal.show();
        }

        function confirmDelete(feedbackId) {
            Swal.fire({
                title: 'Xác nhận xóa đánh giá?',
                text: "Đánh giá #" + feedbackId + " sẽ bị loại bỏ hoàn toàn khỏi hệ thống và không thể hoàn tác.",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#dc2626',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Đồng ý xóa',
                cancelButtonText: 'Hủy'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "${pageContext.request.contextPath}/admin/feedback-action?action=delete&fid=" + feedbackId;
                }
            });
        }
    </script>
</body>
</html>
