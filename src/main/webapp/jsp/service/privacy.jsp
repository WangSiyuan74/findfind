<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>隐私政策 - 校园失物招领平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        body {
            padding-top: 70px; /* 为固定导航栏留出空间 */
        }

        .content-section {
            margin-bottom: 30px;
        }

        .content-section h4 {
            color: #2c3e50;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 2px solid #f0f0f0;
        }

        /* 返回按钮放在内容下方 */
        .return-bar {
            background-color: transparent;
            padding: 20px 0 0 0;
            margin-top: 30px;
        }

        @media (max-width: 768px) {
            .content-container {
                margin: 30px 20px;
                padding: 30px;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 主要内容 -->
<div class="container mt-4">
    <div class="content-container">
        <div class="card-header-custom">
            <h2 class="mb-0"><i class="fas fa-shield-alt"></i> 隐私政策</h2>
        </div>

        <div class="p-4">
            <div class="content-section">
                <h4>1. 信息收集</h4>
                <p>我们收集的信息包括：</p>
                <ul class="ps-4">
                    <li>注册信息（用户名、邮箱、手机号）</li>
                    <li>发布的物品信息</li>
                    <li>用户互动信息（评论、消息）</li>
                    <li>设备信息和访问日志</li>
                </ul>
            </div>

            <div class="content-section">
                <h4>2. 信息使用</h4>
                <ul class="ps-4">
                    <li>提供和改进平台服务</li>
                    <li>验证用户身份</li>
                    <li>处理物品认领事宜</li>
                    <li>发送重要通知</li>
                </ul>
            </div>

            <div class="content-section">
                <h4>3. 信息保护</h4>
                <p>我们采取合理的安全措施保护用户信息，防止未经授权的访问、使用或泄露。</p>
            </div>

            <div class="content-section">
                <h4>4. 信息共享</h4>
                <p>我们不会出售、交易或出租用户的个人信息给第三方，除非：</p>
                <ul class="ps-4">
                    <li>获得用户明确同意</li>
                    <li>法律要求或政府机构要求</li>
                    <li>保护平台、用户或公众的安全</li>
                </ul>
            </div>

            <div class="alert alert-info mt-4">
                <i class="fas fa-info-circle"></i> 最后更新：2025年12月13日
            </div>

            <!-- 返回按钮放在内容下方 -->
            <div class="return-bar text-center">
                <a href="javascript:history.back()" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> 返回上一页
                </a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-outline-primary ms-2">
                    <i class="fas fa-home me-1"></i> 返回首页
                </a>
            </div>
        </div>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>