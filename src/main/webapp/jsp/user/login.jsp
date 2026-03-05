<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>用户登录 - 校园失物招领</title>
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

    /* 登录页面特定样式补充 */
    .login-container {
      max-width: 450px;
    }
  </style>
</head>
<body>
<%
  // 设置导航活跃项
  request.setAttribute("navActive", "login");
  // 不显示滚动效果
  request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<div class="container">
  <div class="auth-container login-container">
    <!-- 头部 -->
    <div class="auth-header">
      <div class="auth-icon">
        <i class="fas fa-sign-in-alt"></i>
      </div>
      <h1 class="auth-title">用户登录</h1>
      <p class="auth-subtitle">
        登录您的账户，开始使用失物招领服务
      </p>
    </div>

    <!-- 错误信息 -->
    <% if (request.getAttribute("error") != null) { %>
    <div class="error-message">
      <i class="fas fa-exclamation-circle me-2"></i>
      <%= request.getAttribute("error") %>
    </div>
    <% } %>

    <!-- 登录表单 -->
    <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm">
      <div class="mb-3">
        <label for="username" class="form-label">用户名/邮箱</label>
        <input type="text"
               class="form-control"
               id="username"
               name="username"
               required
               placeholder="请输入用户名或邮箱"
               autocomplete="username">
      </div>

      <div class="mb-3">
        <label for="password" class="form-label">密码</label>
        <input type="password"
               class="form-control"
               id="password"
               name="password"
               required
               placeholder="请输入密码"
               autocomplete="current-password">
      </div>

      <button type="submit" class="btn-auth" id="loginBtn">
        <i class="fas fa-sign-in-alt me-2"></i>
        登录
      </button>
    </form>

    <!-- 链接 -->
    <div class="auth-links">
      <div class="row">
        <div class="col-6 text-start">
          <a href="${pageContext.request.contextPath}/jsp/user/find_account.jsp">
            <i class="fas fa-key"></i> 忘记密码？
          </a>
        </div>
        <div class="col-6 text-end">
          <a href="${pageContext.request.contextPath}/jsp/user/register.jsp">
            <i class="fas fa-user-plus"></i> 注册新账户
          </a>
        </div>
      </div>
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
    $('#loginForm').on('submit', function(e) {
      const loginBtn = $('#loginBtn');

      // 防止重复提交
      loginBtn.prop('disabled', true);
      loginBtn.html('<i class="fas fa-spinner fa-spin me-2"></i>登录中...');
    });

    // 自动聚焦到用户名输入框
    $(window).on('load', function() {
      $('#username').focus();
    });
  });
</script>

</body>
</html>