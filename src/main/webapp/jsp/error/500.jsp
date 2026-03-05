<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>500 - 服务器内部错误</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .error-container {
            max-width: 700px;
            padding: 40px;
            background-color: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }
        .error-icon {
            font-size: 6rem;
            color: #dc3545;
            margin-bottom: 20px;
        }
        .error-code {
            font-size: 5rem;
            font-weight: bold;
            color: #343a40;
            margin-bottom: 10px;
        }
        .error-message {
            font-size: 1.5rem;
            color: #6c757d;
            margin-bottom: 20px;
        }
        .error-details {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 15px;
            margin: 20px 0;
            font-family: 'Courier New', monospace;
            font-size: 0.9rem;
            max-height: 200px;
            overflow-y: auto;
        }
    </style>
</head>
<body>
<div class="error-container">
    <div class="text-center">
        <div class="error-icon">
            <i class="fas fa-server"></i>
        </div>

        <div class="error-code">500</div>

        <div class="error-message">
            服务器内部错误
        </div>
    </div>

    <div class="alert alert-danger" role="alert">
        <i class="fas fa-exclamation-circle me-2"></i>
        抱歉，服务器遇到了意外情况，无法完成您的请求
    </div>

    <!-- 显示异常信息（仅在开发环境） -->
    <% if (request.getAttribute("javax.servlet.error.exception") != null) {
        Throwable exception = (Throwable) request.getAttribute("javax.servlet.error.exception");
    %>
    <div class="error-details">
        <strong>错误信息：</strong><br>
        <%= exception.getMessage() %>

        <% if (exception.getCause() != null) { %>
        <br><br><strong>原因：</strong><br>
        <%= exception.getCause().getMessage() %>
        <% } %>

        <br><br><strong>堆栈跟踪：</strong><br>
        <%
            java.io.PrintWriter writer = new java.io.PrintWriter(out);
            exception.printStackTrace(writer);
        %>
    </div>
    <% } else { %>
    <div class="alert alert-info" role="alert">
        <i class="fas fa-lightbulb me-2"></i>
        建议：请稍后重试，如果问题持续存在，请联系管理员
    </div>
    <% } %>

    <div class="row mt-4">
        <div class="col-md-4 mb-2">
            <a href="${pageContext.request.contextPath}/jsp/index.jsp" class="btn btn-primary w-100">
                <i class="fas fa-home"></i> 返回首页
            </a>
        </div>
        <div class="col-md-4 mb-2">
            <a href="javascript:history.back()" class="btn btn-outline-secondary w-100">
                <i class="fas fa-arrow-left"></i> 返回上一页
            </a>
        </div>
        <div class="col-md-4 mb-2">
            <a href="javascript:location.reload()" class="btn btn-outline-primary w-100">
                <i class="fas fa-redo"></i> 重新加载
            </a>
        </div>
    </div>

    <hr class="my-4">

    <div class="text-center text-muted small">
        <p>请尝试以下操作：</p>
        <ol class="list-group list-group-numbered list-group-flush">
            <li class="list-group-item border-0">检查网络连接是否正常</li>
            <li class="list-group-item border-0">清除浏览器缓存和Cookie</li>
            <li class="list-group-item border-0">等待几分钟后重试</li>
            <li class="list-group-item border-0">联系技术支持</li>
        </ol>

        <div class="mt-3">
            <p>
                <i class="fas fa-envelope"></i> support@lostfound.edu<br>
                <i class="fas fa-phone"></i> (010) 1234-5678<br>
                <i class="fas fa-clock"></i> 工作时间：周一至周五 9:00-18:00
            </p>
        </div>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
