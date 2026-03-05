<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>重置密码 - 校园失物招领</title>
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

        /* 重置密码页面特定样式 */
        .reset-container {
            max-width: 500px;
            margin: 40px auto;
            padding: 40px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.08);
        }

        .reset-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .reset-icon {
            font-size: 48px;
            color: #007bff;
            margin-bottom: 15px;
        }

        .reset-title {
            font-size: 24px;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 8px;
        }

        .reset-subtitle {
            color: #7f8c8d;
            font-size: 14px;
            line-height: 1.5;
        }

        .user-info-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 15px;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.2);
        }

        .user-info-icon {
            font-size: 24px;
        }

        .user-info-content {
            flex: 1;
        }

        .user-account {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 5px;
        }

        .user-status {
            font-size: 13px;
            opacity: 0.9;
        }

        .password-requirements {
            background-color: #f0f9ff;
            padding: 15px;
            border-radius: 8px;
            margin: 15px 0;
            border-left: 4px solid #3b82f6;
        }

        .password-requirements p {
            margin: 0;
            font-size: 14px;
            color: #1e40af;
            line-height: 1.5;
        }

        .password-requirements i {
            color: #3b82f6;
            margin-right: 8px;
        }

        /* 统一按钮样式 */
        .button-group {
            display: flex;
            gap: 15px;
            margin-top: 25px;
            margin-bottom: 20px;
        }

        .btn-verify {
            flex: 1;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            padding: 14px;
            border-radius: 8px;
            font-size: 15px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none !important; /* 移除下划线 */
        }

        .btn-verify:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(102, 126, 234, 0.3);
            text-decoration: none !important;
            color: white !important;
        }

        .btn-secondary {
            flex: 1;
            background: white;
            color: #6c757d;
            border: 2px solid #e9ecef;
            padding: 14px;
            border-radius: 8px;
            font-size: 15px;
            font-weight: 500;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .btn-secondary:hover {
            border-color: #007bff;
            color: #007bff;
            background: rgba(0, 123, 255, 0.05);
            text-decoration: none;
        }

        /* 移除链接默认下划线 */
        .btn-link {
            text-decoration: none !important;
        }

        /* 成功信息样式 */
        .success-message {
            background-color: #f0fdf4;
            color: #15803d;
            padding: 16px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            border: 1px solid #bbf7d0;
            display: flex;
            align-items: center;
            border-left: 4px solid #16a34a;
        }

        .success-message i {
            margin-right: 10px;
        }

        /* 成功页面样式 */
        .success-container {
            text-align: center;
            padding: 40px 0;
        }

        .success-icon {
            font-size: 80px;
            color: #16a34a;
            margin-bottom: 25px;
        }

        .success-title {
            color: #166534;
            font-weight: 600;
            margin-bottom: 15px;
        }

        .success-text {
            color: #15803d;
            margin-bottom: 25px;
            font-size: 16px;
            line-height: 1.6;
        }

        /* 响应式设计 */
        @media (max-width: 768px) {
            .reset-container {
                margin: 30px 20px;
                padding: 30px;
            }

            .button-group {
                flex-direction: column;
            }

            .user-info-card {
                flex-direction: column;
                text-align: center;
                padding: 15px;
            }

            .success-icon {
                font-size: 60px;
            }
        }

        @media (max-width: 576px) {
            .reset-container {
                padding: 25px;
            }

            .reset-title {
                font-size: 20px;
            }

            .success-icon {
                font-size: 50px;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项（可以为空，因为没有对应的导航项）
    request.setAttribute("navActive", "");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<div class="container">
    <div class="reset-container">
        <!-- 头部 -->
        <div class="reset-header">
            <div class="reset-icon">
                <i class="fas fa-key"></i>
            </div>
            <h1 class="reset-title">重置密码</h1>
            <p class="reset-subtitle">
                请为您的账户设置新密码
            </p>
        </div>

        <!-- 检查是否有用户ID -->
        <c:if test="${empty userId}">
            <!-- 如果没有用户ID，显示错误 -->
            <div class="error-message">
                <i class="fas fa-exclamation-triangle me-2"></i>
                重置链接无效或已过期，请重新申请密码重置。
            </div>
            <div class="button-group">
                <a href="${pageContext.request.contextPath}/find-account" class="btn-verify btn-link">
                    <i class="fas fa-redo me-2"></i>
                    重新申请
                </a>
                <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn-secondary">
                    <i class="fas fa-arrow-left me-2"></i>
                    返回登录
                </a>
            </div>
        </c:if>

        <!-- 如果有用户ID -->
        <c:if test="${not empty userId}">
            <!-- 检查是否重置成功 -->
            <c:choose>
                <c:when test="${not empty resetSuccess}">
                    <!-- 成功页面 -->
                    <div class="success-container">
                        <div class="success-icon">
                            <i class="fas fa-check-circle"></i>
                        </div>
                        <h2 class="success-title">密码重置成功！</h2>
                        <p class="success-text">
                            您的密码已成功重置，请使用新密码登录账户。
                        </p>

                        <!-- 按钮组 -->
                        <div class="button-group">
                            <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn-verify btn-link">
                                <i class="fas fa-sign-in-alt me-2"></i>
                                立即登录
                            </a>
                            <a href="${pageContext.request.contextPath}/" class="btn-secondary">
                                <i class="fas fa-home me-2"></i>
                                返回首页
                            </a>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <!-- 显示重置表单 -->
                    <!-- 显示错误信息 -->
                    <c:if test="${not empty error}">
                        <div class="error-message">
                            <i class="fas fa-exclamation-circle me-2"></i> ${error}
                        </div>
                    </c:if>

                    <!-- 显示成功信息（来自验证成功） -->
                    <c:if test="${not empty success}">
                        <div class="success-message">
                            <i class="fas fa-check-circle me-2"></i> ${success}
                        </div>
                    </c:if>

                    <!-- 用户信息 -->
                    <div class="user-info-card">
                        <div class="user-info-icon">
                            <i class="fas fa-user-circle"></i>
                        </div>
                        <div class="user-info-content">
                            <div class="user-account">${username}</div>
                            <div class="user-status">正在重置密码</div>
                        </div>
                    </div>

                    <!-- 密码要求说明 -->
                    <div class="password-requirements">
                        <p><i class="fas fa-info-circle"></i> 密码要求：长度至少6位，建议包含字母和数字</p>
                    </div>

                    <!-- 重置密码表单 -->
                    <form method="post" action="${pageContext.request.contextPath}/reset-password" id="resetForm">
                        <input type="hidden" name="userId" value="${userId}">
                        <input type="hidden" name="username" value="${username}">

                        <div class="mb-3">
                            <label for="password" class="form-label">新密码 *</label>
                            <input type="password"
                                   class="form-control"
                                   id="password"
                                   name="password"
                                   required
                                   minlength="6"
                                   placeholder="请输入至少6位的新密码"
                                   autocomplete="new-password">
                        </div>

                        <div class="mb-3">
                            <label for="confirm_password" class="form-label">确认新密码 *</label>
                            <input type="password"
                                   class="form-control"
                                   id="confirm_password"
                                   name="confirm_password"
                                   required
                                   minlength="6"
                                   placeholder="请再次输入新密码"
                                   autocomplete="new-password">
                        </div>

                        <!-- 按钮组 -->
                        <div class="button-group">
                            <button type="submit" class="btn-verify" id="resetBtn">
                                <i class="fas fa-key me-2"></i>
                                重置密码
                            </button>
                            <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn-secondary">
                                <i class="fas fa-arrow-left me-2"></i>
                                返回登录
                            </a>
                        </div>
                    </form>
                </c:otherwise>
            </c:choose>
        </c:if>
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
        // 密码一致性验证
        $('#confirm_password').on('input', function() {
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

        // 表单提交前的验证
        $('#resetForm').submit(function() {
            const password = $('#password').val();
            const confirmPassword = $('#confirm_password').val();
            const resetBtn = $('#resetBtn');

            // 验证密码长度
            if (password.length < 6) {
                alert('密码长度至少需要6位！');
                $('#password').focus();
                return false;
            }

            // 验证密码一致性
            if (password !== confirmPassword) {
                alert('两次输入的密码不一致，请重新输入！');
                $('#confirm_password').focus();
                return false;
            }

            // 防止重复提交
            resetBtn.prop('disabled', true);
            resetBtn.html('<i class="fas fa-spinner fa-spin me-2"></i>重置中...');

            return true;
        });

        // 自动聚焦到密码输入框
        $(window).on('load', function() {
            if ($('#password').length > 0) {
                $('#password').focus();
            }
        });
    });
</script>

</body>
</html>