<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>消息管理 - 校园失物招领平台</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>

    <style>
        /* 消息样式 */
        .message-unread {
            background-color: #f0f9ff !important;
            font-weight: 500;
        }

        .message-read {
            background-color: #f8f9fa !important;
        }

        .badge-unread {
            background-color: #dc3545 !important;
        }

        .badge-read {
            background-color: #28a745 !important;
        }

        /* 表格样式修复 */
        .fixed-table {
            table-layout: fixed;
            width: 100%;
        }

        .fixed-table th, .fixed-table td {
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            vertical-align: middle;
        }

        /* 列宽设置 */
        .col-checkbox { width: 40px; }
        .col-id { width: 60px; }
        .col-sender { width: 120px; }
        .col-receiver { width: 120px; }
        .col-title { width: 150px; }
        .col-content { width: 200px; }
        .col-item { width: 100px; }
        .col-status { width: 70px; }
        .col-time { width: 150px; }
        .col-actions { width: 120px; }

        /* 内容预览样式 */
        .message-preview {
            max-width: 200px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            cursor: pointer;
        }

        .message-preview:hover {
            white-space: normal;
            overflow: visible;
            background-color: #fff;
            position: absolute;
            z-index: 100;
            padding: 5px;
            border: 1px solid #ddd;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            max-width: 400px;
        }

        /* 操作按钮组 */
        .btn-group-xs {
            display: flex;
            flex-wrap: nowrap;
        }

        .btn-group-xs > .btn {
            padding: 0.25rem 0.5rem;
            font-size: 0.75rem;
        }

        /* 用户信息显示 */
        .user-info {
            display: flex;
            flex-direction: column;
            line-height: 1.2;
        }

        .user-name {
            font-weight: 500;
        }

        .user-id {
            font-size: 0.75rem;
            color: #6c757d;
        }

        /* 筛选器样式修复 */
        .filter-row .col-md-3,
        .filter-row .col-md-2,
        .filter-row .col-md-1 {
            margin-bottom: 0.5rem;
        }

        /* 批量操作栏 */
        .batch-actions {
            background-color: #f8f9fa;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
            border: 1px solid #dee2e6;
        }

        /* 内容预览悬停效果 */
        .message-preview.expanded {
            white-space: normal;
            overflow: visible;
            background-color: #fff;
            position: absolute;
            z-index: 100;
            padding: 5px;
            border: 1px solid #ddd;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            max-width: 400px;
        }
    </style>
</head>
<body class="admin-page">
<!-- 管理员头部导航栏 -->
<%@ include file="../admin_components/admin_header.jsp" %>

<!-- 侧边栏 -->
<c:set var="active" value="messages" scope="request" />
<%@ include file="../admin_components/admin_sidebar.jsp" %>

<!-- 主内容区域 -->
<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-envelope"></i> 消息管理
                    </h1>
                    <p class="page-subtitle">管理系统用户间的消息通信</p>
                </div>
                <div>
                    <span class="badge bg-primary stat-badge">共 ${totalMessages} 条消息</span>
                    <span class="badge bg-danger stat-badge ms-2">未读: ${unreadCount}</span>
                </div>
            </div>
        </div>

        <!-- 搜索和筛选栏 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-filter me-2"></i>筛选条件</h5>
            </div>
            <div class="card-body">
                <form method="get" action="${pageContext.request.contextPath}/admin/messages" class="row g-3 filter-row">
                    <div class="col-12 col-md-3">
                        <label class="form-label small">搜索内容</label>
                        <input type="text" class="form-control form-control-sm" name="search"
                               value="${searchKeyword}" placeholder="标题或内容">
                    </div>
                    <div class="col-12 col-md-2">
                        <label class="form-label small">发送者</label>
                        <input type="text" class="form-control form-control-sm" name="sender"
                               value="${senderFilter}" placeholder="用户名">
                    </div>
                    <div class="col-12 col-md-2">
                        <label class="form-label small">接收者</label>
                        <input type="text" class="form-control form-control-sm" name="receiver"
                               value="${receiverFilter}" placeholder="用户名">
                    </div>
                    <div class="col-12 col-md-2">
                        <label class="form-label small">状态</label>
                        <select class="form-select form-select-sm" name="readStatus">
                            <option value="">所有状态</option>
                            <option value="unread" ${readStatus == 'unread' ? 'selected' : ''}>未读</option>
                            <option value="read" ${readStatus == 'read' ? 'selected' : ''}>已读</option>
                        </select>
                    </div>
                    <div class="col-12 col-md-2 d-flex align-items-end">
                        <button type="submit" class="btn btn-primary btn-sm w-100">
                            <i class="fas fa-search me-1"></i> 搜索
                        </button>
                    </div>
                    <div class="col-12 col-md-1 d-flex align-items-end">
                        <a href="${pageContext.request.contextPath}/admin/messages" class="btn btn-outline-secondary btn-sm w-100">
                            <i class="fas fa-redo"></i>
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- 消息提示 -->
        <c:if test="${not empty param.msg}">
            <div class="alert alert-success alert-dismissible fade show d-flex align-items-center" role="alert">
                <i class="fas fa-check-circle me-2"></i>
                <div>${param.msg}</div>
                <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i>
                <div>${param.error}</div>
                <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- 批量操作栏 -->
        <div class="batch-actions">
            <div class="row align-items-center">
                <div class="col-md-6 mb-2 mb-md-0">
                    <div class="form-check d-inline-block me-3">
                        <input class="form-check-input" type="checkbox" id="selectAll">
                        <label class="form-check-label" for="selectAll">全选</label>
                    </div>
                    <span id="selectedCount" class="badge bg-info">已选择 0 项</span>
                </div>
                <div class="col-md-6 text-md-end">
                    <div class="btn-group">
                        <button type="button" class="btn btn-danger btn-sm" id="deleteSelectedBtn">
                            <i class="fas fa-trash me-1"></i> 批量删除
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- 消息表格 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i>消息列表</h5>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover fixed-table mb-0">
                        <thead class="table-light">
                        <tr>
                            <th class="col-checkbox text-center">选择</th>
                            <th class="col-id">ID</th>
                            <th class="col-sender">发送者</th>
                            <th class="col-receiver">接收者</th>
                            <th class="col-title">标题</th>
                            <th class="col-content">内容</th>
                            <th class="col-item">物品</th>
                            <th class="col-status">状态</th>
                            <th class="col-time">时间</th>
                            <th class="col-actions">操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="message" items="${messages}">
                            <tr class="${message.isRead == 0 ? 'message-unread' : 'message-read'}">
                                <td class="text-center">
                                    <input type="checkbox" class="message-checkbox" value="${message.messageId}">
                                </td>
                                <td class="col-id">${message.messageId}</td>
                                <td class="col-sender">
                                    <div class="user-info">
                                        <span class="user-name">${message.fromUserName}</span>
                                        <span class="user-id">ID: ${message.fromUserId}</span>
                                    </div>
                                </td>
                                <td class="col-receiver">
                                    <div class="user-info">
                                        <span class="user-name">${message.toUserName}</span>
                                        <span class="user-id">ID: ${message.toUserId}</span>
                                    </div>
                                </td>
                                <td class="col-title" title="${message.title}">${message.title}</td>
                                <td class="col-content">
                                    <div class="message-preview" title="${message.content}">
                                            ${message.content}
                                    </div>
                                </td>
                                <td class="col-item">
                                    <c:choose>
                                        <c:when test="${message.itemId > 0}">
                                            <span class="badge bg-info">${message.itemTitle}</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">无</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="col-status">
                                    <c:choose>
                                        <c:when test="${message.isRead == 0}">
                                            <span class="badge badge-unread rounded-pill">未读</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-read rounded-pill">已读</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="col-time">
                                    <small class="text-muted">${message.formattedCreateTime}</small>
                                </td>
                                <td class="col-actions">
                                    <div class="btn-group btn-group-xs" role="group">
                                        <button type="button" class="btn btn-outline-info btn-sm"
                                                data-bs-toggle="modal" data-bs-target="#messageDetailModal${message.messageId}"
                                                title="查看详情">
                                            <i class="fas fa-eye"></i>
                                        </button>

                                        <c:choose>
                                            <c:when test="${message.isRead == 0}">
                                                <a href="${pageContext.request.contextPath}/admin/messages?action=markRead&id=${message.messageId}"
                                                   class="btn btn-outline-success btn-sm"
                                                   onclick="return confirm('标记为已读？')"
                                                   title="标记已读">
                                                    <i class="fas fa-check"></i>
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="${pageContext.request.contextPath}/admin/messages?action=markUnread&id=${message.messageId}"
                                                   class="btn btn-outline-warning btn-sm"
                                                   onclick="return confirm('标记为未读？')"
                                                   title="标记未读">
                                                    <i class="fas fa-times"></i>
                                                </a>
                                            </c:otherwise>
                                        </c:choose>

                                        <a href="${pageContext.request.contextPath}/admin/messages?action=delete&id=${message.messageId}"
                                           class="btn btn-outline-danger btn-sm"
                                           onclick="return confirm('确定要删除这条消息吗？')"
                                           title="删除">
                                            <i class="fas fa-trash"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>

                        <c:if test="${empty messages}">
                            <tr>
                                <td colspan="10" class="text-center py-5">
                                    <div class="text-muted mb-3">
                                        <i class="fas fa-envelope-open fa-3x opacity-25"></i>
                                    </div>
                                    <h5 class="text-muted">暂无消息数据</h5>
                                    <p class="text-muted small">尝试修改筛选条件或发送一条新消息</p>
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- 分页 -->
                <c:if test="${totalPages > 1}">
                    <div class="card-footer">
                        <nav aria-label="消息分页" class="d-flex justify-content-between align-items-center">
                            <div class="text-muted small">
                                显示第 ${(currentPage-1)*pageSize+1} 到 ${currentPage*pageSize > totalMessages ? totalMessages : currentPage*pageSize} 条，
                                共 ${totalMessages} 条消息
                            </div>
                            <ul class="pagination mb-0">
                                <!-- 上一页 -->
                                <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                    <a class="page-link"
                                       href="${pageContext.request.contextPath}/admin/messages?page=${currentPage-1}&search=${searchKeyword}&sender=${senderFilter}&receiver=${receiverFilter}&readStatus=${readStatus}">
                                        <i class="fas fa-chevron-left"></i>
                                    </a>
                                </li>

                                <!-- 页码 -->
                                <c:forEach begin="1" end="${totalPages}" var="i">
                                    <c:if test="${i == 1 || i == totalPages || (i >= currentPage-2 && i <= currentPage+2)}">
                                        <li class="page-item ${i == currentPage ? 'active' : ''}">
                                            <a class="page-link"
                                               href="${pageContext.request.contextPath}/admin/messages?page=${i}&search=${searchKeyword}&sender=${senderFilter}&receiver=${receiverFilter}&readStatus=${readStatus}">
                                                    ${i}
                                            </a>
                                        </li>
                                    </c:if>
                                    <c:if test="${i == currentPage-3 && i > 1}">
                                        <li class="page-item disabled"><span class="page-link">...</span></li>
                                    </c:if>
                                    <c:if test="${i == currentPage+3 && i < totalPages}">
                                        <li class="page-item disabled"><span class="page-link">...</span></li>
                                    </c:if>
                                </c:forEach>

                                <!-- 下一页 -->
                                <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                    <a class="page-link"
                                       href="${pageContext.request.contextPath}/admin/messages?page=${currentPage+1}&search=${searchKeyword}&sender=${senderFilter}&receiver=${receiverFilter}&readStatus=${readStatus}">
                                        <i class="fas fa-chevron-right"></i>
                                    </a>
                                </li>
                            </ul>
                        </nav>
                    </div>
                </c:if>
            </div>
        </div>
    </div>

</div>

<!-- 消息详情模态框 -->
<c:forEach var="message" items="${messages}">
    <div class="modal fade" id="messageDetailModal${message.messageId}" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">
                        <i class="fas fa-envelope-open-text me-2"></i>消息详情
                        <span class="badge bg-secondary ms-2">ID: ${message.messageId}</span>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="card mb-3">
                                <div class="card-header bg-info text-white">
                                    <h6 class="mb-0"><i class="fas fa-user-edit me-2"></i>发送者信息</h6>
                                </div>
                                <div class="card-body">
                                    <div class="d-flex align-items-center">
                                        <div class="me-3">
                                            <i class="fas fa-user-circle fa-2x text-info"></i>
                                        </div>
                                        <div>
                                            <h5 class="mb-1">${message.fromUserName}</h5>
                                            <p class="text-muted mb-0">用户ID: ${message.fromUserId}</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="card mb-3">
                                <div class="card-header bg-success text-white">
                                    <h6 class="mb-0"><i class="fas fa-user me-2"></i>接收者信息</h6>
                                </div>
                                <div class="card-body">
                                    <div class="d-flex align-items-center">
                                        <div class="me-3">
                                            <i class="fas fa-user-circle fa-2x text-success"></i>
                                        </div>
                                        <div>
                                            <h5 class="mb-1">${message.toUserName}</h5>
                                            <p class="text-muted mb-0">用户ID: ${message.toUserId}</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card mb-3">
                        <div class="card-header bg-primary text-white">
                            <h6 class="mb-0"><i class="fas fa-info-circle me-2"></i>消息详情</h6>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="form-label text-muted">消息标题</label>
                                    <div class="border rounded p-2 bg-light">${message.title}</div>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="form-label text-muted">相关物品</label>
                                    <div>
                                        <c:choose>
                                            <c:when test="${message.itemId > 0}">
                                                <span class="badge bg-info fs-6">${message.itemTitle}</span>
                                                <small class="text-muted d-block mt-1">物品ID: ${message.itemId}</small>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary fs-6">无关联物品</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-muted">消息内容</label>
                                <div class="border rounded p-3 bg-light min-h-100">
                                        ${message.content}
                                </div>
                            </div>

                            <div class="row">
                                <div class="col-md-6">
                                    <label class="form-label text-muted">状态</label>
                                    <div>
                                        <c:choose>
                                            <c:when test="${message.isRead == 0}">
                                                    <span class="badge badge-unread fs-6 rounded-pill px-3 py-2">
                                                        <i class="fas fa-envelope me-1"></i> 未读
                                                    </span>
                                            </c:when>
                                            <c:otherwise>
                                                    <span class="badge badge-read fs-6 rounded-pill px-3 py-2">
                                                        <i class="fas fa-envelope-open me-1"></i> 已读
                                                    </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label text-muted">发送时间</label>
                                    <div class="fs-5">
                                        <i class="fas fa-clock text-muted me-2"></i>
                                            ${message.formattedCreateTime}
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i> 关闭
                    </button>
                    <c:if test="${message.isRead == 0}">
                        <a href="${pageContext.request.contextPath}/admin/messages?action=markRead&id=${message.messageId}"
                           class="btn btn-success">
                            <i class="fas fa-check me-1"></i> 标记为已读
                        </a>
                    </c:if>
                    <a href="${pageContext.request.contextPath}/admin/messages?action=delete&id=${message.messageId}"
                       class="btn btn-danger"
                       onclick="return confirm('确定要删除这条消息吗？')">
                        <i class="fas fa-trash me-1"></i> 删除消息
                    </a>
                </div>
            </div>
        </div>
    </div>
</c:forEach>

<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- Bootstrap Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    $(document).ready(function() {
        // 自动关闭警告框
        setTimeout(function() {
            $('.alert').alert('close');
        }, 5000);

        // 全选功能
        $('#selectAll').click(function() {
            var isChecked = $(this).prop('checked');
            $('.message-checkbox').prop('checked', isChecked);
            updateSelectedCount();
        });

        // 单个复选框点击
        $('.message-checkbox').click(function() {
            updateSelectedCount();

            // 如果所有复选框都被选中，则选中全选复选框
            var allChecked = $('.message-checkbox').length === $('.message-checkbox:checked').length;
            $('#selectAll').prop('checked', allChecked);
        });

        // 更新选中计数
        function updateSelectedCount() {
            var count = $('.message-checkbox:checked').length;
            $('#selectedCount').text('已选择 ' + count + ' 项');
        }


        // 批量删除
        $('#deleteSelectedBtn').click(function() {
            var selectedIds = getSelectedMessageIds();
            if (selectedIds.length === 0) {
                alert('请先选择消息');
                return;
            }

            if (confirm('确定要删除选中的 ' + selectedIds.length + ' 条消息吗？此操作不可恢复！')) {
                batchOperation('delete', selectedIds);
            }
        });

        // 获取选中的消息ID
        function getSelectedMessageIds() {
            var ids = [];
            $('.message-checkbox:checked').each(function() {
                ids.push($(this).val());
            });
            return ids;
        }

        // 显示提示消息
        function showAlert(type, message) {
            // 移除旧的警告
            $('.alert-dismissible').remove();

            var iconClass = '';
            switch(type) {
                case 'success':
                    iconClass = 'fa-check-circle';
                    break;
                case 'danger':
                    iconClass = 'fa-exclamation-circle';
                    break;
                case 'warning':
                    iconClass = 'fa-exclamation-triangle';
                    break;
                default:
                    iconClass = 'fa-info-circle';
            }

            var alertHtml = '<div class="alert alert-' + type + ' alert-dismissible fade show" role="alert">' +
                '<i class="fas ' + iconClass + ' me-2"></i>' +
                message +
                '<button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>' +
                '</div>';

            // 在批量操作栏上方显示提示
            $('.batch-actions').before(alertHtml);

            // 5秒后自动消失
            setTimeout(function() {
                $('.alert-dismissible').alert('close');
            }, 5000);
        }

        // 修改批量操作函数
        function batchOperation(action, ids) {
            // 显示加载状态
            var button = $('#deleteSelectedBtn');
            var originalHtml = button.html();
            button.html('<i class="fas fa-spinner fa-spin me-1"></i> 处理中...');
            button.prop('disabled', true);

            $.ajax({
                url: '${pageContext.request.contextPath}/admin/messages',
                type: 'POST',
                data: {
                    action: action,
                    ids: ids.join(',')
                },
                success: function(response) {
                    console.log("批量操作响应:", response);

                    try {
                        var result = typeof response === 'string' ? JSON.parse(response) : response;

                        if (result.success) {
                            showAlert('success', result.message);

                            // 延迟1.5秒后刷新页面
                            setTimeout(function() {
                                location.reload();
                            }, 1500);
                        } else {
                            showAlert('danger', result.message || '操作失败');
                            // 恢复按钮状态
                            button.html(originalHtml);
                            button.prop('disabled', false);
                        }
                    } catch (e) {
                        console.error("解析响应失败:", e, response);
                        showAlert('danger', '操作失败，请稍后重试');
                        // 恢复按钮状态
                        button.html(originalHtml);
                        button.prop('disabled', false);
                    }
                },
                error: function(xhr, status, error) {
                    console.error("请求失败:", error);
                    showAlert('danger', '请求失败: ' + (xhr.responseText || error));
                    // 恢复按钮状态
                    button.html(originalHtml);
                    button.prop('disabled', false);
                }
            });
        }

        // 内容预览悬停效果
        $('.message-preview').hover(
            function() {
                $(this).addClass('expanded');
            },
            function() {
                $(this).removeClass('expanded');
            }
        );
    });
</script>
</body>
</html>