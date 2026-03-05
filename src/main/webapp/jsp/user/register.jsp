<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户注册 - 校园失物招领</title>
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

        /* 注册页面特定样式补充 */
        .register-container {
            max-width: 500px;
        }

        /* 安全提示 */
        .security-note {
            background-color: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            margin: 15px 0;
            border-left: 4px solid #28a745;
        }

        .security-note p {
            margin: 0;
            font-size: 13px;
            color: #6c757d;
            line-height: 1.5;
        }

        .security-note i {
            color: #28a745;
            margin-right: 8px;
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "register");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<div class="container">
    <div class="auth-container register-container">
        <!-- 头部 -->
        <div class="auth-header">
            <div class="auth-icon">
                <i class="fas fa-user-plus"></i>
            </div>
            <h1 class="auth-title">用户注册</h1>
            <p class="auth-subtitle">
                创建新账户，开始使用失物招领服务
            </p>
        </div>

        <!-- 错误信息 -->
        <% if (request.getAttribute("error") != null) { %>
        <div class="error-message">
            <i class="fas fa-exclamation-circle me-2"></i>
            <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <!-- 注册表单 -->
        <form action="${pageContext.request.contextPath}/register" method="post" id="registerForm">
            <div class="mb-3">
                <label for="username" class="form-label">用户名 *</label>
                <input type="text"
                       class="form-control"
                       id="username"
                       name="username"
                       required
                       placeholder="请输入用户名（3-20位字母数字）"
                       autocomplete="username">
            </div>

            <div class="mb-3">
                <label for="email" class="form-label">邮箱地址 *</label>
                <input type="email"
                       class="form-control"
                       id="email"
                       name="email"
                       required
                       placeholder="请输入有效邮箱地址"
                       autocomplete="email">
            </div>

            <div class="mb-3">
                <label for="password" class="form-label">密码 *</label>
                <input type="password"
                       class="form-control"
                       id="password"
                       name="password"
                       required
                       placeholder="请输入密码（至少6位）"
                       autocomplete="new-password">
            </div>

            <div class="mb-3">
                <label for="confirmPassword" class="form-label">确认密码 *</label>
                <input type="password"
                       class="form-control"
                       id="confirmPassword"
                       name="confirmPassword"
                       required
                       placeholder="请再次输入密码"
                       autocomplete="new-password">
            </div>

            <div class="mb-3">
                <label for="securityQuestion" class="form-label">安全问题 *</label>
                <select class="form-control" id="securityQuestion" name="securityQuestion" required>
                    <option value="">请选择一个安全问题</option>
                    <option value="您的出生地是？">您的出生地是？</option>
                    <option value="您母亲的姓名是？">您母亲的姓名是？</option>
                    <option value="您的第一所小学是？">您的第一所小学是？</option>
                    <option value="您最喜爱的宠物名字是？">您最喜爱的宠物名字是？</option>
                    <option value="您的童年昵称是？">您的童年昵称是？</option>
                </select>
            </div>

            <div class="mb-3">
                <label for="securityAnswer" class="form-label">安全问题答案 *</label>
                <input type="text"
                       class="form-control"
                       id="securityAnswer"
                       name="securityAnswer"
                       required
                       placeholder="请输入安全问题的答案">
            </div>

            <!-- 安全提示 -->
            <div class="security-note">
                <p><i class="fas fa-shield-alt"></i> 安全问题用于账户安全验证，请确保答案准确且容易记住。</p>
            </div>

            <div class="mb-3 form-check">
                <input type="checkbox" class="form-check-input" id="agreeTerms" name="agreeTerms" required>
                <label class="form-check-label" for="agreeTerms">
                    我已阅读并同意 <a href="${pageContext.request.contextPath}/jsp/service/terms.jsp" target="_blank">服务条款</a> 和 <a href="${pageContext.request.contextPath}/jsp/service/privacy.jsp" target="_blank">隐私政策</a>
                </label>
            </div>

            <button type="submit" class="btn-auth" id="registerBtn">
                <i class="fas fa-user-plus me-2"></i>
                注册账户
            </button>
        </form>

        <!-- 链接 -->
        <div class="auth-links">
            <p>已有账户？ <a href="${pageContext.request.contextPath}/jsp/user/login.jsp">立即登录</a></p>
        </div>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    $(document).ready(function() {
        // 密码匹配验证
        $('#confirmPassword').on('input', function() {
            const password = $('#password').val();
            const confirmPassword = $(this).val();

            if (confirmPassword && password !== confirmPassword) {
                $(this).addClass('is-invalid');
                $(this).removeClass('is-valid');
            } else if (confirmPassword) {
                $(this).removeClass('is-invalid');
                $(this).addClass('is-valid');
            } else {
                $(this).removeClass('is-invalid is-valid');
            }
        });

        // 表单提交处理
        $('#registerForm').on('submit', function(e) {
            const password = $('#password').val();
            const confirmPassword = $('#confirmPassword').val();

            if (password !== confirmPassword) {
                e.preventDefault();
                $('#confirmPassword').focus();
                return false;
            }

            const registerBtn = $('#registerBtn');

            // 防止重复提交
            registerBtn.prop('disabled', true);
            registerBtn.html('<i class="fas fa-spinner fa-spin me-2"></i>注册中...');
        });

        // 自动聚焦到用户名输入框
        $(window).on('load', function() {
            $('#username').focus();
        });
    });
</script>

</body>
</html>