<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人中心 - 校园失物招领</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">

    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <!-- 个人中心特有样式 -->
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            --danger-gradient: linear-gradient(135deg, #e74a3b 0%, #c82333 100%);
            --warning-gradient: linear-gradient(135deg, #f6c23e 0%, #daa520 100%);
            --success-gradient: linear-gradient(135deg, #1cc88a 0%, #13855c 100%);
        }

        body {
            background-color: #f8f9fc;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            min-height: 100vh;
            margin: 0;
            padding: 0;
        }

        .profile-container {
            display: flex;
            min-height: 100vh;
        }

        /* 左侧菜单样式 */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, #4e73df 0%, #224abe 100%);
            box-shadow: 2px 0 5px rgba(0, 0, 0, 0.1);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
        }

        .sidebar-content {
            padding: 2rem 1.5rem;
        }

        .user-info {
            text-align: center;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .avatar-container {
            width: 120px;
            height: 120px;
            margin: 0 auto 1rem;
            border-radius: 50%;
            overflow: hidden;
            border: 4px solid rgba(255, 255, 255, 0.2);
            background: white;
        }

        .avatar-container img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .user-info h5 {
            color: white;
            margin-bottom: 0.5rem;
            font-weight: 600;
        }

        .user-info .badge {
            font-size: 0.8rem;
            padding: 0.4rem 0.8rem;
        }

        .nav-menu {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .nav-menu li {
            margin-bottom: 0.5rem;
        }

        .nav-menu a {
            display: flex;
            align-items: center;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            padding: 0.75rem 1rem;
            border-radius: 8px;
            transition: all 0.3s;
            font-weight: 500;
        }

        .nav-menu a:hover {
            background-color: rgba(255, 255, 255, 0.1);
            color: white;
            transform: translateX(5px);
        }

        .nav-menu a.active {
            background-color: rgba(255, 255, 255, 0.15);
            color: white;
            border-left: 4px solid white;
        }

        .nav-menu a i {
            margin-right: 10px;
            width: 20px;
            text-align: center;
            font-size: 1.1rem;
        }

        .logout-link {
            margin-top: 2rem;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            padding-top: 1.5rem;
        }

        .logout-link a {
            color: rgba(255, 255, 255, 0.8);
        }

        .logout-link a:hover {
            color: #ff6b6b;
        }

        /* 右侧内容区域 */
        .main-content {
            flex: 1;
            margin-left: 280px;
            padding: 2rem;
            min-height: 100vh;
            box-sizing: border-box;
            overflow-y: auto;
        }

        /* 选项卡内容样式 */
        .tab-content {
            display: none;
            animation: fadeIn 0.3s ease;
        }

        .tab-content.active {
            display: block;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* 卡片样式 */
        .card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 0.15rem 1.75rem 0 rgba(58, 59, 69, 0.1);
            margin-bottom: 1.5rem;
            overflow: hidden;
        }

        .card-header {
            background: var(--primary-gradient);
            border-bottom: none;
            padding: 1.25rem 1.5rem;
            color: white;
        }

        .card-header h4, .card-header h5 {
            margin: 0;
            color: white;
        }

        .card-body {
            padding: 1.5rem;
        }

        /* 按钮样式 */
        .btn-primary {
            background: var(--primary-gradient);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        .btn-warning {
            background: var(--warning-gradient);
            border: none;
            color: #000;
        }

        .btn-danger {
            background: var(--danger-gradient);
            border: none;
        }

        /* 表单样式 */
        .form-section {
            background-color: #f8f9fc;
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 1.5rem;
            border-left: 4px solid #2575fc;
        }

        .form-section h5 {
            color: #2c3e50;
            margin-bottom: 1.25rem;
            padding-bottom: 0.75rem;
            border-bottom: 2px solid #f0f0f0;
            display: flex;
            align-items: center;
        }

        .form-section h5 i {
            margin-right: 10px;
        }

        /* 信息卡片样式 */
        .info-card {
            background: white;
            border-radius: 10px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        .info-card h5 {
            color: #2c3e50;
            margin-bottom: 1rem;
            padding-bottom: 0.75rem;
            border-bottom: 2px solid #f0f0f0;
            display: flex;
            align-items: center;
        }

        .info-card h5 i {
            margin-right: 10px;
        }

        /* 表格样式 */
        .info-table {
            width: 100%;
            border-collapse: collapse;
        }

        .info-table tr {
            border-bottom: 1px solid #e9ecef;
        }

        .info-table tr:last-child {
            border-bottom: none;
        }

        .info-table th {
            text-align: left;
            padding: 0.75rem 0.5rem 0.75rem 0;
            width: 120px;
            color: #5a5c69;
            font-weight: 600;
            vertical-align: top;
        }

        .info-table td {
            padding: 0.75rem 0;
            color: #2c3e50;
            vertical-align: top;
        }

        /* 徽章样式 */
        .badge-status {
            padding: 0.5em 0.8em;
            font-size: 0.85em;
            font-weight: 600;
            border-radius: 10px;
        }

        /* 快速操作按钮 */
        .quick-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .quick-actions .btn {
            flex: 1;
            min-width: 150px;
        }

        /* 危险区域 */
        .danger-zone {
            background: linear-gradient(135deg, rgba(231, 74, 59, 0.1) 0%, rgba(220, 53, 69, 0.1) 100%);
            border-left: 4px solid #e74a3b;
        }

        .danger-zone h5 {
            color: #e74a3b;
        }

        /* 模态框样式 */
        .modal-header.bg-danger {
            background: var(--danger-gradient);
        }

        /* 响应式设计 */
        @media (max-width: 992px) {
            .profile-container {
                flex-direction: column;
            }

            .sidebar {
                width: 100%;
                height: auto;
                position: relative;
            }

            .main-content {
                margin-left: 0;
            }

            .quick-actions .btn {
                min-width: 100%;
            }
        }

        @media (max-width: 768px) {
            .main-content {
                padding: 1rem;
            }

            .info-table th {
                width: 100px;
            }

            .avatar-container {
                width: 100px;
                height: 100px;
            }
        }

        /* 消息徽章 */
        .unread-badge {
            background-color: #dc3545;
            color: white;
            border-radius: 10px;
            padding: 2px 8px;
            font-size: 0.75rem;
            margin-left: 8px;
        }

        /* 表单控件样式 */
        .form-control:focus {
            border-color: #2575fc;
            box-shadow: 0 0 0 0.2rem rgba(37, 117, 252, 0.25);
        }

        /* 头像预览 */
        .avatar-preview {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            object-fit: cover;
            border: 3px solid #dee2e6;
            margin-top: 10px;
        }

        /* 无内容提示 */
        .empty-state {
            text-align: center;
            padding: 3rem 1rem;
            color: #6c757d;
        }

        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.3;
        }

        .empty-state h4 {
            margin-bottom: 1rem;
            color: #5a5c69;
        }

        /* 操作按钮样式 */
        .action-buttons {
            display: flex;
            gap: 5px;
            flex-wrap: nowrap;
        }

        .action-btn {
            padding: 5px 10px;
            border-radius: 5px;
            font-size: 0.85rem;
            white-space: nowrap;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 65px;
            border: none;
            cursor: pointer;
        }

        .action-btn i {
            margin-right: 3px;
            font-size: 0.8rem;
        }

        @media (max-width: 768px) {
            .action-buttons {
                flex-direction: column;
                gap: 3px;
            }

            .action-btn {
                width: 100%;
                min-width: auto;
                padding: 4px 8px;
            }
        }

        /* 消息提示动画 */
        .alert-slide-in {
            animation: slideInUp 0.3s ease-out forwards;
            transform-origin: top;
        }

        @keyframes slideInUp {
            from {
                opacity: 0;
                transform: translateY(-10px) scale(0.95);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        /* 统一消息提示样式 */
        .alert {
            border-radius: 8px;
            border: none;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            padding: 12px 16px;
            margin-bottom: 16px;
        }

        .alert-success {
            background: linear-gradient(135deg, #1cc88a 0%, #13855c 100%);
            color: white;
        }

        .alert-danger {
            background: linear-gradient(135deg, #e74a3b 0%, #c82333 100%);
            color: white;
        }

        .alert-warning {
            background: linear-gradient(135deg, #f6c23e 0%, #daa520 100%);
            color: #000;
        }

        .alert-info {
            background: linear-gradient(135deg, #36b9cc 0%, #258391 100%);
            color: white;
        }

        /* 消息图标 */
        .alert i {
            font-size: 1.1em;
            vertical-align: middle;
        }

        /* 关闭按钮样式 */
        .btn-close {
            opacity: 0.8;
            filter: invert(1);
            padding: 0.75em;
        }

        .btn-close:hover {
            opacity: 1;
        }

        .alert-success .btn-close {
            filter: brightness(0) invert(1);
        }

        .alert-danger .btn-close {
            filter: brightness(0) invert(1);
        }

        .alert-info .btn-close {
            filter: brightness(0) invert(1);
        }


    </style>
</head>
<body>
<div class="profile-container">
    <!-- 左侧菜单 -->
    <div class="sidebar">
        <div class="sidebar-content">
            <!-- 用户信息 -->
            <div class="user-info">
                <div class="avatar-container">
                    <c:choose>
                        <c:when test="${not empty user.avatar and user.avatar != 'default'}">
                            <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}?t=<%=System.currentTimeMillis()%>"
                                 alt="用户头像">
                        </c:when>
                        <c:otherwise>
                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                 alt="默认头像">
                        </c:otherwise>
                    </c:choose>
                </div>
                <h5>${user.username}</h5>
                <p>
                    <c:choose>
                        <c:when test="${user.role == 'admin'}">
                            <span class="badge bg-warning">管理员</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-info">普通用户</span>
                        </c:otherwise>
                    </c:choose>
                </p>
            </div>

            <!-- 菜单项 -->
            <ul class="nav-menu">
                <li>
                    <a href="#" class="active" data-tab="profile" onclick="switchTab('profile')">
                        <i class="fas fa-user"></i> 个人信息
                    </a>
                </li>
                <li>
                    <a href="#" data-tab="settings" onclick="switchTab('settings')">
                        <i class="fas fa-cog"></i> 账户设置
                    </a>
                </li>
                <li>
                    <a href="#" data-tab="items" onclick="switchTab('items')">
                        <i class="fas fa-box"></i> 我的发布
                    </a>
                </li>
                <li>
                    <a href="#" data-tab="messages" onclick="switchTab('messages')">
                        <i class="fas fa-envelope"></i> 我的消息
                        <c:if test="${unreadCount > 0}">
                            <span class="unread-badge">${unreadCount}</span>
                        </c:if>
                    </a>
                </li>
                <li class="logout-link">
                    <a href="${pageContext.request.contextPath}/">
                        <i class="fas fa-home me-2"></i> 返回首页
                    </a>
                </li>
                <li>
                    <a href="${pageContext.request.contextPath}/logout">
                        <i class="fas fa-sign-out-alt"></i> 退出登录
                    </a>
                </li>
            </ul>
        </div>
    </div>

    <!-- 右侧内容区域 -->
    <div class="main-content">
        <!-- 个人信息选项卡 -->
        <div id="profile-tab" class="tab-content active">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h4><i class="fas fa-user-circle me-2"></i>个人信息</h4>
                    <button class="btn btn-primary" onclick="switchTab('settings')">
                        <i class="fas fa-edit me-1"></i>编辑信息
                    </button>
                </div>
                <div class="card-body">
                    <div class="row">
                        <!-- 基本信息 -->
                        <div class="col-md-6 mb-4">
                            <div class="info-card">
                                <h5><i class="fas fa-info-circle me-2"></i>基本信息</h5>
                                <table class="info-table">
                                    <tr>
                                        <th>用户名</th>
                                        <td>${user.username}</td>
                                    </tr>
                                    <tr>
                                        <th>用户角色</th>
                                        <td>
                                            <c:choose>
                                                <c:when test="${user.role == 'admin'}">
                                                    <span class="badge bg-warning badge-status">管理员</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-info badge-status">普通用户</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th>账号状态</th>
                                        <td>
                                            <c:choose>
                                                <c:when test="${user.status == 'active'}">
                                                    <span class="badge bg-success badge-status">正常</span>
                                                </c:when>
                                                <c:when test="${user.status == 'inactive'}">
                                                    <span class="badge bg-secondary badge-status">未激活</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger badge-status">已禁用</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th>注册时间</th>
                                        <td>
                                            <fmt:formatDate value="${user.createTime}" pattern="yyyy年MM月dd日 HH:mm:ss" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <th>最后登录</th>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty user.lastLogin}">
                                                    <fmt:formatDate value="${user.lastLogin}" pattern="yyyy年MM月dd日 HH:mm:ss" />
                                                </c:when>
                                                <c:otherwise>
                                                    从未登录
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </table>
                            </div>
                        </div>

                        <!-- 联系信息 -->
                        <div class="col-md-6 mb-4">
                            <div class="info-card">
                                <h5><i class="fas fa-address-card me-2"></i>联系信息</h5>
                                <table class="info-table">
                                    <tr>
                                        <th>电子邮箱</th>
                                        <td>${user.email}</td>
                                    </tr>
                                    <tr>
                                        <th>手机号码</th>
                                        <td>${user.phone}</td>
                                    </tr>
                                    <tr>
                                        <th>头像</th>
                                        <td>
                                            <div class="d-flex align-items-center">
                                                <!-- 修改这个div，添加背景色 -->
                                                <div class="me-3" style="
                                                    width: 60px;
                                                    height: 60px;
                                                    border-radius: 50%;
                                                    overflow: hidden;
                                                    background: white;  <!-- 添加白色背景 -->
                                                    border: 2px solid #dee2e6;  <!-- 可选，添加边框 -->
                                                ">
                                                    <c:choose>
                                                        <c:when test="${not empty user.avatar and user.avatar != 'default'}">
                                                            <!-- 移除 img-fluid 类，添加内联样式 -->
                                                            <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}?t=<%=System.currentTimeMillis()%>"
                                                                 alt="头像"
                                                                 style="width: 100%; height: 100%; object-fit: cover;"
                                                                 onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/avatars/1.png?t=<%=System.currentTimeMillis()%>'">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png?t=<%=System.currentTimeMillis()%>"
                                                                 alt="默认头像"
                                                                 style="width: 100%; height: 100%; object-fit: cover;">
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <span>当前头像</span>
                                            </div>
                                        </td>
                                    </tr>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- 快速操作 -->
                    <div class="info-card">
                        <h5><i class="fas fa-bolt me-2"></i>快速操作</h5>
                        <div class="quick-actions">
                            <a href="${pageContext.request.contextPath}/item/publish" class="btn btn-primary">
                                <i class="fas fa-plus me-1"></i>发布新物品
                            </a>
                            <a href="${pageContext.request.contextPath}/item/list" class="btn btn-outline-primary">
                                <i class="fas fa-search me-1"></i>浏览物品
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 账户设置选项卡 -->
        <div id="settings-tab" class="tab-content">
            <div class="card">
                <div class="card-header">
                    <h4><i class="fas fa-cog me-2"></i>账户设置</h4>
                </div>
                <div class="card-body">
                    <div class="row">
                        <!-- 修改个人信息 -->
                        <div class="col-md-6 mb-4">
                            <div class="form-section">
                                <h5><i class="fas fa-user-edit me-2"></i>修改个人信息</h5>

                                <form id="profileForm" method="post" enctype="multipart/form-data"
                                      action="${pageContext.request.contextPath}/user/update">
                                    <input type="hidden" name="action" value="profile">
                                    <div class="mb-3">
                                        <label for="email" class="form-label">电子邮箱</label>
                                        <input type="email" class="form-control" id="email" name="email"
                                               value="${user.email}" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="phone" class="form-label">手机号码</label>
                                        <input type="tel" class="form-control" id="phone" name="phone"
                                               value="${user.phone}" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="avatar" class="form-label">更换头像</label>
                                        <input type="file" class="form-control" id="avatar" name="avatar"
                                               accept="image/jpeg,image/png,image/gif" onchange="previewAvatar(this)">
                                        <div class="form-text">支持 JPG, PNG, GIF 格式，大小不超过 2MB</div>
                                        <!-- 头像预览 -->
                                        <div id="avatarPreview" class="mt-2 text-center">
                                            <img id="previewImage" src="${pageContext.request.contextPath}/uploads/avatars/${not empty user.avatar and user.avatar != 'default' ? user.avatar : '1.png'}"
                                                 alt="头像预览" class="avatar-preview">
                                        </div>
                                    </div>
                                    <button type="submit" class="btn btn-primary">
                                        <i class="fas fa-save me-1"></i>保存更改
                                    </button>
                                </form>
                            </div>
                        </div>

                        <!-- 修改密码 -->
                        <div class="col-md-6 mb-4">
                            <div class="form-section">
                                <h5><i class="fas fa-key me-2"></i>修改密码</h5>

                                <form id="passwordForm" action="${pageContext.request.contextPath}/user/update" method="post">
                                    <input type="hidden" name="action" value="password">
                                    <div class="mb-3">
                                        <label for="currentPassword" class="form-label">当前密码</label>
                                        <input type="password" class="form-control" id="currentPassword"
                                               name="currentPassword" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="newPassword" class="form-label">新密码</label>
                                        <input type="password" class="form-control" id="newPassword"
                                               name="newPassword" required>
                                        <div class="form-text">密码长度至少6位，包含字母和数字</div>
                                    </div>
                                    <div class="mb-3">
                                        <label for="confirmPassword" class="form-label">确认新密码</label>
                                        <input type="password" class="form-control" id="confirmPassword"
                                               name="confirmPassword" required>
                                    </div>
                                    <button type="submit" class="btn btn-warning">
                                        <i class="fas fa-key me-1"></i>修改密码
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>

                    <!-- 危险区域 -->
                    <div class="form-section danger-zone">
                        <h5><i class="fas fa-exclamation-triangle me-2"></i>危险区域</h5>
                        <p class="mb-3">删除账户将永久删除您的所有数据和发布信息，此操作不可恢复。请谨慎操作！</p>
                        <button type="button" class="btn btn-danger" data-bs-toggle="modal"
                                data-bs-target="#deleteAccountModal">
                            <i class="fas fa-trash-alt me-1"></i>删除我的账户
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- 我的发布选项卡 -->
        <div id="items-tab" class="tab-content">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h4><i class="fas fa-box me-2"></i> 我的发布</h4>
                    <a href="${pageContext.request.contextPath}/item/publish" class="btn btn-primary">
                        <i class="fas fa-plus me-1"></i>发布新物品
                    </a>
                </div>
                <div class="card-body">
                    <!-- 筛选按钮区域 -->
                    <div class="mb-4">
                        <div class="row g-2 filter-buttons">
                            <div class="col-md-3">
                                <a href="${pageContext.request.contextPath}/user/profile?tab=items"
                                   class="btn ${empty itemType ? 'btn-primary' : 'btn-outline-primary'} w-100">
                                    <i class="fas fa-list"></i> 全部
                                    <c:choose>
                                        <c:when test="${empty itemType}">
                                            (${lostCount + foundCount})
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${lostCount + foundCount}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                            </div>
                            <div class="col-md-3">
                                <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemType=lost"
                                   class="btn ${itemType == 'lost' ? 'btn-danger' : 'btn-outline-danger'} w-100">
                                    <i class="fas fa-search"></i> 丢失物品
                                    <c:choose>
                                        <c:when test="${itemType == 'lost'}">
                                            (${lostCount})
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${lostCount}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                            </div>
                            <div class="col-md-3">
                                <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemType=found"
                                   class="btn ${itemType == 'found' ? 'btn-success' : 'btn-outline-success'} w-100">
                                    <i class="fas fa-hands-helping"></i> 捡到物品
                                    <c:choose>
                                        <c:when test="${itemType == 'found'}">
                                            (${foundCount})
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${foundCount}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                            </div>
                        </div>

                        <!-- 状态筛选 -->
                        <c:if test="${not empty userItems}">
                            <div class="mt-3">
                                <div class="btn-group" role="group">
                                    <a href="${pageContext.request.contextPath}/user/profile?tab=items${not empty itemType ? '&itemType='.concat(itemType) : ''}"
                                       class="btn ${empty itemStatus ? 'btn-primary' : 'btn-outline-primary'}">
                                        全部状态
                                    </a>
                                    <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemStatus=pending${not empty itemType ? '&itemType='.concat(itemType) : ''}"
                                       class="btn ${itemStatus == 'pending' ? 'btn-primary' : 'btn-outline-primary'}">
                                        待认领
                                    </a>
                                    <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemStatus=claimed${not empty itemType ? '&itemType='.concat(itemType) : ''}"
                                       class="btn ${itemStatus == 'claimed' ? 'btn-primary' : 'btn-outline-primary'}">
                                        已认领
                                    </a>
                                    <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemStatus=searching${not empty itemType ? '&itemType='.concat(itemType) : ''}"
                                       class="btn ${itemStatus == 'searching' ? 'btn-primary' : 'btn-outline-primary'}">
                                        寻找中
                                    </a>
                                    <a href="${pageContext.request.contextPath}/user/profile?tab=items&itemStatus=found${not empty itemType ? '&itemType='.concat(itemType) : ''}"
                                       class="btn ${itemStatus == 'found' ? 'btn-primary' : 'btn-outline-primary'}">
                                        已找回
                                    </a>
                                </div>
                            </div>
                        </c:if>
                    </div>
                    <c:choose>
                        <c:when test="${not empty userItems}">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                    <tr>
                                        <th width="80">图片</th>
                                        <th>标题</th>
                                        <th width="100">类型</th>
                                        <th width="100">状态</th>
                                        <th width="150">发布时间</th>
                                        <th width="200">操作</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="item" items="${userItems}">
                                        <tr>
                                            <td>
                                                <c:if test="${not empty item.imageUrl}">
                                                    <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                                         style="width: 60px; height: 60px; object-fit: cover; border-radius: 5px;"
                                                         alt="物品图片">
                                                </c:if>
                                                <c:if test="${empty item.imageUrl}">
                                                    <div style="width: 60px; height: 60px; background: #f8f9fa; border-radius: 5px; display: flex; align-items: center; justify-content: center;">
                                                        <i class="fas fa-image text-muted"></i>
                                                    </div>
                                                </c:if>
                                            </td>
                                            <td>
                                                <strong>${item.title}</strong><br>
                                                <small class="text-muted">${item.location}</small>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.type == 'lost'}">
                                                        <span class="badge bg-danger">丢失</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-success">捡到</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${item.type == 'lost'}">
                                                        <c:choose>
                                                            <c:when test="${item.status == 'searching'}">
                                                                <span class="badge bg-secondary">寻找中</span>
                                                            </c:when>
                                                            <c:when test="${item.status == 'lost'}">
                                                                <span class="badge bg-secondary">未找回</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-success">已找回</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:choose>
                                                            <c:when test="${item.status == 'pending'}">
                                                                <span class="badge bg-warning">待认领</span>
                                                            </c:when>
                                                            <c:when test="${item.status == 'claimed'}">
                                                                <span class="badge bg-info">已认领</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary">已完成</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>${item.createTime}</td>
                                            <td>
                                                <div class="action-buttons">
                                                    <!-- 查看按钮 -->
                                                    <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                                       class="action-btn btn btn-info btn-sm" title="查看详情">
                                                        <i class="fas fa-eye"></i> 查看
                                                    </a>

                                                    <!-- 编辑按钮 -->
                                                    <a href="${pageContext.request.contextPath}/item/edit?id=${item.itemId}"
                                                       class="action-btn btn btn-warning btn-sm" title="编辑物品">
                                                        <i class="fas fa-edit"></i> 编辑
                                                    </a>

                                                    <!-- 删除按钮 -->
                                                    <button type="button" class="action-btn btn btn-danger btn-sm delete-item-btn"
                                                            data-item-id="${item.itemId}"
                                                            data-item-title="${item.title}"
                                                            title="删除物品">
                                                        <i class="fas fa-trash"></i> 删除
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="empty-state">
                                <i class="fas fa-box-open"></i>
                                <h4>暂无发布的物品</h4>
                                <p class="mb-4">您还没有发布任何物品</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- 我的消息选项卡 -->
        <div id="messages-tab" class="tab-content">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h4><i class="fas fa-envelope me-2"></i>我的消息</h4>
                    <div>
                        <a href="${pageContext.request.contextPath}/messages/inbox" class="btn btn-outline-primary me-2">
                            <i class="fas fa-inbox me-1"></i>收件箱
                            <c:if test="${unreadCount > 0}">
                                <span class="badge bg-danger ms-1">${unreadCount}</span>
                            </c:if>
                        </a>
                        <a href="${pageContext.request.contextPath}/messages/sent" class="btn btn-outline-primary">
                            <i class="fas fa-paper-plane me-1"></i>已发送
                        </a>
                    </div>
                </div>
                <div class="card-body">
                    <c:choose>
                        <c:when test="${not empty messages}">
                            <div class="row">
                                <div class="col-md-6">
                                    <h5><i class="fas fa-inbox me-2"></i>最新收件箱消息</h5>
                                    <div class="list-group">
                                        <c:forEach var="msg" items="${messages}" begin="0" end="4">
                                            <a href="${pageContext.request.contextPath}/messages/view?id=${msg.messageId}"
                                               class="list-group-item list-group-item-action">
                                                <div class="d-flex w-100 justify-content-between">
                                                    <h6 class="mb-1">${msg.title}</h6>
                                                    <small>
                                                        <c:if test="${msg.isRead == 0}">
                                                            <span class="badge bg-danger">未读</span>
                                                        </c:if>
                                                    </small>
                                                </div>
                                                <p class="mb-1">${fn:substring(msg.content, 0, 50)}...</p>
                                                <small>来自: ${msg.fromUserName}</small>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <h5><i class="fas fa-paper-plane me-2"></i>最新已发送消息</h5>
                                    <div class="list-group">
                                        <c:forEach var="msg" items="${sentMessages}" begin="0" end="4">
                                            <a href="${pageContext.request.contextPath}/messages/view?id=${msg.messageId}"
                                               class="list-group-item list-group-item-action">
                                                <div class="d-flex w-100 justify-content-between">
                                                    <h6 class="mb-1">${msg.title}</h6>
                                                    <small>
                                                        <c:choose>
                                                            <c:when test="${msg.isRead == 1}">
                                                                <span class="badge bg-success">已读</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-warning">未读</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </small>
                                                </div>
                                                <p class="mb-1">${fn:substring(msg.content, 0, 50)}...</p>
                                                <small>发送给: ${msg.toUserName}</small>
                                            </a>
                                        </c:forEach>
                                    </div>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="empty-state">
                                <i class="fas fa-inbox"></i>
                                <h4>暂无消息</h4>
                                <p class="mb-4">您还没有收到任何消息</p>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 删除账户确认模态框 -->
<div class="modal fade" id="deleteAccountModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title">确认删除账户</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-circle me-2"></i>
                    <strong>警告：此操作不可逆！</strong>
                </div>
                <p>删除账户将导致以下后果：</p>
                <ul>
                    <li>您的账户信息将被永久删除</li>
                    <li>您发布的所有物品信息将被删除</li>
                    <li>您的所有消息记录将被清除</li>
                    <li>此操作无法撤销，请谨慎决定！</li>
                </ul>
                <p>请输入您的密码以确认删除：</p>
                <input type="password" class="form-control" id="deletePassword"
                       placeholder="请输入当前密码">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                <button type="button" class="btn btn-danger" onclick="deleteAccount()">确认删除</button>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<!-- 自定义脚本 -->
<script>
    // 选项卡切换
    // 用户选项卡切换函数
    function switchTab(tabName) {
        // 隐藏所有选项卡
        document.querySelectorAll('.tab-content').forEach(tab => {
            tab.classList.remove('active');
        });

        // 显示选中的选项卡
        const targetTab = document.getElementById(tabName + '-tab');
        if (targetTab) {
            targetTab.classList.add('active');
        }

        // 更新左侧菜单高亮
        document.querySelectorAll('.nav-menu a').forEach(link => {
            link.classList.remove('active');
            if (link.getAttribute('data-tab') === tabName) {
                link.classList.add('active');
            }
        });

        // 保存当前选项卡到localStorage
        localStorage.setItem('activeTab', tabName);
    }

    // 页面加载时恢复上次选中的选项卡
    document.addEventListener('DOMContentLoaded', function() {
        // 从URL获取tab参数
        const urlTab = getUrlParameter('tab');

        // 从localStorage获取保存的tab
        const savedTab = localStorage.getItem('activeTab') || 'profile';

        // 优先级：URL参数 > localStorage > 默认
        let tabToShow = urlTab || savedTab;

        // 确保tab有效
        if (!['profile', 'settings', 'items', 'messages'].includes(tabToShow)) {
            tabToShow = 'profile';
        }

        // 切换到指定选项卡 - 修复：使用正确的函数名 switchTab
        switchTab(tabToShow);

        // 保存到localStorage
        localStorage.setItem('activeTab', tabToShow);

        // 初始化表单验证
        initFormValidation();
    });

    // 头像预览
    function previewAvatar(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                document.getElementById('previewImage').src = e.target.result;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // 表单验证初始化
    function initFormValidation() {
        // 密码表单验证
        const passwordForm = document.getElementById('passwordForm');
        if (passwordForm) {
            passwordForm.addEventListener('submit', function(e) {
                const newPassword = document.getElementById('newPassword').value;
                const confirmPassword = document.getElementById('confirmPassword').value;

                if (newPassword !== confirmPassword) {
                    e.preventDefault();
                    alert('两次输入的密码不一致！');
                    return false;
                }

                if (newPassword.length < 6) {
                    e.preventDefault();
                    alert('密码长度至少6位！');
                    return false;
                }

                // 密码强度验证（可选）
                const hasLetter = /[a-zA-Z]/.test(newPassword);
                const hasNumber = /\d/.test(newPassword);

                if (!hasLetter || !hasNumber) {
                    e.preventDefault();
                    alert('密码必须包含字母和数字！');
                    return false;
                }

                return true;
            });
        }

        // 个人信息表单验证
        const profileForm = document.getElementById('profileForm');
        if (profileForm) {
            profileForm.addEventListener('submit', function(e) {
                const email = document.getElementById('email').value;
                const phone = document.getElementById('phone').value;

                // 邮箱格式验证
                const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                if (!emailRegex.test(email)) {
                    e.preventDefault();
                    alert('请输入有效的邮箱地址！');
                    return false;
                }

                // 手机号格式验证
                const phoneRegex = /^1[3-9]\d{9}$/;
                if (!phoneRegex.test(phone)) {
                    e.preventDefault();
                    alert('请输入有效的手机号码！');
                    return false;
                }

                return true;
            });
        }
    }

    // 删除账户
    function deleteAccount() {
        const password = document.getElementById('deletePassword').value;
        if (!password) {
            alert('请输入密码！');
            return;
        }

        // 这里应该发送AJAX请求到服务器删除账户
        $.ajax({
            url: '${pageContext.request.contextPath}/user/delete',
            type: 'POST',
            data: { password: password },
            success: function(response) {
                if (response.success) {
                    alert('账户删除成功！');
                    window.location.href = '${pageContext.request.contextPath}/logout';
                } else {
                    alert('删除失败：' + response.message);
                }
            },
            error: function() {
                alert('请求失败，请稍后重试！');
            }
        });
    }

    // 修改个人信息表单提交（AJAX）- 简化版
    $('#profileForm').on('submit', function(e) {
        e.preventDefault();

        const formData = new FormData(this);
        const submitBtn = $(this).find('button[type="submit"]');
        const originalText = submitBtn.html();

        submitBtn.html('<i class="fas fa-spinner fa-spin me-1"></i> 保存中...');
        submitBtn.prop('disabled', true);

        $.ajax({
            url: '${pageContext.request.contextPath}/user/update',
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            success: function(response) {
                let result;
                try {
                    result = typeof response === 'string' ? JSON.parse(response) : response;
                } catch (e) {
                    console.error('解析响应失败:', e);
                    alert('服务器响应格式错误');
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                    return;
                }

                if (result.success) {
                    alert('个人信息修改成功！');
                    // 如果头像有更新，更新预览
                    if (result.avatar) {
                        const previewImage = document.getElementById('previewImage');
                        if (previewImage) {
                            previewImage.src = '${pageContext.request.contextPath}/uploads/avatars/' + result.avatar + '?t=' + Date.now();
                        }
                    }
                } else {
                    alert('保存失败：' + result.message);
                }

                // 恢复按钮状态
                submitBtn.html(originalText);
                submitBtn.prop('disabled', false);
            },
            error: function(xhr, status, error) {
                console.error('请求失败:', error);
                alert('保存失败，请检查网络连接');
                submitBtn.html(originalText);
                submitBtn.prop('disabled', false);
            }
        });
    });

    // 修改密码表单提交（AJAX）- 修复版
    $('#passwordForm').on('submit', function(e) {
        e.preventDefault();

        const formData = $(this).serialize();
        const submitBtn = $(this).find('button[type="submit"]');
        const originalText = submitBtn.html();

        // 前端验证
        const currentPassword = $('#currentPassword').val();
        const newPassword = $('#newPassword').val();
        const confirmPassword = $('#confirmPassword').val();

        if (!currentPassword) {
            alert('请输入当前密码！');
            return false;
        }

        if (!newPassword) {
            alert('请输入新密码！');
            return false;
        }

        if (newPassword.length < 6) {
            alert('密码长度至少6位！');
            return false;
        }

        if (newPassword !== confirmPassword) {
            alert('两次输入的密码不一致！');
            return false;
        }

        submitBtn.html('<i class="fas fa-spinner fa-spin me-1"></i> 修改中...');
        submitBtn.prop('disabled', true);

        $.ajax({
            url: '${pageContext.request.contextPath}/user/update',
            type: 'POST',
            data: formData,
            success: function(response) {
                let result;
                try {
                    result = typeof response === 'string' ? JSON.parse(response) : response;
                } catch (e) {
                    console.error('解析响应失败:', e);
                    alert('服务器响应格式错误');
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                    return;
                }

                if (result.success) {
                    alert('密码修改成功！');
                    // 清空表单
                    $('#passwordForm')[0].reset();
                } else {
                    alert('修改失败：' + result.message);
                }

                // 恢复按钮状态
                submitBtn.html(originalText);
                submitBtn.prop('disabled', false);
            },
            error: function(xhr, status, error) {
                console.error('请求失败:', error);
                alert('修改失败，请检查网络连接');
                submitBtn.html(originalText);
                submitBtn.prop('disabled', false);
            }
        });
    });

    // 获取URL参数
    function getUrlParameter(name) {
        name = name.replace(/[\[]/, '\\[').replace(/[\]]/, '\\]');
        const regex = new RegExp('[\\?&]' + name + '=([^&#]*)');
        const results = regex.exec(location.search);
        return results === null ? '' : decodeURIComponent(results[1].replace(/\+/g, ' '));
    }

    // 修改页面加载时的代码
    document.addEventListener('DOMContentLoaded', function() {
        // 从URL获取tab参数
        const urlTab = getUrlParameter('tab');

        // 从localStorage获取保存的tab
        const savedTab = localStorage.getItem('activeTab') || 'profile';

        // 优先级：URL参数 > localStorage > 默认
        let tabToShow = urlTab || savedTab;

        // 确保tab有效
        if (!['profile', 'settings', 'items', 'messages'].includes(tabToShow)) {
            tabToShow = 'profile';
        }

        // 切换到指定选项卡
        switchTab(tabToShow);

        // 保存到localStorage
        localStorage.setItem('activeTab', tabToShow);

        // 初始化表单验证
        initFormValidation();

        // 如果URL中有筛选参数，更新筛选按钮状态
        updateFilterButtons();
    });

    // 更新筛选按钮状态（可选）
    function updateFilterButtons() {
        const itemType = getUrlParameter('itemType');
        const itemStatus = getUrlParameter('itemStatus');

        // 这里可以添加代码来高亮显示当前的筛选按钮
        // 因为我们在JSP中已经使用EL表达式处理了，所以这里可能不需要额外的JavaScript
    }

</script>

<%@ include file="../user/delete_script.jsp" %>

</body>
</html>