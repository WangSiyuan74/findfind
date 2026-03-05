<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>服务条款 - 校园失物招领平台</title>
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
            <h2 class="mb-0"><i class="fas fa-file-contract"></i> 服务条款</h2>
        </div>

        <div class="p-4">
            <div class="content-section">
                <h4>1. 服务说明</h4>
                <p>校园失物招领平台是一个为校园师生提供失物招领服务的在线平台。用户可以通过本平台发布丢失或捡到的物品信息，帮助物品尽快找到失主。</p>
            </div>

            <div class="content-section">
                <h4>2. 用户责任</h4>
                <ul class="ps-4">
                    <li>用户应提供真实、准确、完整的物品信息</li>
                    <li>不得发布虚假信息或恶意信息</li>
                    <li>尊重他人隐私，不得泄露他人个人信息</li>
                    <li>遵守校园规定和国家法律法规</li>
                </ul>
            </div>

            <div class="content-section">
                <h4>3. 物品认领</h4>
                <ul class="ps-4">
                    <li>认领物品时需提供有效证明</li>
                    <li>贵重物品认领需双方到场确认</li>
                    <li>平台仅提供信息交流服务，不承担物品保管责任</li>
                </ul>
            </div>

            <div class="content-section">
                <h4>4. 隐私保护</h4>
                <p>我们承诺保护用户隐私，用户的个人信息仅用于平台服务，不会泄露给第三方。</p>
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