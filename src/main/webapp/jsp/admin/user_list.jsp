<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户管理 - 校园失物招领平台</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>

    <style>
        /* 用户样式 */
        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
            background-color: #f8f9fa;
        }

        .badge-user {
            background-color: #3498db !important;
        }

        .badge-admin {
            background-color: #e74c3c !important;
        }

        .badge-active {
            background-color: #2ecc71 !important;
        }

        .badge-inactive {
            background-color: #95a5a6 !important;
        }

        .badge-banned {
            background-color: #e74c3c !important;
        }

        /* 头像占位符 */
        .avatar-placeholder {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background-color: #e9ecef;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6c757d;
        }
    </style>
</head>
<body class="admin-page">
<!-- 管理员头部导航栏 -->
<%@ include file="../admin_components/admin_header.jsp" %>

<!-- 侧边栏（使用传递的参数设置active） -->
<c:set var="active" value="users" scope="request" />
<%@ include file="../admin_components/admin_sidebar.jsp" %>

<!-- 主内容区域 -->
<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-users"></i> 用户管理
                    </h1>
                    <p class="page-subtitle">管理系统注册用户信息</p>
                </div>
                <div>
                    <span class="badge bg-primary stat-badge">共 ${totalUsers} 位用户</span>
                </div>
            </div>
        </div>

        <!-- 搜索和筛选栏 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-filter me-2"></i>筛选条件</h5>
            </div>
            <div class="card-body">
                <form method="get" action="${pageContext.request.contextPath}/admin/users" class="row g-3">
                    <div class="col-md-4">
                        <input type="text" class="form-control" name="search"
                               value="${searchKeyword}" placeholder="搜索用户名或邮箱">
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" name="role">
                            <option value="">所有角色</option>
                            <option value="user" ${roleFilter == 'user' ? 'selected' : ''}>普通用户</option>
                            <option value="admin" ${roleFilter == 'admin' ? 'selected' : ''}>管理员</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" name="status">
                            <option value="">所有状态</option>
                            <option value="active" ${statusFilter == 'active' ? 'selected' : ''}>活跃</option>
                            <option value="inactive" ${statusFilter == 'inactive' ? 'selected' : ''}>未激活</option>
                            <option value="banned" ${statusFilter == 'banned' ? 'selected' : ''}>已封禁</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="fas fa-search"></i> 搜索
                        </button>
                    </div>
                    <div class="col-md-2">
                        <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-outline-secondary w-100">
                            <i class="fas fa-redo"></i> 重置
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- 消息提示 -->
        <c:if test="${not empty param.msg}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                    ${param.msg}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    ${param.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- 用户表格 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i>用户列表</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>头像</th>
                            <th>用户名</th>
                            <th>邮箱</th>
                            <th>角色</th>
                            <th>状态</th>
                            <th>注册时间</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="user" items="${users}">
                            <tr>
                                <td>${user.userId}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty user.avatar and user.avatar != ''}">
                                            <!-- 使用统一路径：/uploads/avatars/ -->
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}"
                                                 alt="头像" class="user-avatar"
                                                 onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                                        </c:when>
                                        <c:otherwise>
                                            <!-- 使用默认头像 -->
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                                 alt="头像" class="user-avatar">
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>${user.username}</td>
                                <td>${user.email}</td>
                                <td>
                                            <span class="badge ${user.role == 'admin' ? 'badge-admin' : 'badge-user'}">
                                                    ${user.role == 'admin' ? '管理员' : '普通用户'}
                                            </span>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${user.status == 'active'}">
                                            <span class="badge badge-active">活跃</span>
                                        </c:when>
                                        <c:when test="${user.status == 'inactive'}">
                                            <span class="badge badge-inactive">未激活</span>
                                        </c:when>
                                        <c:when test="${user.status == 'banned'}">
                                            <span class="badge badge-banned">已封禁</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${user.status}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <small class="text-muted">${user.createTime}</small>
                                </td>
                                <td>
                                    <div class="btn-group btn-group-sm" role="group">
                                        <!-- 查看按钮 -->
                                        <button type="button" class="btn btn-outline-info"
                                                data-bs-toggle="modal" data-bs-target="#userDetailModal${user.userId}">
                                            <i class="fas fa-eye"></i>
                                        </button>

                                        <!-- 启用/禁用按钮 -->
                                        <c:choose>
                                            <c:when test="${user.status == 'active'}">
                                                <button type="button" class="btn btn-outline-warning btn-disable"
                                                        data-userid="${user.userId}" data-username="${user.username}">
                                                    <i class="fas fa-user-slash"></i>
                                                </button>
                                            </c:when>
                                            <c:otherwise>
                                                <button type="button" class="btn btn-outline-success btn-enable"
                                                        data-userid="${user.userId}" data-username="${user.username}">
                                                    <i class="fas fa-user-check"></i>
                                                </button>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>

                        <c:if test="${empty users}">
                            <tr>
                                <td colspan="8" class="text-center py-4">
                                    <i class="fas fa-user-slash fa-2x text-muted mb-2"></i>
                                    <p class="text-muted">暂无用户数据</p>
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- 分页 -->
                <c:if test="${totalPages > 1}">
                    <nav aria-label="用户分页" class="mt-4">
                        <ul class="pagination justify-content-center">
                            <!-- 上一页 -->
                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                <a class="page-link"
                                   href="${pageContext.request.contextPath}/admin/users?page=${currentPage-1}&search=${searchKeyword}&role=${roleFilter}&status=${statusFilter}">
                                    上一页
                                </a>
                            </li>

                            <!-- 页码 -->
                            <c:forEach begin="1" end="${totalPages}" var="i">
                                <li class="page-item ${i == currentPage ? 'active' : ''}">
                                    <a class="page-link"
                                       href="${pageContext.request.contextPath}/admin/users?page=${i}&search=${searchKeyword}&role=${roleFilter}&status=${statusFilter}">
                                            ${i}
                                    </a>
                                </li>
                            </c:forEach>

                            <!-- 下一页 -->
                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                <a class="page-link"
                                   href="${pageContext.request.contextPath}/admin/users?page=${currentPage+1}&search=${searchKeyword}&role=${roleFilter}&status=${statusFilter}">
                                    下一页
                                </a>
                            </li>
                        </ul>
                    </nav>
                </c:if>
            </div>
        </div>
    </div>
</div>

<!-- 用户详情模态框 -->
<c:forEach var="user" items="${users}">
    <div class="modal fade" id="userDetailModal${user.userId}" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">用户详情</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="text-center mb-3">
                        <c:choose>
                            <c:when test="${not empty user.avatar and user.avatar != ''}">
                                <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}"
                                     alt="头像" class="rounded-circle" width="80" height="80"
                                     onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                     alt="头像" class="rounded-circle" width="80" height="80">
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <table class="table table-sm">
                        <tr>
                            <th>用户ID</th>
                            <td>${user.userId}</td>
                        </tr>
                        <tr>
                            <th>用户名</th>
                            <td>${user.username}</td>
                        </tr>
                        <tr>
                            <th>邮箱</th>
                            <td>${user.email}</td>
                        </tr>
                        <tr>
                            <th>角色</th>
                            <td>
                                    <span class="badge ${user.role == 'admin' ? 'badge-admin' : 'badge-user'}">
                                            ${user.role == 'admin' ? '管理员' : '普通用户'}
                                    </span>
                            </td>
                        </tr>
                        <tr>
                            <th>状态</th>
                            <td>
                                <c:choose>
                                    <c:when test="${user.status == 'active'}">
                                        <span class="badge badge-active">活跃</span>
                                    </c:when>
                                    <c:when test="${user.status == 'inactive'}">
                                        <span class="badge badge-inactive">未激活</span>
                                    </c:when>
                                    <c:when test="${user.status == 'banned'}">
                                        <span class="badge badge-banned">已封禁</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-secondary">${user.status}</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                        <tr>
                            <th>注册时间</th>
                            <td>${user.createTime}</td>
                        </tr>
                    </table>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">关闭</button>
                </div>
            </div>
        </div>
    </div>
</c:forEach>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- Bootstrap Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    $(document).ready(function() {
        // 自动关闭警告框
        setTimeout(function() {
            var alerts = document.querySelectorAll('.alert');
            alerts.forEach(function(alert) {
                var bsAlert = new bootstrap.Alert(alert);
                bsAlert.close();
            });
        }, 3000);

        // 更新当前时间
        function updateTime() {
            const now = new Date();
            const timeElement = document.getElementById('current-time');
            if (timeElement) {
                timeElement.innerHTML = '当前时间：' + now.toLocaleString('zh-CN');
            }
        }

        // 每秒更新一次时间
        setInterval(updateTime, 1000);
        updateTime();
    });

    // 显示提示消息函数
    function showMessage(type, message) {
        // 移除现有的提示框
        $('.alert').remove();

        // 创建新的提示框
        var alertClass = type === 'success' ? 'alert-success' : 'alert-danger';
        var alertHtml = '<div class="alert ' + alertClass + ' alert-dismissible fade show" role="alert">' +
            '<button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>' +
            message + '</div>';

        // 插入到标题下面
        $('.admin-page-title').after(alertHtml);

        // 5秒后自动消失
        setTimeout(function() {
            $('.alert').alert('close');
        }, 5000);
    }

    // 禁用用户
    $('.btn-disable').click(function() {
        var userId = $(this).data('userid');
        var username = $(this).data('username');

        if (confirm('确定要禁用用户 "' + username + '" 吗？')) {
            $.ajax({
                url: '${pageContext.request.contextPath}/admin/users?action=disable&id=' + userId,
                type: 'GET',
                success: function(response) {
                    // 刷新页面数据
                    location.reload();
                },
                error: function(xhr, status, error) {
                    showMessage('error', '操作失败: ' + xhr.responseText);
                }
            });
        }
    });

    // 启用用户
    $('.btn-enable').click(function() {
        var userId = $(this).data('userid');
        var username = $(this).data('username');

        if (confirm('确定要启用用户 "' + username + '" 吗？')) {
            $.ajax({
                url: '${pageContext.request.contextPath}/admin/users?action=enable&id=' + userId,
                type: 'GET',
                success: function(response) {
                    // 刷新页面数据
                    location.reload();
                },
                error: function(xhr, status, error) {
                    showMessage('error', '操作失败: ' + xhr.responseText);
                }
            });
        }
    });
</script>
</body>
</html>