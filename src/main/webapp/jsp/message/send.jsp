<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>发送消息 - 校园失物招领平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 图标 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        body {
            padding-top: 70px; /* 为固定导航栏留出空间 */
        }

        .send-container {
            max-width: 800px;
            margin: 30px auto;
            padding: 40px;
            background-color: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0,0,0,0.08);
        }

        .form-icon {
            font-size: 4rem;
            color: #2575fc;
            margin-bottom: 20px;
        }

        .required::after {
            content: " *";
            color: red;
        }

        /* 返回按钮区域 */
        .back-button-container {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            padding: 15px 0;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        /* 取消按钮使用原本的 btn-outline-secondary 样式 */
        .btn-outline-secondary {
            border-color: #6c757d;
            color: #6c757d;
        }

        .btn-outline-secondary:hover {
            background-color: #6c757d;
            color: white;
        }

        /* 表单元素统一样式 */
        .form-label {
            display: flex;
            align-items: center;
            margin-bottom: 8px;
            font-weight: 500;
            color: #2c3e50;
            min-height: 24px;
        }

        .form-label i {
            margin-right: 6px;
            font-size: 1rem;
            width: 20px;
            text-align: center;
        }

        .form-control, .form-select {
            height: 45px;
            padding: 10px 12px;
            border-radius: 8px;
            border: 1px solid #dee2e6;
        }

        .form-control:focus, .form-select:focus {
            border-color: #2575fc;
            box-shadow: 0 0 0 0.25rem rgba(37, 117, 252, 0.25);
        }

        textarea.form-control {
            min-height: 150px;
            resize: vertical;
        }

        .form-text {
            margin-top: 5px;
            font-size: 0.875rem;
            color: #6c757d;
            min-height: 20px;
        }

        /* 统一按钮样式 */
        .send-container .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 45px;
            padding: 10px 20px;
        }

        .send-container .btn i {
            font-size: 1rem;
            margin-right: 6px;
        }

        /* 接收者和物品信息卡片 */
        .info-card {
            background: linear-gradient(135deg, rgba(37, 117, 252, 0.05) 0%, rgba(106, 17, 203, 0.05) 100%);
            border-left: 4px solid #2575fc;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }

        .info-card h5 {
            margin-bottom: 10px;
            color: #2c3e50;
        }

        .info-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .info-text {
            font-size: 1rem;
            color: #495057;
            font-weight: 500;
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .send-container {
                padding: 20px;
                margin: 15px auto;
            }

            .btn {
                width: 100%;
                margin-bottom: 10px;
            }

            .d-flex.justify-content-end {
                flex-direction: column;
            }

            .info-content {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "messages");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 返回按钮区域 -->
<div class="container-fluid py-3">
    <div class="container">
        <div class="back-button-container">
            <a href="javascript:history.back()" class="btn btn-outline-secondary">
                <i class="fas fa-arrow-left me-2"></i> 返回上一页
            </a>
        </div>
    </div>
</div>

<div class="container">
    <div class="send-container">
        <div class="text-center mb-4">
            <div class="form-icon">
                <i class="fas fa-paper-plane"></i>
            </div>
            <h2>发送消息</h2>
            <p class="text-muted">发送消息给物品发布者</p>
        </div>

        <!-- 显示错误信息 -->
        <c:if test="${not empty error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i>
                    ${error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- 接收者信息展示 -->
        <c:if test="${not empty param.receiverId}">
            <div class="info-card">
                <h5><i class="fas fa-user me-2"></i>发送给</h5>
                <div class="info-content">
                    <div class="info-text">
                        <c:choose>
                            <%-- 优先使用Servlet传递的receiver对象 --%>
                            <c:when test="${not empty receiver and not empty receiver.username}">
                                ${receiver.username}
                                <span class="text-muted ms-2">(ID: ${param.receiverId})</span>
                            </c:when>
                            <%-- 其次使用URL参数中的receiverName --%>
                            <c:when test="${not empty param.receiverName}">
                                ${param.receiverName}
                                <span class="text-muted ms-2">(ID: ${param.receiverId})</span>
                            </c:when>
                            <%-- 最后只显示ID --%>
                            <c:otherwise>
                                用户 (ID: ${param.receiverId})
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:if>

        <!-- 相关物品信息（如果有） -->
        <c:if test="${not empty param.itemId}">
            <div class="info-card">
                <h5><i class="fas fa-box me-2"></i>相关物品</h5>
                <div class="info-content">
                    <div class="info-text">
                            ${param.itemTitle}
                    </div>
                </div>
            </div>
        </c:if>

        <form id="messageForm" method="post" action="${pageContext.request.contextPath}/messages/send">
            <!-- 接收者ID（自动从详情页获取） -->
            <input type="hidden" name="receiverId" id="receiverId" value="${param.receiverId}">

            <!-- 相关物品信息（如果有） -->
            <c:if test="${not empty param.itemId}">
                <input type="hidden" name="itemId" value="${param.itemId}">
            </c:if>

            <!-- 消息标题 -->
            <div class="mb-3">
                <label for="title" class="form-label required">
                    <i class="fas fa-heading"></i> 消息标题
                </label>
                <input type="text" class="form-control" id="title" name="title"
                       placeholder="请输入消息标题" required maxlength="100"
                       value="${not empty param.itemTitle ? '关于' += param.itemTitle += '的咨询' : ''}">
                <div class="form-text">请简要概括消息内容</div>
            </div>

            <!-- 消息内容 -->
            <div class="mb-4">
                <label for="content" class="form-label required">
                    <i class="fas fa-align-left"></i> 消息内容
                </label>
                <textarea class="form-control" id="content" name="content"
                          rows="8" placeholder="请输入详细的消息内容..." required maxlength="1000"></textarea>
                <div class="form-text d-flex justify-content-between">
                    <span>请详细描述您的问题或信息</span>
                    <span><span id="charCount">0</span>/1000</span>
                </div>
            </div>

            <!-- 按钮组 - 取消按钮使用原本的样式 -->
            <div class="d-flex justify-content-end gap-3">
                <button type="submit" class="btn btn-primary" id="submitBtn">
                    <i class="fas fa-paper-plane me-1"></i> 发送消息
                </button>
            </div>
        </form>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    $(document).ready(function() {
        // 字符计数
        $('#content').on('input', function() {
            const length = $(this).val().length;
            $('#charCount').text(length);

            // 禁用提交按钮如果超过限制
            if (length > 1000) {
                $('#submitBtn').prop('disabled', true).html('<i class="fas fa-exclamation-triangle me-1"></i> 内容过长');
            } else {
                $('#submitBtn').prop('disabled', false).html('<i class="fas fa-paper-plane me-1"></i> 发送消息');
            }
        });

        // 表单验证和提交
        $('#messageForm').on('submit', function(e) {
            e.preventDefault();

            const receiverId = $('#receiverId').val();
            const title = $('#title').val().trim();
            const content = $('#content').val().trim();

            // 验证接收者ID
            if (!receiverId || isNaN(receiverId)) {
                showAlert('请选择有效的接收者', 'error');
                return false;
            }

            // 验证标题
            if (!title) {
                showAlert('请填写消息标题', 'error');
                $('#title').focus();
                return false;
            }

            // 验证内容
            if (!content) {
                showAlert('请填写消息内容', 'error');
                $('#content').focus();
                return false;
            }

            if (content.length > 1000) {
                showAlert('消息内容不能超过1000个字符', 'error');
                return false;
            }

            // 显示发送中状态
            const submitBtn = $('#submitBtn');
            const originalText = submitBtn.html();
            submitBtn.html('<i class="fas fa-spinner fa-spin me-1"></i> 发送中...');
            submitBtn.prop('disabled', true);

            // 获取表单数据
            const formData = $(this).serialize();

            // 发送AJAX请求
            $.ajax({
                url: '${pageContext.request.contextPath}/messages/send',
                type: 'POST',
                data: formData,
                success: function(response) {
                    let result;
                    try {
                        result = typeof response === 'string' ? JSON.parse(response) : response;
                    } catch (e) {
                        console.error('解析响应失败:', e);
                        showAlert('服务器响应格式错误', 'error');
                        submitBtn.html(originalText);
                        submitBtn.prop('disabled', false);
                        return;
                    }

                    if (result.success) {
                        // 显示成功弹窗
                        showSuccessModal();
                    } else {
                        showAlert('发送失败：' + result.message, 'error');
                        submitBtn.html(originalText);
                        submitBtn.prop('disabled', false);
                    }
                },
                error: function(xhr, status, error) {
                    console.error('发送失败:', error);
                    showAlert('发送失败，请检查网络连接', 'error');
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                }
            });
        });

        // 显示成功弹窗
        function showSuccessModal() {
            const modalHtml = `
        <div class="modal fade" id="successModal" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header border-0">
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body text-center py-4">
                        <div class="mb-4">
                            <i class="fas fa-check-circle fa-4x text-success"></i>
                        </div>
                        <h4 class="mb-3">消息发送成功！</h4>
                        <p class="text-muted mb-4">您的消息已成功发送给对方</p>
                        <p class="text-muted small mb-0">3秒后自动返回物品详情页面...</p>
                    </div>
                    <div class="modal-footer border-0 justify-content-center">
                        <c:choose>
                            <c:when test="${not empty param.itemId}">
                                <a href="${pageContext.request.contextPath}/item/detail?id=${param.itemId}" class="btn btn-primary">
                                    <i class="fas fa-arrow-left me-1"></i> 立即返回物品详情
                                </a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/messages/inbox" class="btn btn-primary">
                                    <i class="fas fa-inbox me-1"></i> 返回消息列表
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    `;

            $('body').append(modalHtml);
            const successModal = new bootstrap.Modal(document.getElementById('successModal'));
            successModal.show();

            // 3秒后自动跳转
            setTimeout(() => {
                <c:choose>
                <c:when test="${not empty param.itemId}">
                window.location.href = '${pageContext.request.contextPath}/item/detail?id=${param.itemId}';
                </c:when>
                <c:otherwise>
                window.location.href = '${pageContext.request.contextPath}/messages/inbox';
                </c:otherwise>
                </c:choose>
            }, 3000);

            // 模态框隐藏时移除
            $('#successModal').on('hidden.bs.modal', function() {
                $(this).remove();
            });
        }

        // 显示提示消息
        function showAlert(message, type) {
            $('.alert-dynamic').remove();

            const alertClass = type === 'success' ? 'alert-success' : 'alert-danger';
            const alertHtml = `
                <div class="alert alert-dynamic \${alertClass} alert-dismissible fade show" role="alert">
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    <i class="fas \${type === 'success' ? 'fa-check-circle' : 'fa-exclamation-circle'} me-2"></i>
                    \${message}
                </div>
            `;

            $('.send-container').prepend(alertHtml);

            // 3秒后自动关闭
            setTimeout(() => {
                $('.alert-dynamic').alert('close');
            }, 3000);
        }

        // 如果有错误参数，显示提示
        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.has('error')) {
            showAlert(decodeURIComponent(urlParams.get('error')), 'error');
        }
    });

    // 取消发送
    function cancelSend() {
        const itemId = new URLSearchParams(window.location.search).get('itemId');
        if (itemId) {
            window.location.href = '${pageContext.request.contextPath}/item/detail?id=' + itemId;
        } else {
            window.history.back();
        }
    }
</script>
</body>
</html>