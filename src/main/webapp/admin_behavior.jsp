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
        body { min-height: 100vh; background: #f5f7fb; margin: 0; }
        .main-content { margin-left: 250px; padding: 28px; min-height: 100vh; }
        .metric-card { border: 0; border-radius: 16px; box-shadow: 0 6px 18px rgba(17,24,39,.06); }
        .metric-icon { width: 42px; height: 42px; border-radius: 12px; display: inline-flex; align-items: center; justify-content: center; }
        .panel { border: 0; border-radius: 16px; box-shadow: 0 6px 18px rgba(17,24,39,.06); }
        .session-table td, .session-table th { vertical-align: middle; white-space: nowrap; }
        .session-table .customer { white-space: normal; min-width: 155px; }
        .sessions-table-viewport { max-height: min(68vh, 680px); overflow: auto; border: 1px solid #edf0f4; border-radius: 10px; }
        .session-table thead th { position: sticky; top: 0; z-index: 3; background: #f8f9fa; box-shadow: inset 0 -1px 0 #dee2e6; }
        .session-list-controls { position: sticky; top: 0; z-index: 4; background: #fff; padding-bottom: 12px; }
        .session-page-note { font-size: .85rem; color: #6b7280; }
        .session-detail-modal .modal-dialog { max-width: min(1500px, calc(100vw - 2rem)); }
        .session-detail-modal .modal-body { background: #f5f7fb; }
        .session-detail-modal .card { box-shadow: 0 3px 12px rgba(17,24,39,.05); }
        .session-detail-modal .timeline { max-height: 65vh; overflow-y: auto; padding-right: 6px; }
        .session-detail-modal .prediction-history { max-height: 65vh; overflow-y: auto; padding-right: 6px; }
        body.modal-open { padding-right: 0 !important; }
        .badge-browsing { background: #e8f0fe; color: #174ea6; }
        .badge-cart { background: #fff4e5; color: #9a5b00; }
        .badge-purchase { background: #e6f4ea; color: #137333; }
        .badge-unknown { background: #eceff1; color: #455a64; }
        .timeline { position: relative; padding-left: 24px; }
        .timeline:before { content: ''; position: absolute; left: 8px; top: 8px; bottom: 8px; width: 2px; background: #dee2e6; }
        .timeline-item { position: relative; padding: 0 0 18px 8px; }
        .timeline-item:before { content: ''; position: absolute; left: -21px; top: 6px; width: 10px; height: 10px; background: #0d6efd; border-radius: 50%; box-shadow: 0 0 0 3px #dbeafe; }
        .feature-grid { display: grid; grid-template-columns: repeat(2, minmax(0,1fr)); gap: 10px; }
        .feature-chip { background: #f8fafc; border: 1px solid #e5e7eb; border-radius: 10px; padding: 10px 12px; }
        .feature-chip .label { color: #6b7280; font-size: .76rem; margin-bottom: 2px; }
        .feature-chip .value { color: #111827; font-weight: 600; font-size: .9rem; }
        .technical-details { margin-top: 12px; }
        .technical-details summary { cursor: pointer; color: #0d6efd; font-size: .86rem; font-weight: 600; user-select: none; }
        .technical-box { background: #111827; color: #d1fae5; border-radius: 10px; padding: 12px; margin-top: 10px; font-size: .78rem; overflow-wrap: anywhere; }
        .technical-row { display: grid; grid-template-columns: minmax(130px, .8fr) minmax(0, 2fr); gap: 10px; padding: 5px 0; border-bottom: 1px solid rgba(255,255,255,.08); }
        .technical-row:last-child { border-bottom: 0; }
        .technical-key { color: #93c5fd; }
        .raw-json { white-space: pre-wrap; word-break: break-word; color: #d1fae5; margin: 0; max-height: 160px; overflow: auto; }
        .model-pill { font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace; font-size: .78rem; }
        @media (max-width: 992px) { .main-content { margin-left: 0; padding: 15px; } }
    </style>
</head>
<body>
<jsp:include page="/admin_layout/sidebar.jsp">
    <jsp:param name="active" value="behavior" />
</jsp:include>

<div class="main-content">
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
        <div>
            <h2 class="fw-bold mb-1"><i class="bi bi-diagram-3-fill text-primary me-2"></i>Phân tích hành vi khách hàng</h2>
            <p class="text-muted mb-0">StandardScaler + RBF SVM trên dữ liệu hành vi phiên truy cập.</p>
        </div>
        <div class="text-end">
            <div class="small text-muted">Mô hình đang chạy</div>
            <c:choose>
                <c:when test="${behaviorModelReady}">
                    <span class="badge text-bg-success model-pill">${behaviorModelVersion}</span>
                </c:when>
                <c:otherwise>
                    <span class="badge text-bg-danger">Mô hình chưa tải</span>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <c:if test="${!behaviorSchemaReady}">
        <div class="alert alert-danger">
            <strong>Cấu trúc dữ liệu hành vi chưa sẵn sàng.</strong> Kiểm tra ba bảng
            CustomerBehaviorSession, CustomerBehaviorEvent và CustomerBehaviorPrediction.
        </div>
    </c:if>

    <c:if test="${behaviorSchemaReady}">
        <div class="row g-3 mb-4">
            <div class="col-md-6 col-xl-3">
                <div class="card metric-card h-100"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div><div class="text-muted small">Tổng phiên</div><div class="fs-3 fw-bold">${summary.totalSessions}</div></div>
                        <span class="metric-icon bg-primary-subtle text-primary"><i class="bi bi-collection"></i></span>
                    </div>
                </div></div>
            </div>
            <div class="col-md-6 col-xl-3">
                <div class="card metric-card h-100"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div><div class="text-muted small">Nhãn đối chiếu: LƯỚT XEM</div><div class="fs-3 fw-bold">${summary.browsingPredictions}</div></div>
                        <span class="metric-icon bg-info-subtle text-info"><i class="bi bi-eye"></i></span>
                    </div>
                </div></div>
            </div>
            <div class="col-md-6 col-xl-3">
                <div class="card metric-card h-100"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div><div class="text-muted small">Nhãn đối chiếu: THÊM GIỎ CHƯA MUA</div><div class="fs-3 fw-bold">${summary.cartNoPurchasePredictions}</div></div>
                        <span class="metric-icon bg-warning-subtle text-warning"><i class="bi bi-cart-x"></i></span>
                    </div>
                </div></div>
            </div>
            <div class="col-md-6 col-xl-3">
                <div class="card metric-card h-100"><div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div><div class="text-muted small">Nhãn đối chiếu: XU HƯỚNG MUA</div><div class="fs-3 fw-bold">${summary.purchasePredictions}</div></div>
                        <span class="metric-icon bg-success-subtle text-success"><i class="bi bi-bag-check"></i></span>
                    </div>
                </div></div>
            </div>
        </div>

        <div class="card panel mb-4">
            <div class="card-body d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div>
                    <span class="fw-semibold">Phiên có mua thực tế:</span>
                    <span class="badge text-bg-success ms-1">${summary.actualPurchases}</span>
                    <span class="text-muted ms-3">Phiên đã có kết quả cuối:</span>
                    <span class="fw-semibold">${summary.finalizedSessions}</span>
                </div>
                <div class="small text-muted">
                    <c:choose>
                        <c:when test="${summary.liveMatchRate != null}">
                            Độ khớp theo dự đoán hợp lệ trước kết quả:
                            <strong><fmt:formatNumber value="${summary.liveMatchRate}" maxFractionDigits="1"/>%</strong>
                            (${summary.matchedFinalizedPredictions}/${summary.finalizedWithPrediction})
                        </c:when>
                        <c:otherwise>Chưa đủ phiên đã kết thúc để tính độ khớp demo.</c:otherwise>
                    </c:choose>
                    <br><span class="fst-italic">Với phiên có mua: chỉ dùng dự đoán mới nhất trước sự kiện PURCHASE đầu tiên. Dự đoán sau khi mua không được tính; nếu không có dự đoán trước mua thì phiên đó không vào mẫu số. Với phiên chưa mua: dùng dự đoán mới nhất và chỉ chấm khi phiên đã kết thúc (ngừng hoạt động 30 phút). Đây là số liệu online để kiểm tra hệ thống, không phải Accuracy offline của RetailRocket.</span>
                </div>
            </div>
        </div>

        <%-- BIỂU ĐỒ 2 (NV3.7, NV3.8): Tỷ lệ 3 phân nhóm hành vi khách hàng (Doughnut Chart + Polling 5s) --%>
        <div class="row g-3 mb-4">
            <div class="col-lg-5">
                <div class="card panel h-100 border-0">
                    <div class="card-header bg-white border-0 pt-4 px-4 d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0"><i class="bi bi-pie-chart-fill text-primary me-2"></i>Tỷ Lệ 3 Nhóm Hành Vi</h5>
                        <div class="d-flex align-items-center gap-2">
                            <button type="button" class="btn btn-sm btn-success rounded-pill px-2.5" id="behaviorPollToggle" onclick="toggleBehaviorPolling()">
                                <i class="bi bi-play-circle me-1"></i>Tự động cập nhật: BẬT
                            </button>
                            <button class="btn btn-sm btn-outline-primary rounded-pill px-2.5" onclick="refreshBehaviorChart()">
                                <i class="bi bi-arrow-clockwise me-1"></i>Làm mới
                            </button>
                        </div>
                    </div>
                    <div class="card-body d-flex flex-column align-items-center justify-content-center p-4">
                        <div style="position: relative; height: 260px; width: 100%; max-width: 320px;">
                            <canvas id="behaviorDoughnutChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-lg-7">
                <div class="card panel h-100 border-0">
                    <div class="card-header bg-white border-0 pt-4 px-4">
                        <h5 class="fw-bold mb-1"><i class="bi bi-lightbulb-fill text-warning me-2"></i>Phân Tích Chuyển Đổi & Ý Nghĩa SVM V4D</h5>
                        <div class="text-muted small">Mô hình RBF SVM phân tách phiên người dùng thành 3 trạng thái hành vi chuẩn RetailRocket.</div>
                    </div>
                    <div class="card-body p-4">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border-start border-primary border-4 h-100">
                                    <div class="text-primary fw-bold mb-1"><i class="bi bi-eye me-1"></i>LƯỚT XEM</div>
                                    <div class="fs-4 fw-bold text-dark" id="statBrowsing">${summary.browsingPredictions}</div>
                                    <div class="small text-muted mt-1">Khách xem sản phẩm, tỷ lệ chuyển đổi thấp, cần gợi ý sản phẩm liên quan.</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border-start border-warning border-4 h-100">
                                    <div class="text-warning fw-bold mb-1"><i class="bi bi-cart-x me-1"></i>THÊM GIỎ CHƯA MUA</div>
                                    <div class="fs-4 fw-bold text-dark" id="statCartNoPurchase">${summary.cartNoPurchasePredictions}</div>
                                    <div class="small text-muted mt-1">Khách đang đắn đo, có ý định mua cao, cần kích hoạt khuyến mãi / flash sale.</div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 bg-light border-start border-success border-4 h-100">
                                    <div class="text-success fw-bold mb-1"><i class="bi bi-bag-check me-1"></i>XU HƯỚNG MUA</div>
                                    <div class="fs-4 fw-bold text-dark" id="statPurchase">${summary.purchasePredictions}</div>
                                    <div class="small text-muted mt-1">Khách hàng chốt đơn hoặc hành vi chuẩn bị thanh toán, ưu tiên hỗ trợ vận chuyển.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="card panel mb-4">
            <div class="card-header bg-white border-0 pt-4 px-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                    <div><h5 class="fw-bold mb-1">Các phiên gần nhất</h5><div class="text-muted small">Danh sách có vùng cuộn riêng; chi tiết phiên mở trong cửa sổ riêng. Thời gian UTC+7.</div></div>
                    <form method="get" action="${pageContext.request.contextPath}/admin/behavior" class="d-flex gap-2">
                        <select name="prediction" class="form-select form-select-sm" onchange="this.form.submit()">
                            <option value="ALL" ${predictionFilter == 'ALL' ? 'selected' : ''}>Tất cả nhãn đối chiếu</option>
                            <option value="BROWSING" ${predictionFilter == 'BROWSING' ? 'selected' : ''}>Lướt xem</option>
                            <option value="CART_NO_PURCHASE" ${predictionFilter == 'CART_NO_PURCHASE' ? 'selected' : ''}>Thêm giỏ chưa mua</option>
                            <option value="PURCHASE" ${predictionFilter == 'PURCHASE' ? 'selected' : ''}>Xu hướng mua</option>
                        </select>
                    </form>
                </div>
            </div>
            <div class="card-body pt-3">
                <div class="session-list-controls d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                    <div id="sessionsPageInfo" class="session-page-note" aria-live="polite">Đang tải danh sách phiên...</div>
                    <div class="d-flex align-items-center gap-2">
                        <label for="sessionsPageSize" class="small text-muted mb-0">Hiển thị</label>
                        <select id="sessionsPageSize" class="form-select form-select-sm" style="width:auto">
                            <option value="20" selected>20 phiên</option>
                            <option value="30">30 phiên</option>
                        </select>
                        <button type="button" id="sessionsPrevPage" class="btn btn-sm btn-outline-secondary"><i class="bi bi-chevron-left"></i> Trước</button>
                        <span id="sessionsPageCounter" class="small text-muted text-nowrap">1 / 1</span>
                        <button type="button" id="sessionsNextPage" class="btn btn-sm btn-outline-secondary">Sau <i class="bi bi-chevron-right"></i></button>
                    </div>
                </div>
                <div class="sessions-table-viewport" id="sessionsTableViewport" tabindex="0" aria-label="Danh sách phiên có thể cuộn độc lập">
                    <table class="table table-hover session-table align-middle">
                        <thead class="table-light">
                        <tr>
                            <th>Phiên</th><th>Khách hàng</th><th>Lượt xem</th><th>Thêm giỏ</th><th>Xóa khỏi giỏ</th>
                            <th>Dự đoán đối chiếu</th><th>Nguồn</th><th>Kết quả quan sát</th><th>So khớp</th><th>Hoạt động cuối</th><th></th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="s" items="${sessions}">
                            <tr class="${selectedSession != null && selectedSession.sessionId == s.sessionId ? 'table-primary' : ''}" data-session-row="true" data-session-id="${s.sessionId}">
                                <td><strong>Phiên ${s.sessionId}</strong></td>
                                <td class="customer">${s.customerDisplay}</td>
                                <td>${s.viewCount}</td>
                                <td>${s.addToCartCount}</td>
                                <td>${s.removeFromCartCount}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.latestPrediction == 'BROWSING'}"><span class="badge badge-browsing">LƯỚT XEM</span></c:when>
                                        <c:when test="${s.latestPrediction == 'CART_NO_PURCHASE'}"><span class="badge badge-cart">THÊM GIỎ CHƯA MUA</span></c:when>
                                        <c:when test="${s.latestPrediction == 'PURCHASE'}"><span class="badge badge-purchase">XU HƯỚNG MUA</span></c:when>
                                        <c:otherwise><span class="badge badge-unknown">Chưa dự đoán</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.inferenceSource == 'PYTHON_API'}">
                                            <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded-pill font-monospace" style="font-size: 11px;">PYTHON_API</span>
                                        </c:when>
                                        <c:when test="${s.inferenceSource == 'IN_JVM_FALLBACK'}">
                                            <span class="badge bg-warning-subtle text-warning border border-warning-subtle rounded-pill font-monospace" style="font-size: 11px;">FALLBACK</span>
                                        </c:when>
                                        <c:when test="${s.inferenceSource == 'IN_JVM'}">
                                            <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle rounded-pill font-monospace" style="font-size: 11px;">IN_JVM</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small">—</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.observedLabel == 'PURCHASE'}"><span class="badge badge-purchase">ĐÃ MUA</span></c:when>
                                        <c:when test="${s.observedLabel == 'CART_NO_PURCHASE'}"><span class="badge badge-cart">ĐÃ THÊM GIỎ, CHƯA MUA</span></c:when>
                                        <c:otherwise><span class="badge badge-browsing">CHỈ LƯỚT XEM</span></c:otherwise>
                                    </c:choose>
                                    <c:if test="${!s.finalized}"><span class="text-muted small ms-1">(đang diễn ra)</span></c:if>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.predictionMatchesOutcome == true}"><span class="text-success"><i class="bi bi-check-circle-fill"></i> Đúng</span></c:when>
                                        <c:when test="${s.predictionMatchesOutcome == false}"><span class="text-danger"><i class="bi bi-x-circle-fill"></i> Sai</span></c:when>
                                        <c:otherwise><span class="text-muted">Chưa chốt</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td><fmt:formatDate value="${s.lastActivityAt}" pattern="dd/MM/yyyy HH:mm:ss"/></td>
                                <td>
                                    <a class="btn btn-sm btn-outline-primary session-detail-link" href="${pageContext.request.contextPath}/admin/behavior?prediction=${predictionFilter}&sessionId=${s.sessionId}">
                                        Chi tiết
                                    </a>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty sessions}">
                            <tr class="empty-session-row"><td colspan="10" class="text-center text-muted py-4">Không có phiên phù hợp với bộ lọc.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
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

    // Keep the session list compact: 20 or 30 rows per page, with its own scroll area.
    const tableBody = document.querySelector('.session-table tbody');
    const viewport = document.getElementById('sessionsTableViewport');
    const pageSizeSelect = document.getElementById('sessionsPageSize');
    const pageInfo = document.getElementById('sessionsPageInfo');
    const pageCounter = document.getElementById('sessionsPageCounter');
    const prevButton = document.getElementById('sessionsPrevPage');
    const nextButton = document.getElementById('sessionsNextPage');
    const query = new URLSearchParams(window.location.search);
    let currentPage = 1;
    const sessionRows = tableBody
        ? Array.from(tableBody.querySelectorAll('tr[data-session-row="true"]'))
        : [];
    const emptyRow = tableBody ? tableBody.querySelector('.empty-session-row') : null;

    function renderSessionsPage(resetScroll) {
        if (!pageSizeSelect || !pageInfo || !pageCounter || !prevButton || !nextButton) return;
        const pageSize = Number(pageSizeSelect.value) || 20;
        const total = sessionRows.length;
        const totalPages = Math.max(1, Math.ceil(total / pageSize));
        currentPage = Math.min(Math.max(currentPage, 1), totalPages);
        const start = (currentPage - 1) * pageSize;
        const end = Math.min(start + pageSize, total);

        sessionRows.forEach(function (row, index) {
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
                backgroundColor: ['#0d6efd', '#ffc107', '#198754', '#6c757d'],
                hoverOffset: 6,
                borderWidth: 2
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
                        legend: { position: 'bottom' }
                    },
                    cutout: '68%'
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
