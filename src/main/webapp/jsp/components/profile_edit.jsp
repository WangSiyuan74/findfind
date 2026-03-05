<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑个人信息 - 校园失物招领平台</title>

    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">

    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <!-- 引入公共样式 -->
    <%@ include file="../common/common-styles.jsp" %>

    <!-- 编辑页面特有样式 -->
    <style>
        /* 统一风格样式 - 与 inbox.jsp 保持一致 */
        :root {
            --primary-gradient: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            --warning-gradient: linear-gradient(135deg, #f6c23e 0%, #daa520 100%);
        }

        body {
            padding-top: 70px;
            background-color: #f8f9fc;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        /* 返回按钮区域 - 与 inbox.jsp 相同 */
        .back-button-container {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            padding: 15px 0;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        /* 卡片样式统一 */
        .card {
            border: none;
            border-radius: 0.5rem;
            box-shadow: 0 0.15rem 1.75rem 0 rgba(58, 59, 69, 0.15);
            margin-bottom: 1.5rem;
            overflow: hidden;
        }

        .card-header {
            background: var(--primary-gradient);
            border-bottom: none;
            padding: 1rem 1.25rem;
            color: white;
        }

        .card-header h4, .card-header h5 {
            margin: 0;
            color: white;
        }

        /* 按钮样式统一 */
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

        /* 表单样式 */
        .form-label {
            font-weight: 500;
            color: #5a5c69;
        }

        .form-control:focus {
            border-color: #2575fc;
            box-shadow: 0 0 0 0.2rem rgba(37, 117, 252, 0.25);
        }

        .form-text {
            color: #6c757d;
            font-size: 0.875rem;
        }

        /* 只读字段样式 */
        .form-control[readonly] {
            background-color: #f8f9fa;
            border-color: #e3e6f0;
        }

        /* 行间距 */
        .row.mb-3 {
            margin-bottom: 1.5rem !important;
        }

        @media (max-width: 768px) {
            .col-md-6 {
                margin-bottom: 1rem;
            }

            .card-body {
                padding: 1rem;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "profile");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<!-- 引入公共页头 -->
<%@ include file="../common/common-header.jsp" %>

<!-- 返回按钮区域 - 与 inbox.jsp 相同样式 -->
<div class="container-fluid">
    <div class="back-button-container">
        <div class="container">
            <a href="javascript:history.back()" class="btn btn-outline-secondary">
                <i class="fas fa-arrow-left me-1"></i> 返回上一页
            </a>
            <a href="${pageContext.request.contextPath}/profile" class="btn btn-outline-primary ms-2">
                <i class="fas fa-user me-1"></i> 个人中心
            </a>
        </div>
    </div>
</div>

<div class="container mt-4 mb-5">
    <div class="row justify-content-center">
        <div class="col-lg-10">
            <!-- 编辑个人信息卡片 -->
            <div class="card mb-4">
                <div class="card-header">
                    <h5 class="mb-0"><i class="fas fa-user-edit me-2"></i> 编辑个人信息</h5>
                </div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/user/update" method="post">
                        <input type="hidden" name="action" value="profile">

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="username" class="form-label">用户名</label>
                                <input type="text" class="form-control" id="username"
                                       value="${user.username}" readonly>
                                <div class="form-text">用户名不可修改</div>
                            </div>
                            <div class="col-md-6">
                                <label for="email" class="form-label">邮箱</label>
                                <input type="email" class="form-control" id="email" name="email"
                                       value="${user.email}" required>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="phone" class="form-label">手机号</label>
                                <input type="tel" class="form-control" id="phone" name="phone"
                                       value="${user.phone}" maxlength="11" required>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label class="form-label">注册时间</label>
                                <input type="text" class="form-control"
                                       value="<fmt:formatDate value="${user.createTime}" pattern="yyyy-MM-dd"/>" readonly>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">用户角色</label>
                                <input type="text" class="form-control"
                                       value="${user.role == 'admin' ? '管理员' : '普通用户'}" readonly>
                            </div>
                        </div>

                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-save me-1"></i> 保存修改
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- 修改密码卡片 -->
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0"><i class="fas fa-lock me-2"></i> 修改密码</h5>
                </div>
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/user/update" method="post" id="passwordForm">
                        <input type="hidden" name="action" value="password">

                        <div class="mb-3">
                            <label for="current_password" class="form-label">当前密码</label>
                            <input type="password" class="form-control" id="current_password"
                                   name="current_password" required>
                        </div>

                        <div class="mb-3">
                            <label for="new_password" class="form-label">新密码</label>
                            <input type="password" class="form-control" id="new_password"
                                   name="new_password" required minlength="6">
                            <div class="form-text">密码长度至少6位</div>
                        </div>

                        <div class="mb-3">
                            <label for="confirm_password" class="form-label">确认新密码</label>
                            <input type="password" class="form-control" id="confirm_password"
                                   name="confirm_password" required>
                        </div>

                        <div class="d-grid">
                            <button type="submit" class="btn btn-warning">
                                <i class="fas fa-key me-1"></i> 修改密码
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // 密码验证脚本
    document.getElementById('passwordForm').addEventListener('submit', function(e) {
        const newPassword = document.getElementById('new_password').value;
        const confirmPassword = document.getElementById('confirm_password').value;

        if (newPassword !== confirmPassword) {
            e.preventDefault();
            alert('两次输入的新密码不一致！');
            return false;
        }

        if (newPassword.length < 6) {
            e.preventDefault();
            alert('密码长度至少6位！');
            return false;
        }

        return true;
    });
</script>

<!-- 引入公共页脚 -->
<%@ include file="../common/common-footer.jsp" %>
</body>
</html>