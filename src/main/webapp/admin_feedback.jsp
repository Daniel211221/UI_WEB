<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản Lý Đánh Giá & Phản Hồi - Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">

    <style>
        body { min-height: 100vh; background-color: #f8f9fa; margin: 0; }

        .main-content {
            margin-left: 250px;
            padding: 30px;
            min-height: 100vh;
            transition: all 0.3s;
        }

        .star-filled { color: #ffc107; }
        .star-empty { color: #e4e5e9; }
        .badge-purchased { background-color: #e8f5e9; color: #2e7d32; }
        .badge-not-purchased { background-color: #ffebee; color: #c62828; }
        .table-responsive { overflow-x: auto; }
        .card { border: none; border-radius: 15px; }
        .sentiment-cell { min-width: 185px; }
        .sentiment-form .form-select { min-width: 105px; }

        .admin-reply-box {
            background-color: #f8f9fa;
            border-left: 3px solid #0d6efd;
            border-radius: 4px;
        }

        @media (max-width: 992px) {
            .main-content { margin-left: 0; padding: 15px; }
        }
    </style>
</head>
<body class="bg-light">

    <jsp:include page="/admin_layout/sidebar.jsp">
        <jsp:param name="active" value="feedback" />
    </jsp:include>

    <div class="main-content">

        <div class="row mb-4 align-items-center g-3">
            <div class="col-md-6">
                <h2 class="fw-bold text-dark mb-1"><i class="bi bi-chat-left-heart-fill me-2 text-primary"></i>Quản Lý Đánh Giá</h2>
                <p class="text-muted mb-0">Phân tích cảm xúc khách hàng bằng Linear SVM và xử lý phản hồi.</p>
            </div>
            <div class="col-md-6 d-flex flex-wrap justify-content-md-end gap-2">
                <select id="sentimentFilter" class="form-select form-select-sm" style="width: 180px;">
                    <option value="">Tất cả cảm xúc</option>
                    <option value="POSITIVE">Tích cực</option>
                    <option value="NEUTRAL">Trung tính</option>
                    <option value="NEGATIVE">Tiêu cực</option>
                    <option value="PENDING">Chưa phân tích</option>
                </select>
                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post">
                    <input type="hidden" name="action" value="reanalyzeAll">
                    <button type="submit" class="btn btn-sm btn-primary"
                            ${!analysisTableReady || !sentimentModelReady ? 'disabled' : ''}>
                        <i class="bi bi-cpu me-1"></i>Phân tích lại toàn bộ
                    </button>
                </form>
            </div>
        </div>

        <c:if test="${not empty sessionScope.successSvm}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i>${sessionScope.successSvm}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="successSvm" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.errorSvm}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>${sessionScope.errorSvm}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="errorSvm" scope="session"/>
        </c:if>
        <c:if test="${!analysisTableReady}">
            <div class="alert alert-warning">
                <i class="bi bi-database-exclamation me-2"></i>
                Chưa có bảng <code>FeedbackAnalysis</code>. Hãy chạy file
                <code>database/feedback_sentiment_svm.sql</code> trên SQL Server.
            </div>
        </c:if>
        <c:if test="${!sentimentModelReady}">
            <div class="alert alert-warning">
                <i class="bi bi-cpu-fill me-2"></i>Không tải được model SVM. Kiểm tra file model trong resources.
            </div>
        </c:if>

        <div class="row g-3 mb-4">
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

            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-primary bg-opacity-10 text-primary rounded-3 me-3"><i class="bi bi-chat-square-text fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${total}</h4><small class="text-muted">Tổng số đánh giá</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-success bg-opacity-10 text-success rounded-3 me-3"><i class="bi bi-emoji-smile fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${positive}</h4><small class="text-muted">Tích cực</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-warning bg-opacity-10 text-warning rounded-3 me-3"><i class="bi bi-emoji-neutral fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${neutral}</h4><small class="text-muted">Trung tính</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-danger bg-opacity-10 text-danger rounded-3 me-3"><i class="bi bi-emoji-frown fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${negative}</h4><small class="text-muted">Tiêu cực</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-secondary bg-opacity-10 text-secondary rounded-3 me-3"><i class="bi bi-hourglass-split fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${pending}</h4><small class="text-muted">Chưa phân tích</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-xl-2">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-danger bg-opacity-10 text-danger rounded-3 me-3"><i class="bi bi-bell-fill fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${attention}</h4><small class="text-muted">Cần phản hồi</small></div>
                    </div>
                </div>
            </div>
        </div>

        <%-- BIỂU ĐỒ 1 (NV3.6, NV3.8): Phân bố cảm xúc theo thương hiệu (Chart.js + AJAX Polling 5s) --%>
        <div class="card shadow-sm rounded-3 mb-4 border-0">
            <div class="card-header bg-white border-0 pt-4 px-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
                <div>
                    <h5 class="fw-bold mb-1"><i class="bi bi-bar-chart-fill text-primary me-2"></i>Phân Bố Cảm Xúc Theo Thương Hiệu (SVM Sentiment)</h5>
                    <div class="text-muted small">Tỷ lệ đánh giá Tích cực, Trung tính và Tiêu cực được phân loại tự động bởi mô hình SVM.</div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <button type="button" class="btn btn-sm btn-success rounded-pill px-2.5" id="sentimentPollToggle" onclick="toggleSentimentPolling()">
                        <i class="bi bi-play-circle me-1"></i>Tự động cập nhật: BẬT
                    </button>
                    <button class="btn btn-sm btn-outline-primary rounded-pill px-3" onclick="refreshSentimentChart()">
                        <i class="bi bi-arrow-clockwise me-1"></i>Làm mới
                    </button>
                </div>
            </div>
            <div class="card-body px-4 pb-4">
                <div style="position: relative; height: 280px; width: 100%;">
                    <canvas id="brandSentimentChart"></canvas>
                </div>
            </div>
        </div>

        <div class="card shadow-sm rounded-3">
            <div class="card-body p-4">
                <div class="table-responsive">
                    <table id="feedbackTable" class="table table-hover align-middle mb-0">
                        <thead class="table-light text-muted small uppercase">
                            <tr>
                                <th style="width: 5%;">ID</th>
                                <th style="width: 15%;">Khách hàng</th>
                                <th style="width: 10%;">Mã sản phẩm</th>
                                <th style="width: 15%;">Điểm & Tương tác</th>
                                <th style="width: 32%;">Nội dung bình luận</th>
                                <th style="width: 13%;">Ngày tạo</th>
                                <th style="width: 15%;">Cảm xúc SVM</th>
                                <th style="width: 10%;">Trạng thái</th>
                                <th style="width: 10%; text-align: center;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="fb" items="${allFeedbacks}">
                                <tr>
                                    <td><strong>#${fb.feedback_id}</strong></td>
                                    <td>
                                        <div class="fw-bold">${fb.fullname}</div>
                                        <small class="text-muted d-block">User ID: ${fb.user_id}</small>
                                        <c:choose>
                                            <c:when test="${fb.purchased}">
                                                <span class="badge badge-purchased mt-1"><i class="bi bi-patch-check-fill me-1"></i>Đã mua hàng</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-not-purchased mt-1"><i class="bi bi-x-circle me-1"></i>Chưa mua</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/detail?pid=${fb.product_id}" target="_blank" class="text-decoration-none fw-semibold">
                                            SP #${fb.product_id} <i class="bi bi-box-arrow-up-right small ms-1"></i>
                                        </a>
                                    </td>
                                    <td>
                                        <div class="text-nowrap">
                                            <c:forEach var="i" begin="1" end="5">
                                                <i class="bi bi-star-fill ${i <= fb.rating ? 'star-filled' : 'star-empty'}"></i>
                                            </c:forEach>
                                        </div>
                                        <div class="mt-1 small text-nowrap">
                                            <span class="text-primary me-2"><i class="bi bi-hand-thumbs-up-fill me-1"></i>${fb.likes}</span>
                                            <span class="text-danger"><i class="bi bi-hand-thumbs-down-fill me-1"></i>${fb.dislikes}</span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="text-dark text-wrap" style="max-width: 320px; word-break: break-word;">
                                            ${fb.comment}
                                        </div>
                                        <c:if test="${fb.edit_count > 0}">
                                            <small class="text-warning d-block mt-1"><i class="bi bi-pencil-square me-1"></i>Đã sửa ${fb.edit_count} lần</small>
                                        </c:if>

                                        <c:if test="${not empty fb.reply_text}">
                                            <div class="admin-reply-box p-2 mt-2 small text-secondary">
                                                <div class="fw-bold text-primary mb-1">
                                                    <i class="bi bi-arrow-return-right me-1"></i>Phản hồi từ Admin:
                                                </div>
                                                <div class="text-wrap" style="word-break: break-word;">
                                                    ${fb.reply_text}
                                                </div>
                                            </div>
                                        </c:if>
                                    </td>
                                    <td class="small text-muted">
                                        <fmt:formatDate value="${fb.created_at}" pattern="dd/MM/yyyy HH:mm"/>
                                    </td>
                                    <td class="sentiment-cell">
                                        <c:choose>
                                            <c:when test="${empty fb.analysis}">
                                                <span class="d-none">PENDING</span>
                                                <span class="badge bg-secondary bg-opacity-10 text-secondary">
                                                    <i class="bi bi-hourglass-split me-1"></i>Chưa phân tích
                                                </span>
                                                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="mt-2">
                                                    <input type="hidden" name="action" value="reanalyzeOne">
                                                    <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                    <button class="btn btn-sm btn-outline-secondary" type="submit"
                                                            ${!analysisTableReady || !sentimentModelReady ? 'disabled' : ''}>
                                                        <i class="bi bi-arrow-repeat me-1"></i>Thử lại
                                                    </button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="d-none">${fb.analysis.effectiveLabel}</span>
                                                <c:choose>
                                                    <c:when test="${fb.analysis.effectiveLabel == 'POSITIVE'}">
                                                        <span class="badge bg-success"><i class="bi bi-emoji-smile me-1"></i>Tích cực</span>
                                                    </c:when>
                                                    <c:when test="${fb.analysis.effectiveLabel == 'NEUTRAL'}">
                                                        <span class="badge bg-warning text-dark"><i class="bi bi-emoji-neutral me-1"></i>Trung tính</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-danger"><i class="bi bi-emoji-frown me-1"></i>Tiêu cực</span>
                                                    </c:otherwise>
                                                </c:choose>

                                                <small class="d-block text-muted mt-1" title="Biên quyết định, không phải xác suất">
                                                    Biên SVM: <fmt:formatNumber value="${fb.analysis.decisionMargin}" pattern="0.000"/>
                                                </small>
                                                <c:if test="${fb.analysis.overridden}">
                                                    <small class="d-block text-primary"><i class="bi bi-person-check-fill me-1"></i>Admin đã xác nhận</small>
                                                </c:if>
                                                <c:if test="${fb.analysis.needsAttention}">
                                                    <span class="badge bg-danger-subtle text-danger mt-1"><i class="bi bi-bell-fill me-1"></i>Cần phản hồi</span>
                                                </c:if>
                                                <c:if test="${(fb.analysis.effectiveLabel == 'NEGATIVE' && fb.rating >= 4) || (fb.analysis.effectiveLabel == 'POSITIVE' && fb.rating <= 2)}">
                                                    <small class="d-block text-warning fw-semibold mt-1">
                                                        <i class="bi bi-exclamation-triangle-fill me-1"></i>Sao và nội dung mâu thuẫn
                                                    </small>
                                                </c:if>

                                                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post"
                                                      class="sentiment-form d-flex gap-1 mt-2">
                                                    <input type="hidden" name="action" value="overrideSentiment">
                                                    <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                    <select name="finalLabel" class="form-select form-select-sm" required>
                                                        <option value="">Sửa nhãn</option>
                                                        <option value="POSITIVE">Tích cực</option>
                                                        <option value="NEUTRAL">Trung tính</option>
                                                        <option value="NEGATIVE">Tiêu cực</option>
                                                    </select>
                                                    <button class="btn btn-sm btn-outline-primary" title="Lưu nhãn admin"><i class="bi bi-check-lg"></i></button>
                                                </form>
                                                <c:if test="${fb.analysis.overridden}">
                                                    <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" class="mt-1">
                                                        <input type="hidden" name="action" value="clearSentimentOverride">
                                                        <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                        <button class="btn btn-sm btn-link p-0 text-decoration-none" type="submit">Dùng lại nhãn SVM</button>
                                                    </form>
                                                </c:if>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${fb.status_fb == '1'}">
                                                <span class="badge bg-success bg-opacity-10 text-success px-2 py-1.5 rounded"><i class="bi bi-check-circle-fill me-1"></i>Hiển thị</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-warning bg-opacity-10 text-warning px-2 py-1.5 rounded"><i class="bi bi-eye-slash-fill me-1"></i>Đang ẩn</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex justify-content-center gap-1">
                                            <button class="btn btn-sm btn-outline-primary" title="Phản hồi ý kiến"
                                                    onclick="openReplyModal('${fb.feedback_id}', '${fb.fullname}')">
                                                <i class="bi bi-reply-fill"></i>
                                            </button>

                                            <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post" style="display:inline;">
                                                <input type="hidden" name="feedbackId" value="${fb.feedback_id}">
                                                <c:choose>
                                                    <c:when test="${fb.status_fb == '1'}">
                                                        <input type="hidden" name="action" value="hide">
                                                        <button type="submit" class="btn btn-sm btn-outline-warning" title="Tạm ẩn bình luận này">
                                                            <i class="bi bi-eye-slash"></i>
                                                        </button>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <input type="hidden" name="action" value="show">
                                                        <button type="submit" class="btn btn-sm btn-outline-success" title="Phê duyệt hiển thị lại">
                                                            <i class="bi bi-eye text-success"></i>
                                                        </button>
                                                    </c:otherwise>
                                                </c:choose>
                                            </form>

                                            <button class="btn btn-sm btn-outline-danger" title="Xóa bỏ vĩnh viễn"
                                                    onclick="confirmDelete('${fb.feedback_id}')">
                                                <i class="bi bi-trash3-fill"></i>
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="mt-4 text-center text-muted small">
            © 2026 Technomous Admin - Quản lý đánh giá khách hàng
            <c:if test="${sentimentModelReady}"> · SVM ${sentimentModelVersion}</c:if>
        </div>
    </div>

    <div class="modal fade" id="replyModal" tabindex="-1" aria-labelledby="replyModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <form action="${pageContext.request.contextPath}/admin/feedback-action" method="post">
                    <input type="hidden" name="action" value="reply">
                    <input type="hidden" name="feedbackId" id="modalFeedbackId">

                    <div class="modal-header bg-primary text-white">
                        <h5 class="modal-title fw-bold" id="replyModalLabel"><i class="bi bi-chat-dots me-2"></i>Phản hồi đánh giá</h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label text-muted">Đang trả lời bình luận của:</label>
                            <input type="text" class="form-control bg-light fw-bold text-dark" id="modalCustomerName" readonly>
                        </div>
                        <div class="mb-3">
                            <label for="replyText" class="form-label fw-semibold text-dark">Nội dung câu trả lời của Admin <span class="text-danger">*</span></label>
                            <textarea class="form-control" name="replyText" id="replyText" rows="4"
                                      placeholder="Nhập nội dung phản hồi từ phía cửa hàng (Ví dụ: Cám ơn bạn đã ủng hộ shop...)" required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer bg-light p-3">
                        <button type="button" class="btn btn-secondary rounded-pill px-4" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-primary rounded-pill px-4"><i class="bi bi-send me-1"></i>Gửi phản hồi</button>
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
                        backgroundColor: '#198754',
                        borderRadius: 6
                    },
                    {
                        label: 'Trung tính',
                        data: data.neutral && data.neutral.length > 0 ? data.neutral : [0],
                        backgroundColor: '#ffc107',
                        borderRadius: 6
                    },
                    {
                        label: 'Tiêu cực',
                        data: data.negative && data.negative.length > 0 ? data.negative : [0],
                        backgroundColor: '#dc3545',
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
                            x: { stacked: true },
                            y: { stacked: true, beginAtZero: true, ticks: { stepSize: 1 } }
                        },
                        plugins: {
                            legend: { position: 'top' },
                            tooltip: { mode: 'index', intersect: false }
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
                    btn.className = 'btn btn-sm btn-outline-secondary rounded-pill px-2.5';
                    btn.innerHTML = '<i class="bi bi-pause-circle me-1"></i>Tự động cập nhật: TẮT';
                }
            } else {
                refreshSentimentChart();
                sentimentPollInterval = setInterval(refreshSentimentChart, 5000);
                isSentimentPollingActive = true;
                if (btn) {
                    btn.className = 'btn btn-sm btn-success rounded-pill px-2.5';
                    btn.innerHTML = '<i class="bi bi-play-circle me-1"></i>Tự động cập nhật: BẬT';
                }
            }
        }

        // Tự động cập nhật mỗi 5 giây (NV3.8)
        refreshSentimentChart();
        sentimentPollInterval = setInterval(refreshSentimentChart, 5000);

        // Tự động tạm dừng khi tab ẩn để tiết kiệm tài nguyên (Page Visibility API)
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
                "language": {
                    "lengthMenu": "Hiển thị _MENU_ dòng mỗi trang",
                    "zeroRecords": "Không tìm thấy đánh giá nào tương ứng",
                    "info": "Đang hiển thị trang _PAGE_ / _PAGES_",
                    "infoEmpty": "Không có dữ liệu",
                    "infoFiltered": "(được lọc từ tổng số _MAX_ dòng dữ liệu)",
                    "search": "Tìm kiếm nhanh:",
                    "paginate": {
                        "next": "Sau",
                        "previous": "Trước"
                    }
                }
            });

            $('#sentimentFilter').on('change', function() {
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
                title: 'Bạn chắc chắn muốn xóa?',
                text: "Dữ liệu đánh giá số #" + feedbackId + " sẽ bị loại bỏ vĩnh viễn và không khôi phục lại được!",
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#dc3545',
                cancelButtonColor: '#6c757d',
                confirmButtonText: 'Đồng ý xóa!',
                cancelButtonText: 'Hủy bỏ'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "${pageContext.request.contextPath}/admin/feedback-action?action=delete&fid=" + feedbackId;
                }
            });
        }
    </script>
</body>
</html>
