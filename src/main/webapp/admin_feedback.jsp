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

        <div class="row mb-4 align-items-center">
            <div class="col-md-6">
                <h2 class="fw-bold text-dark mb-1"><i class="bi bi-chat-left-heart-fill me-2 text-primary"></i>Quản Lý Đánh Giá</h2>
                <p class="text-muted mb-0">Xem, phê duyệt, ẩn hoặc phản hồi bình luận từ khách hàng.</p>
            </div>
        </div>

        <div class="row g-3 mb-4">
            <c:set var="total" value="0"/>
            <c:set var="shows" value="0"/>
            <c:set var="hides" value="0"/>
            <c:forEach var="f" items="${allFeedbacks}">
                <c:set var="total" value="${total + 1}"/>
                <c:if var="isShown" test="${f.status_fb == '1'}">
                    <c:set var="shows" value="${shows + 1}"/>
                </c:if>
                <c:if test="${!isShown}">
                    <c:set var="hides" value="${hides + 1}"/>
                </c:if>
            </c:forEach>

            <div class="col-6 col-lg-4">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-primary bg-opacity-10 text-primary rounded-3 me-3"><i class="bi bi-chat-square-text fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${total}</h4><small class="text-muted">Tổng số đánh giá</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-lg-4">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-success bg-opacity-10 text-success rounded-3 me-3"><i class="bi bi-eye fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${shows}</h4><small class="text-muted">Đang hiển thị công khai</small></div>
                    </div>
                </div>
            </div>
            <div class="col-6 col-lg-4">
                <div class="card shadow-sm p-3 bg-white rounded-3">
                    <div class="d-flex align-items-center">
                        <div class="p-3 bg-warning bg-opacity-10 text-warning rounded-3 me-3"><i class="bi bi-eye-slash fs-3"></i></div>
                        <div><h4 class="mb-0 fw-bold">${hides}</h4><small class="text-muted">Đang tạm ẩn</small></div>
                    </div>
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

    <script>
        $(document).ready(function() {
            $('#feedbackTable').DataTable({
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