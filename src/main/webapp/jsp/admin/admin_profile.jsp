<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员个人中心 - 校园失物招领管理平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- 导入统一样式 -->
    <style>
        :root {
            --admin-primary: #4e73df;
            --admin-secondary: #6e707e;
            --admin-success: #1cc88a;
            --admin-info: #36b9cc;
            --admin-warning: #f6c23e;
            --admin-danger: #e74a3b;
            --admin-light: #f8f9fc;
            --admin-dark: #5a5c69;
        }

        .admin-avatar-container {
            width: 120px;
            height: 120px;
            margin: 0 auto;
            border-radius: 50%;
            overflow: hidden;
            border: 4px solid #fff;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.1);
        }

        .admin-avatar-container img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .admin-tab-content {
            display: none;
        }

        .admin-tab-content.active {
            display: block;
        }

        .admin-form-section {
            background-color: #f8f9fc;
            padding: 20px;
            border-radius: 0.5rem;
            margin-bottom: 20px;
        }

        .admin-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 0;
        }

        .admin-table tr {
            border-bottom: 1px solid #e9ecef;
        }

        .admin-table tr:last-child {
            border-bottom: none;
        }

        .admin-table th {
            font-weight: 600;
            color: var(--admin-dark);
            padding: 12px 15px 12px 0;
            width: 40%;
            text-align: left;
        }

        .admin-table td {
            vertical-align: middle;
            padding: 12px 0;
            width: 60%;
        }

        .admin-table th,
        .admin-table td {
            padding-top: 15px;
            padding-bottom: 15px;
        }

        .admin-badge-status {
            padding: 0.5em 0.8em;
            font-size: 0.85em;
            font-weight: 600;
        }

        .admin-stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            margin: 1.5rem 0;
        }

        .admin-stat-card {
            background: linear-gradient(135deg, var(--admin-primary) 0%, #224abe 100%);
            color: white;
            border-radius: 0.5rem;
            padding: 1.5rem;
            text-align: center;
            transition: transform 0.3s ease;
        }

        .admin-stat-card:hover {
            transform: translateY(-5px);
        }

        .admin-stat-card.secondary {
            background: linear-gradient(135deg, var(--admin-success) 0%, #13855c 100%);
        }

        .admin-stat-card.warning {
            background: linear-gradient(135deg, var(--admin-warning) 0%, #dda20a 100%);
        }

        .admin-stat-card.danger {
            background: linear-gradient(135deg, var(--admin-danger) 0%, #be2617 100%);
        }

        .admin-stat-number {
            font-size: 2rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .admin-stat-label {
            opacity: 0.9;
            font-size: 0.9rem;
        }

        /* 添加消息管理徽章样式 */
        .badge-message {
            background-color: #9c27b0 !important;
        }

        /* 返回按钮样式 */
        .return-btn-container {
            display: none;
        }
    </style>
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>
</head>
<body class="admin-page">
<jsp:include page="/jsp/admin_components/admin_header.jsp" />

<div class="admin-wrapper">
    <!-- 管理员侧边栏 -->
    <jsp:include page="/jsp/admin_components/admin_sidebar.jsp">
        <jsp:param name="active" value="profile" />
    </jsp:include>

    <!-- 主内容区域 -->
    <main class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-user-shield"></i> 管理员个人中心
                    </h1>
                    <p class="page-subtitle">管理个人信息和账户设置</p>
                </div>
                <!-- 按钮容器 -->
                <div id="buttonContainer">
                    <!-- 个人中心页面显示账户设置按钮 -->
                    <div id="accountSettingsBtn">
                        <!-- 移除onclick属性，添加ID -->
                        <button id="settingsTabBtn" class="btn btn-primary btn-sm">
                            <i class="fas fa-edit me-1"></i>账户设置
                        </button>
                    </div>
                    <!-- 账户设置页面显示返回按钮 -->
                    <div id="returnToProfileBtn" class="return-btn-container">
                        <!-- 移除onclick属性，添加ID -->
                        <button id="profileTabBtn" class="btn btn-outline-secondary btn-sm">
                            <i class="fas fa-arrow-left me-1"></i>返回个人中心
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- 个人信息选项卡 -->
        <div id="admin-profile-tab" class="admin-tab-content active">
            <div class="admin-card">
                <div class="admin-card-header">
                    <h5><i class="fas fa-user-shield me-2"></i>管理员个人信息</h5>
                </div>
                <div class="card-body">
                    <!-- 管理员头像和信息 -->
                    <div class="row mb-4">
                        <div class="col-md-3 text-center">
                            <div class="admin-avatar-container mb-3">
                                <c:choose>
                                    <c:when test="${not empty user.avatar and user.avatar != 'default'}">
                                        <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}"
                                             alt="管理员头像">
                                    </c:when>
                                    <c:otherwise>
                                        <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                             alt="默认头像">
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <h5 class="mb-1">${user.username}</h5>
                            <p class="text-muted mb-0">
                                <span class="badge bg-warning">管理员</span>
                            </p>
                        </div>

                        <div class="col-md-9">
                            <!-- 管理员统计信息 -->
                            <div class="admin-stats-grid">
                                <div class="admin-stat-card">
                                    <div class="admin-stat-number">${totalUsers}</div>
                                    <div class="admin-stat-label">总用户数</div>
                                </div>
                                <div class="admin-stat-card secondary">
                                    <div class="admin-stat-number">${totalItems}</div>
                                    <div class="admin-stat-label">物品总数</div>
                                </div>
                                <div class="admin-stat-card warning">
                                    <div class="admin-stat-number">${pendingReports}</div>
                                    <div class="admin-stat-label">待处理举报</div>
                                </div>
                                <div class="admin-stat-card danger">
                                    <div class="admin-stat-number">${systemLogs}</div>
                                    <div class="admin-stat-label">系统日志</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="row">
                        <!-- 基本信息 -->
                        <div class="col-md-6">
                            <div class="admin-form-section">
                                <h5 class="mb-3"><i class="fas fa-info-circle me-2"></i>基本信息</h5>
                                <table class="admin-table">
                                    <tr>
                                        <th width="40%">用户名</th>
                                        <td>${user.username}</td>
                                    </tr>
                                    <tr>
                                        <th>用户角色</th>
                                        <td>
                                            <span class="badge bg-warning admin-badge-status">管理员</span>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th>管理员权限</th>
                                        <td>
                                            <span class="badge bg-success admin-badge-status me-1">用户管理</span>
                                            <span class="badge bg-primary admin-badge-status me-1">物品管理</span>
                                            <span class="badge bg-info admin-badge-status me-1">评论管理</span>
                                            <span class="badge badge-message admin-badge-status me-1">消息管理</span>
                                            <span class="badge bg-warning admin-badge-status me-1">举报管理</span>
                                            <span class="badge bg-danger admin-badge-status">系统管理</span>
                                        </td>
                                    </tr>
                                    <tr>
                                        <th>账号状态</th>
                                        <td>
                                            <c:choose>
                                                <c:when test="${user.status == 'active'}">
                                                    <span class="badge bg-success admin-badge-status">正常</span>
                                                </c:when>
                                                <c:when test="${user.status == 'inactive'}">
                                                    <span class="badge bg-secondary admin-badge-status">未激活</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger admin-badge-status">已禁用</span>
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
                        <div class="col-md-6">
                            <div class="admin-form-section">
                                <h5 class="mb-3"><i class="fas fa-address-card me-2"></i>联系信息</h5>
                                <table class="admin-table">
                                    <tr>
                                        <th width="40%">电子邮箱</th>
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
                                                <div class="me-3" style="width: 60px; height: 60px; border-radius: 50%; overflow: hidden;">
                                                    <c:choose>
                                                        <c:when test="${not empty user.avatar and user.avatar != 'default'}">
                                                            <img src="${pageContext.request.contextPath}/uploads/avatars/${user.avatar}"
                                                                 alt="头像" class="img-fluid">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                                                 alt="默认头像" class="img-fluid">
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
                </div>
            </div>
        </div>

        <!-- 账户设置选项卡 -->
        <div id="admin-settings-tab" class="admin-tab-content">
            <div class="admin-card">
                <div class="admin-card-header">
                    <h5><i class="fas fa-cog me-2"></i>账户设置</h5>
                </div>
                <div class="card-body">
                    <div class="row">
                        <!-- 修改个人信息 -->
                        <div class="col-md-6">
                            <div class="admin-form-section">
                                <h5 class="mb-3"><i class="fas fa-user-edit me-2"></i>修改个人信息</h5>
                                <!-- 消息提示容器 -->
                                <div id="adminMessageContainer" style="display: none;" class="alert alert-dismissible fade show mb-3">
                                    <span id="adminMessageText"></span>
                                    <button type="button" class="btn-close" onclick="this.parentElement.style.display='none'"></button>
                                </div>

                                <form id="adminProfileForm">
                                    <div class="mb-3">
                                        <label for="adminEmail" class="form-label">电子邮箱</label>
                                        <input type="email" class="form-control" id="adminEmail" name="email"
                                               value="${user.email}" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="adminPhone" class="form-label">手机号码</label>
                                        <input type="tel" class="form-control" id="adminPhone" name="phone"
                                               value="${user.phone}" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="adminAvatar" class="form-label">更换头像</label>
                                        <input type="file" class="form-control" id="adminAvatar" name="avatar"
                                               accept="image/jpeg,image/png,image/gif">
                                        <div class="form-text">支持 JPG, PNG, GIF 格式，大小不超过 2MB</div>
                                        <!-- 头像预览 -->
                                        <div id="adminAvatarPreview" class="mt-2">
                                            <img id="adminPreviewImage" src="${pageContext.request.contextPath}/uploads/avatars/${not empty user.avatar and user.avatar != 'default' ? user.avatar : '1.png'}"
                                                 alt="头像预览"
                                                 style="width: 100px; height: 100px; border-radius: 50%; object-fit: cover; border: 2px solid #dee2e6;">
                                        </div>
                                    </div>
                                    <button type="button" class="btn btn-primary" onclick="saveProfileChanges()">
                                        <i class="fas fa-save me-1"></i>保存更改
                                    </button>
                                </form>
                            </div>
                        </div>

                        <!-- 修改密码 -->
                        <div class="col-md-6">
                            <div class="admin-form-section">
                                <h5 class="mb-3"><i class="fas fa-key me-2"></i>修改密码</h5>
                                <!-- 密码修改消息提示 -->
                                <div id="passwordMessageContainer" style="display: none;" class="alert alert-dismissible fade show mb-3">
                                    <span id="passwordMessageText"></span>
                                    <button type="button" class="btn-close" onclick="this.parentElement.style.display='none'"></button>
                                </div>

                                <form id="adminPasswordForm">
                                    <div class="mb-3">
                                        <label for="adminCurrentPassword" class="form-label">当前密码</label>
                                        <input type="password" class="form-control" id="adminCurrentPassword"
                                               name="currentPassword" required>
                                    </div>
                                    <div class="mb-3">
                                        <label for="adminNewPassword" class="form-label">新密码</label>
                                        <input type="password" class="form-control" id="adminNewPassword"
                                               name="newPassword" required>
                                        <div class="form-text">密码长度至少6位，可以是纯数字</div>
                                    </div>
                                    <div class="mb-3">
                                        <label for="adminConfirmPassword" class="form-label">确认新密码</label>
                                        <input type="password" class="form-control" id="adminConfirmPassword"
                                               name="confirmPassword" required>
                                    </div>
                                    <button type="button" class="btn btn-warning" onclick="changePassword()">
                                        <i class="fas fa-key me-1"></i>修改密码
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- 成功提示模态框模板 -->
<div class="modal fade" id="successModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-success text-white">
                <h5 class="modal-title" id="successModalTitle">
                    <i class="fas fa-check-circle me-2"></i>操作成功
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center">
                <div class="mb-3">
                    <i class="fas fa-check-circle fa-4x text-success"></i>
                </div>
                <h5 id="successModalMessage">操作成功！</h5>
                <div class="mt-3 text-muted">
                    <small><i class="fas fa-clock me-1"></i> <span id="countdownText">3秒后返回个人中心...</span></small>
                </div>
            </div>
            <div class="modal-footer justify-content-center">
                <button type="button" class="btn btn-success" data-bs-dismiss="modal" onclick="showAdminTab('profile')">
                    立即返回
                </button>
            </div>
        </div>
    </div>
</div>

<!-- jQuery 必须在 Bootstrap 之前 -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- Bootstrap JS Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // ==================== 核心函数定义 ====================

    // 管理员选项卡切换函数
    function showAdminTab(tabName) {
        console.log("切换到选项卡:", tabName);

        // 隐藏所有选项卡
        document.querySelectorAll('.admin-tab-content').forEach(tab => {
            tab.classList.remove('active');
        });

        // 显示选中的选项卡
        const targetTab = document.getElementById('admin-' + tabName + '-tab');
        if (targetTab) {
            targetTab.classList.add('active');
        }

        // 更新按钮显示状态
        if (tabName === 'profile') {
            document.getElementById('accountSettingsBtn').style.display = 'block';
            document.getElementById('returnToProfileBtn').style.display = 'none';
        } else if (tabName === 'settings') {
            document.getElementById('accountSettingsBtn').style.display = 'none';
            document.getElementById('returnToProfileBtn').style.display = 'block';
        }
    }

    // 显示个人信息消息
    function showAdminMessage(message, type) {
        const messageContainer = document.getElementById('adminMessageContainer');
        const messageText = document.getElementById('adminMessageText');

        if (messageContainer && messageText) {
            messageContainer.className = `alert alert-${type} alert-dismissible fade show mb-3`;
            messageText.textContent = message;
            messageContainer.style.display = 'block';

            // 5秒后自动隐藏
            setTimeout(() => {
                messageContainer.style.display = 'none';
            }, 5000);
        } else {
            console.error("消息容器未找到");
            alert(message); // 回退方案
        }
    }

    // 显示密码修改消息
    function showPasswordMessage(message, type) {
        const messageContainer = document.getElementById('passwordMessageContainer');
        const messageText = document.getElementById('passwordMessageText');

        if (messageContainer && messageText) {
            messageContainer.className = `alert alert-${type} alert-dismissible fade show mb-3`;
            messageText.textContent = message;
            messageContainer.style.display = 'block';

            // 5秒后自动隐藏
            setTimeout(() => {
                messageContainer.style.display = 'none';
            }, 5000);
        } else {
            console.error("密码消息容器未找到");
            alert(message); // 回退方案
        }
    }

    // 验证邮箱格式
    function isValidEmail(email) {
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return emailRegex.test(email);
    }

    // 验证手机号格式
    function isValidPhone(phone) {
        const phoneRegex = /^1[3-9]\d{9}$/;
        return phoneRegex.test(phone);
    }

    // 显示成功模态框
    function showSuccessModal(title, message) {
        const successModalTitle = document.getElementById('successModalTitle');
        const successModalMessage = document.getElementById('successModalMessage');

        if (successModalTitle && successModalMessage) {
            successModalTitle.innerHTML = `<i class="fas fa-check-circle me-2"></i>${title}`;
            successModalMessage.textContent = message;

            const successModal = new bootstrap.Modal(document.getElementById('successModal'));
            successModal.show();
        } else {
            console.error("成功模态框元素未找到");
        }
    }

    // ==================== 业务逻辑函数 ====================

    // 保存个人信息
    function saveProfileChanges() {
        console.log("开始保存个人信息");

        const email = document.getElementById('adminEmail')?.value;
        const phone = document.getElementById('adminPhone')?.value;
        const avatarFile = document.getElementById('adminAvatar')?.files[0];

        console.log("邮箱:", email, "手机:", phone, "头像文件:", avatarFile);

        // 验证邮箱格式
        if (!isValidEmail(email)) {
            showAdminMessage('请输入有效的电子邮箱地址！', 'danger');
            return;
        }

        // 验证手机号格式
        if (!isValidPhone(phone)) {
            showAdminMessage('请输入有效的手机号码！', 'danger');
            return;
        }

        // 显示加载状态
        const saveBtn = document.querySelector('#adminProfileForm .btn-primary');
        if (!saveBtn) {
            console.error("保存按钮未找到");
            return;
        }

        const originalText = saveBtn.innerHTML;
        saveBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> 保存中...';
        saveBtn.disabled = true;

        // 创建FormData对象
        const formData = new FormData();
        formData.append('action', 'updateProfile');
        formData.append('email', email);
        formData.append('phone', phone);

        // 如果有头像文件，添加进去
        if (avatarFile) {
            formData.append('avatar', avatarFile);
        }

        // 发送AJAX请求
        fetch('${pageContext.request.contextPath}/admin/update', {
            method: 'POST',
            body: formData
        })
            .then(response => {
                if (!response.ok) {
                    throw new Error('网络响应错误');
                }
                return response.json();
            })
            .then(data => {
                console.log("保存响应:", data);
                if (data.success) {
                    showAdminMessage(data.message, 'success');
                    // 清空文件输入
                    document.getElementById('adminAvatar').value = '';
                } else {
                    showAdminMessage(data.message, 'danger');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showAdminMessage('保存失败，请稍后重试', 'danger');
            })
            .finally(() => {
                // 恢复按钮状态
                saveBtn.innerHTML = originalText;
                saveBtn.disabled = false;
            });
    }

    // 修改密码
    // 修改密码 - 简化版本，不弹窗不跳转
    function changePassword() {
        console.log("开始修改密码");

        const currentPassword = document.getElementById('adminCurrentPassword')?.value;
        const newPassword = document.getElementById('adminNewPassword')?.value;
        const confirmPassword = document.getElementById('adminConfirmPassword')?.value;

        console.log("当前密码:", currentPassword, "新密码:", newPassword, "确认密码:", confirmPassword);

        // 验证密码
        if (newPassword.length < 6) {
            showPasswordMessage('密码长度至少6位！', 'danger');
            return;
        }

        if (newPassword !== confirmPassword) {
            showPasswordMessage('两次输入的密码不一致！', 'danger');
            return;
        }

        // 显示加载状态
        const changeBtn = document.querySelector('#adminPasswordForm .btn-warning');
        if (!changeBtn) {
            console.error("修改密码按钮未找到");
            return;
        }

        const originalText = changeBtn.innerHTML;
        changeBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> 修改中...';
        changeBtn.disabled = true;

        // 发送AJAX请求
        fetch('${pageContext.request.contextPath}/admin/update', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                action: 'changePassword',
                currentPassword: currentPassword,
                newPassword: newPassword,
                confirmPassword: confirmPassword
            })
        })
            .then(response => {
                if (!response.ok) {
                    throw new Error('网络响应错误');
                }
                return response.json();
            })
            .then(data => {
                console.log("修改密码响应:", data);
                if (data.success) {
                    showPasswordMessage(data.message, 'success');
                    // 清空表单
                    document.getElementById('adminPasswordForm').reset();

                    // 不再显示成功模态框和自动跳转
                    // showSuccessModal('密码修改成功', '您的密码已成功修改。系统将在3秒后返回个人中心...');

                    // 删除自动跳转的代码...
                } else {
                    showPasswordMessage(data.message, 'danger');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showPasswordMessage('修改失败，请稍后重试', 'danger');
            })
            .finally(() => {
                // 恢复按钮状态
                changeBtn.innerHTML = originalText;
                changeBtn.disabled = false;
            });
    }

    // ==================== 页面初始化 ====================

    // 页面加载完成后执行
    document.addEventListener('DOMContentLoaded', function() {
        console.log("管理员个人中心页面已加载");

        // 根据URL参数显示对应选项卡
        const urlParams = new URLSearchParams(window.location.search);
        const tab = urlParams.get('tab');

        if (tab === 'settings') {
            showAdminTab('settings');
        } else {
            showAdminTab('profile');
        }

        // 绑定所有按钮事件
        bindButtonEvents();

        // 头像预览功能
        const adminAvatarInput = document.getElementById('adminAvatar');
        if (adminAvatarInput) {
            adminAvatarInput.addEventListener('change', function(e) {
                const file = e.target.files[0];
                if (file) {
                    // 验证文件大小
                    if (file.size > 2 * 1024 * 1024) { // 2MB
                        showAdminMessage('文件大小不能超过2MB！', 'danger');
                        this.value = '';
                        return;
                    }

                    // 验证文件类型
                    const validTypes = ['image/jpeg', 'image/png', 'image/gif'];
                    if (!validTypes.includes(file.type)) {
                        showAdminMessage('只支持JPG、PNG、GIF格式的图片！', 'danger');
                        this.value = '';
                        return;
                    }

                    const reader = new FileReader();
                    reader.onload = function(e) {
                        const preview = document.getElementById('adminPreviewImage');
                        if (preview) {
                            preview.src = e.target.result;
                        }
                    };
                    reader.readAsDataURL(file);
                }
            });
        }

        // 关闭模态框时重置表单
        const backupModal = document.getElementById('backupDataModal');
        if (backupModal) {
            backupModal.addEventListener('hidden.bs.modal', function() {
                document.getElementById('backupType').value = 'full';
                document.getElementById('includeFiles').checked = false;
            });
        }

        // 成功模态框关闭时返回个人中心
        const successModal = document.getElementById('successModal');
        if (successModal) {
            successModal.addEventListener('hidden.bs.modal', function() {
                showAdminTab('profile');
            });
        }
    });

    // 绑定所有按钮事件
    function bindButtonEvents() {
        console.log("绑定按钮事件");

        // 选项卡切换按钮
        const accountSettingsBtn = document.getElementById('settingsTabBtn');  // 修改ID
        const returnProfileBtn = document.getElementById('profileTabBtn');     // 修改ID

        if (accountSettingsBtn) {
            console.log("找到账户设置按钮，ID:", accountSettingsBtn.id);
            accountSettingsBtn.addEventListener('click', function(e) {
                console.log("点击账户设置按钮");
                e.preventDefault();
                showAdminTab('settings');
            });
        } else {
            console.error("未找到账户设置按钮");
        }

        if (returnProfileBtn) {
            console.log("找到返回个人中心按钮，ID:", returnProfileBtn.id);
            returnProfileBtn.addEventListener('click', function(e) {
                console.log("点击返回个人中心按钮");
                e.preventDefault();
                showAdminTab('profile');
            });
        } else {
            console.error("未找到返回个人中心按钮");
        }
        // 保存个人信息按钮
        const saveProfileBtn = document.getElementById('saveProfileButton');
        if (saveProfileBtn) {
            saveProfileBtn.addEventListener('click', function() {
                console.log("点击保存个人信息按钮");
                saveProfileChanges();
            });
        }

        // 修改密码按钮
        const changePasswordBtn = document.getElementById('changePasswordButton');
        if (changePasswordBtn) {
            changePasswordBtn.addEventListener('click', function() {
                console.log("点击修改密码按钮");
                changePassword();
            });
        }

    }
</script>
</body>
</html>