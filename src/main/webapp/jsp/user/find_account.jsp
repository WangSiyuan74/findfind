<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>找回密码 - 校园失物招领</title>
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

        /* 找回密码页面特定样式 */
        .find-container {
            max-width: 500px;
            margin: 40px auto;
            padding: 40px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.08);
        }

        .find-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .find-icon {
            font-size: 48px;
            color: #007bff;
            margin-bottom: 15px;
        }

        .find-title {
            font-size: 24px;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 8px;
        }

        .find-subtitle {
            color: #7f8c8d;
            font-size: 14px;
            line-height: 1.5;
        }

        /* 按钮组 - 与其他页面保持一致 */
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
        }

        .btn-verify:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(102, 126, 234, 0.3);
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
        }

        /* 帮助信息框 - 蓝色主题 */
        .help-info {
            background: linear-gradient(135deg, #e9f1ff 0%, #f0f7ff 100%);
            border: 2px solid #3b82f6;
            border-radius: 15px;
            padding: 25px;
            margin-top: 30px;
            position: relative;
            overflow: hidden;
        }

        .help-info::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: linear-gradient(to bottom, #3b82f6, #1d4ed8);
        }

        .help-title {
            display: flex;
            align-items: center;
            gap: 12px;
            color: #1e40af;
            font-weight: 700;
            font-size: 18px;
            margin-bottom: 15px;
        }

        .help-title i {
            color: #3b82f6;
        }

        .help-content p {
            margin-bottom: 10px;
            color: #374151;
            line-height: 1.6;
        }

        .help-steps {
            margin-left: 20px;
            margin-top: 10px;
            margin-bottom: 15px;
        }

        .help-steps li {
            margin-bottom: 8px;
            color: #4b5563;
            line-height: 1.5;
        }

        .help-steps li strong {
            color: #1e40af;
        }

        .help-content p i {
            color: #3b82f6;
        }

        /* 信息提示样式 */
        .info-message {
            background-color: #d1ecf1;
            color: #0c5460;
            padding: 12px 15px;
            border-radius: 6px;
            margin-bottom: 20px;
            border: 1px solid #bee5eb;
            display: flex;
            align-items: center;
        }

        .info-message i {
            margin-right: 10px;
        }

        /* 响应式设计 */
        @media (max-width: 768px) {
            .find-container {
                margin: 30px 20px;
                padding: 30px;
            }

            .button-group {
                flex-direction: column;
            }

            .help-info {
                padding: 20px;
            }
        }

        @media (max-width: 576px) {
            .find-container {
                padding: 25px;
            }

            .find-title {
                font-size: 20px;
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
    <div class="find-container">
        <!-- 头部 -->
        <div class="find-header">
            <div class="find-icon">
                <i class="fas fa-search"></i>
            </div>
            <h1 class="find-title">找回密码</h1>
            <p class="find-subtitle">
                请输入您的用户名或邮箱以找回密码
                <br>
                系统将通过您设置的安全问题验证您的身份
            </p>
        </div>

        <!-- 错误信息 -->
        <c:if test="${not empty error}">
            <div class="error-message">
                <i class="fas fa-exclamation-circle me-2"></i>
                    ${error}
            </div>
        </c:if>

        <!-- 信息提示 -->
        <c:if test="${not empty info}">
            <div class="info-message">
                <i class="fas fa-info-circle me-2"></i>
                    ${info}
            </div>
        </c:if>

        <!-- 查找账户表单 -->
        <form action="${pageContext.request.contextPath}/find-account" method="post" id="findForm">
            <div class="mb-4">
                <label for="usernameOrEmail" class="form-label">
                    用户名或邮箱 *
                </label>
                <input type="text"
                       class="form-control"
                       id="usernameOrEmail"
                       name="usernameOrEmail"
                       required
                       placeholder="请输入您的用户名或注册邮箱"
                       autocomplete="off"
                       autofocus>
                <div class="form-text">
                    请输入您注册时使用的用户名或邮箱地址
                </div>
            </div>

            <!-- 按钮组 -->
            <div class="button-group">
                <button type="submit" class="btn-verify" id="findBtn">
                    <i class="fas fa-search me-2"></i>
                    下一步
                </button>
                <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn-secondary">
                    <i class="fas fa-arrow-left me-2"></i>
                    返回登录
                </a>
            </div>
        </form>

        <!-- 帮助信息框 -->
        <div class="help-info">
            <div class="help-title">
                <i class="fas fa-info-circle"></i>
                功能演示说明
            </div>
            <div class="help-content">
                <p>本系统使用<strong>安全问题验证</strong>机制找回密码：</p>
                <ol class="help-steps">
                    <li>输入您注册时使用的<strong>用户名或邮箱</strong>。</li>
                    <li>系统将显示您注册时设置的<strong>安全问题</strong>。</li>
                    <li>回答该问题，验证通过后即可重置密码。</li>
                </ol>
                <p style="margin-top: 10px;">
                    <i class="fas fa-lightbulb me-2"></i>
                    提示：请确保输入的信息与注册时一致，系统将严格匹配安全问题的答案。
                </p>
            </div>
        </div>

        <!-- 底部提示 -->
        <div class="text-center mt-4">
            <p class="mb-0" style="color: #6c757d; font-size: 14px;">
                <i class="fas fa-question-circle me-2"></i>
                忘记了用户名或邮箱？请联系平台管理员获取帮助
            </p>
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
        // 表单提交处理
        $('#findForm').on('submit', function(e) {
            const input = $('#usernameOrEmail').val().trim();
            const findBtn = $('#findBtn');

            if (!input) {
                e.preventDefault();
                alert('请输入用户名或邮箱');
                $('#usernameOrEmail').focus();
                return false;
            }

            // 防止重复提交
            findBtn.prop('disabled', true);
            findBtn.html('<i class="fas fa-spinner fa-spin me-2"></i>查找中...');
        });

        // 自动聚焦到输入框
        $(window).on('load', function() {
            $('#usernameOrEmail').focus();
        });

        // 5秒后自动关闭消息提示
        setTimeout(function() {
            $('.error-message, .info-message').fadeOut(500);
        }, 5000);
    });
</script>

</body>
</html>