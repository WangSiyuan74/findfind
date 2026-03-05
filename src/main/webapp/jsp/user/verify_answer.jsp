<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>安全验证 - 校园失物招领</title>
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

        /* 安全验证页面特定样式 */
        .verify-container {
            max-width: 500px;
            margin: 40px auto;
            padding: 40px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.08);
        }

        .verify-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .verify-icon {
            font-size: 48px;
            color: #007bff;
            margin-bottom: 15px;
        }

        .verify-title {
            font-size: 24px;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 8px;
        }

        .verify-subtitle {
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

        .question-card {
            background: #f8f9fa;
            border: 1px solid #e9ecef;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 25px;
        }

        .question-label {
            font-size: 12px;
            color: #6c757d;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 8px;
            display: block;
        }

        .security-question {
            font-size: 16px;
            color: #2c3e50;
            font-weight: 500;
            line-height: 1.5;
        }

        .answer-section {
            margin-bottom: 25px;
        }

        .answer-label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #495057;
        }

        .answer-input {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s;
            box-sizing: border-box;
        }

        .answer-input:focus {
            border-color: #007bff;
            box-shadow: 0 0 0 3px rgba(0, 123, 255, 0.15);
            outline: none;
        }

        .answer-hint {
            font-size: 12px;
            color: #6c757d;
            margin-top: 6px;
            display: block;
        }

        .button-group {
            display: flex;
            gap: 15px;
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
        }

        .btn-secondary:hover {
            border-color: #007bff;
            color: #007bff;
            background: rgba(0, 123, 255, 0.05);
        }

        .security-note {
            text-align: center;
            padding: 15px;
            background: #f8f9fa;
            border-radius: 8px;
            margin-top: 10px;
        }

        .note-text {
            font-size: 12px;
            color: #6c757d;
            line-height: 1.0;
        }

        .note-icon {
            color: #28a745;
            margin-right: 5px;
        }

        /* 响应式设计 */
        @media (max-width: 768px) {
            .verify-container {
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
        }

        @media (max-width: 576px) {
            .verify-container {
                padding: 25px;
            }

            .verify-title {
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
    <div class="verify-container">
        <!-- 头部 -->
        <div class="verify-header">
            <div class="verify-icon">
                <i class="fas fa-shield-alt"></i>
            </div>
            <h1 class="verify-title">安全验证</h1>
            <p class="verify-subtitle">
                请回答您设置的安全问题以继续重置密码
                <br>
                验证通过后，您将可以设置新的密码
            </p>
        </div>

        <!-- 错误信息 -->
        <c:if test="${not empty error}">
            <div class="error-message">
                <i class="fas fa-exclamation-circle me-2"></i>
                    ${error}
            </div>
        </c:if>

        <!-- 用户信息 -->
        <div class="user-info-card">
            <div class="user-info-icon">
                <i class="fas fa-user-circle"></i>
            </div>
            <div class="user-info-content">
                <div class="user-status">正在验证身份</div>
            </div>
        </div>

        <!-- 安全问题 -->
        <div class="question-card">
            <span class="question-label">安全问题</span>
            <div class="security-question">${securityQuestion}</div>
        </div>

        <!-- 答案输入 -->
        <form action="${pageContext.request.contextPath}/verify-answer" method="post" id="verifyForm">
            <input type="hidden" name="userId" value="${userId}">

            <div class="answer-section">
                <label for="securityAnswer" class="answer-label">
                    您的答案
                </label>
                <input type="text"
                       class="answer-input"
                       id="securityAnswer"
                       name="securityAnswer"
                       required
                       placeholder="请输入您的答案"
                       autocomplete="off"
                       autofocus>
                <span class="answer-hint">
                    请注意大小写和空格，答案将进行严格匹配
                </span>
            </div>

            <!-- 按钮 -->
            <div class="button-group">
                <button type="submit" class="btn-verify" id="verifyBtn">
                    <i class="fas fa-check-circle me-2"></i>
                    验证答案
                </button>
                <a href="${pageContext.request.contextPath}/find-account" class="btn-secondary">
                    <i class="fas fa-arrow-left me-2"></i>
                    返回上一步
                </a>
            </div>
        </form>

        <!-- 安全说明 -->
        <div class="security-note">
            <p class="note-text">
                <i class="fas fa-lock note-icon"></i>
                您的账户安全是我们的首要任务，所有验证过程均经过加密处理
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
        $('#verifyForm').on('submit', function(e) {
            const answerInput = $('#securityAnswer');
            const verifyBtn = $('#verifyBtn');

            if (!answerInput.val().trim()) {
                e.preventDefault();
                answerInput.focus();
                return;
            }

            // 防止重复提交
            verifyBtn.prop('disabled', true);
            verifyBtn.html('<i class="fas fa-spinner fa-spin me-2"></i>验证中...');
        });

        // 自动聚焦到答案输入框
        $(window).on('load', function() {
            $('#securityAnswer').focus();
        });
    });
</script>

</body>
</html>