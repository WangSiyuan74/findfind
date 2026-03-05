<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>404 - 页面未找到</title>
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
            max-width: 600px;
            text-align: center;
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
            margin-bottom: 30px;
        }
    </style>
</head>
<body>
<div class="error-container">
    <div class="error-icon">
        <i class="fas fa-exclamation-triangle"></i>
    </div>

    <div class="error-code">404</div>

    <div class="error-message">
        哎呀！您访问的页面不存在
    </div>

    <div class="alert alert-warning" role="alert">
        <i class="fas fa-info-circle me-2"></i>
        可能的原因：页面已被删除、地址输入错误或链接已失效
    </div>

    <div class="row mt-4">
        <div class="col-md-6 mb-2">
            <a href="${pageContext.request.contextPath}/jsp/index.jsp" class="btn btn-primary w-100">
                <i class="fas fa-home"></i> 返回首页
            </a>
        </div>
        <div class="col-md-6 mb-2">
            <a href="${pageContext.request.contextPath}/item/list" class="btn btn-outline-primary w-100">
                <i class="fas fa-list"></i> 浏览物品
            </a>
        </div>
    </div>

    <div class="mt-4">
        <a href="javascript:history.back()" class="btn btn-outline-secondary">
            <i class="fas fa-arrow-left"></i> 返回上一页
        </a>
    </div>

    <hr class="my-4">

    <div class="text-muted small">
        <p>如果您认为这是个错误，请联系管理员：</p>
        <p>
            <i class="fas fa-envelope"></i> support@lostfound.edu<br>
            <i class="fas fa-phone"></i> (010) 1234-5678
        </p>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>