<%-- 文件: home.jsp --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "home");
    // 启用滚动效果
    request.setAttribute("showScrollEffect", true);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>校园失物招领平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 图标 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- jQuery -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        <%-- 首页特有样式 --%>
        body {
            overflow-x: hidden;
            padding-top: 0; /* 首页使用透明导航栏，不需要顶部padding */
        }

        /* 视差滚动容器 */
        .parallax-container {
            position: relative;
            height: 100vh;
            overflow: hidden;
        }

        /* 第一张图片层 */
        .parallax-layer {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-image: url('../uploads/banners/首页大图.jpg');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            transition: all 1.5s ease;
        }

        /* 渐变遮罩层 - 修复衔接问题 */
        .gradient-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(
                    to bottom,
                    rgba(0, 0, 0, 0.4) 0%,
                    rgba(0, 0, 0, 0.2) 30%,
                    rgba(0, 0, 0, 0.1) 50%,
                    rgba(0, 0, 0, 0) 70%,
                    rgba(248, 249, 250, 0) 85%,
                    rgba(248, 249, 250, 0.3) 92%,
                    rgba(248, 249, 250, 0.6) 96%,
                    rgba(248, 249, 250, 0.8) 98%,
                    #f8f9fa 100%
            );
            z-index: 1;
        }

        /* 动态模糊遮罩层 */
        .blur-overlay {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            backdrop-filter: blur(0px);
            transition: backdrop-filter 1.5s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            z-index: 2;
        }

        /* 图片文字内容 */
        .image-content {
            text-align: center;
            color: white;
            padding: 20px;
            max-width: 800px;
            transition: all 1s ease;
            z-index: 3;
            position: relative;
        }

        .image-content h1 {
            font-size: 3.5rem;
            font-weight: bold;
            margin-bottom: 20px;
            text-shadow: 2px 2px 15px rgba(0, 0, 0, 0.7);
            letter-spacing: 1px;
        }

        .image-content p {
            font-size: 1.5rem;
            opacity: 0.95;
            text-shadow: 1px 1px 8px rgba(0, 0, 0, 0.5);
            margin-bottom: 40px;
        }

        /* 平滑过渡区域 */
        .transition-section {
            position: relative;
            height: 150px;
            background: linear-gradient(
                    to bottom,
                    rgba(248, 249, 250, 0) 0%,
                    #f8f9fa 100%
            );
            margin-top: -150px;
            z-index: 4;
        }

        /* 第二张图片的文字层 - 平滑出现 */
        .text-reveal {
            position: relative;
            min-height: 70vh;
            display: flex;
            align-items: flex-start;
            justify-content: center;
            background: #f8f9fa;
            padding: 150px 20px 60px;
            opacity: 0;
            transform: translateY(30px);
            transition: all 1.5s cubic-bezier(0.4, 0, 0.2, 1);
            margin-top: -150px;
        }

        .text-reveal.active {
            opacity: 1;
            transform: translateY(0);
        }

        /* 第二张图片的文字层改进 */
        .reveal-content {
            max-width: 900px;
            min-height: 500px;
            max-height: 550px;
            text-align: center;
            padding: 60px 40px;
            background: white;
            border-radius: 30px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
            position: relative;
            z-index: 5;
            margin-top: 60px;
        }

        /* 主标题改进 */
        .reveal-content h2 {
            color: #2c3e50;
            font-size: 3rem;
            margin-bottom: 15px;
            font-weight: 800;
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        /* 修改：统一两个框的样式 */
        .reveal-content .row.mt-4 {
            display: flex;
            justify-content: center;
            align-items: stretch;
            width: 100%;
            max-width: 900px;
            margin-left: auto;
            margin-right: auto;
            gap: 20px;
            margin-top: 20px !important;
        }

        .reveal-content .col-md-6 {
            flex: 0 0 calc(50% - 10px);
            max-width: calc(50% - 10px);
            min-height: 200px;
            display: flex;
        }

        /* 统一两个框的内边距和样式 */
        .reveal-content .rounded {
            width: 100%;
            min-width: 0;
            max-width: 100%;
            margin: 0;
            padding: 25px;
            background: linear-gradient(135deg, rgba(37, 117, 252, 0.05) 0%, rgba(106, 17, 203, 0.05) 100%);
            border-radius: 20px;
            border: 1px solid rgba(37, 117, 252, 0.1);
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            align-items: flex-start;
        }

        /* 统一行间距 */
        .reveal-content .rounded p {
            line-height: 1.8;
            margin-bottom: 0;
            text-align: left;
            width: 100%;
            padding-top: 5px;
        }

        /* 统一标题样式 */
        .reveal-content .rounded h4 {
            color: #2c3e50;
            font-size: 1.5rem;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
        }

        .reveal-content .lead {
            font-size: 1.5rem;
            color: #6c757d;
            line-height: 1.6;
            margin-bottom: 40px;
        }

        /* 卡片样式改进 */
        .reveal-content .card {
            border-radius: 20px;
            border: none;
            transition: all 0.3s ease;
            background: #fff;
            height: 100%;
        }

        .reveal-content .card:hover {
            transform: translateY(-8px);
            box-shadow: 0 15px 40px rgba(0, 0, 0, 0.15) !important;
        }

        .reveal-content .card-body {
            padding: 30px;
        }

        .reveal-content .card h4 {
            color: #2c3e50;
            font-size: 1.5rem;
        }

        .reveal-content .card .text-muted {
            color: #6c757d !important;
            font-size: 1.1rem;
            line-height: 1.8;
        }

        /* 图标样式 */
        .reveal-content .rounded-circle {
            width: 60px;
            height: 60px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* 功能特性 */
        .feature-icon {
            font-size: 3rem;
            color: #2575fc;
            margin-bottom: 20px;
        }

        /* 滚动提示 */
        .scroll-hint {
            position: absolute;
            bottom: 40px;
            left: 50%;
            transform: translateX(-50%);
            color: white;
            text-align: center;
            animation: bounce 2s infinite;
        }

        .scroll-hint i {
            font-size: 2rem;
            margin-bottom: 10px;
        }

        @keyframes bounce {
            0%, 20%, 50%, 80%, 100% {
                transform: translateX(-50%) translateY(0);
            }
            40% {
                transform: translateX(-50%) translateY(-15px);
            }
            60% {
                transform: translateX(-50%) translateY(-8px);
            }
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .image-content h1 {
                font-size: 2.2rem;
            }

            .image-content p {
                font-size: 1.1rem;
            }

            .reveal-content h2 {
                font-size: 2.2rem;
            }

            .reveal-content {
                padding: 40px 20px;
                margin-top: 30px;
            }

            /* 移动端调整两个框的布局 */
            .reveal-content .row.mt-4 {
                flex-direction: column;
                gap: 20px;
            }

            .reveal-content .col-md-6 {
                flex: 0 0 100%;
                max-width: 100%;
                min-height: auto;
            }
        }

        /* 按钮样式 */
        .btn-custom {
            background: linear-gradient(135deg, #6a11cb 0%, #2575fc 100%);
            color: white;
            border: none;
            padding: 14px 35px;
            border-radius: 35px;
            font-weight: 600;
            transition: all 0.3s;
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
            letter-spacing: 0.5px;
        }

        .btn-custom:hover {
            transform: translateY(-4px);
            box-shadow: 0 12px 25px rgba(37, 117, 252, 0.4);
            color: white;
        }

        /* 修改统计区域样式 */
        .card-header.bg-gradient-primary,
        .card-header.bg-gradient-success {
            background: white !important; /* 标题背景改为白色 */
            color: #2c3e50 !important; /* 字体颜色改为深色 */
            border-bottom: 2px solid #2575fc; /* 添加蓝色下划线 */
        }

        /* 统计卡片样式 - 减少留白 */
        .stat-card {
            text-align: center;
            padding: 12px 8px; /* 减少内边距 */
            border-radius: 10px;
            color: white;
            margin-bottom: 8px; /* 减少间距 */
            min-height: 80px; /* 减少高度 */
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .stat-card h3 {
            font-size: 1.6rem; /* 稍微减小字体 */
            margin-bottom: 0.2rem; /* 减少间距 */
            font-weight: 700;
        }

        .stat-card p {
            font-size: 0.85rem; /* 稍微减小字体 */
            margin-bottom: 0;
            opacity: 0.9;
        }

        /* 统计区域样式 - 确保高度一致 */
        .stat-section {
            min-height: 380px;
            display: flex;
            flex-direction: column;
            padding-bottom: 0 !important; /* 移除底部padding */
        }

        .stat-section .card-body {
            flex: 1;
            padding-bottom: 10px !important; /* 减少底部padding */
        }

        .stat-section .rounded {
            background-color: #f8f9fa !important;
            padding: 15px !important; /* 减少内边距 */
            border-radius: 15px !important;
            height: 100%;
            min-height: 260px; /* 减少最小高度 */
            display: flex;
            flex-direction: column;
            margin-bottom: 0 !important; /* 移除底部margin */
        }

        .stat-section .rounded .row {
            flex: 1;
            margin-bottom: 0 !important;
        }

        /* 快速操作区域 - 减少留白 */
        .quick-actions-section {
            min-height: 380px; /* 与统计区域保持一致 */
            display: flex;
            flex-direction: column;
            padding-bottom: 0 !important; /* 移除底部padding */
        }

        .quick-actions-section .card-body {
            flex: 1;
            display: flex;
            flex-direction: column;
            padding-bottom: 10px !important; /* 减少底部padding */
        }

        .quick-actions-section .d-grid {
            flex: 1;
            gap: 12px; /* 减少按钮间距 */
            margin-bottom: 0 !important; /* 移除底部margin */
        }

        /* 快速操作按钮样式 - 调整高度 */
        .quick-actions-section .btn {
            border-radius: 10px;
            padding: 14px 18px; /* 减少内边距 */
            font-size: 1rem; /* 稍微减小字体 */
            font-weight: 600;
            transition: all 0.3s ease;
            height: 55px; /* 减少高度 */
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            margin-bottom: 0 !important; /* 确保没有额外margin */
        }

        .quick-actions-section .btn i {
            font-size: 1.1rem;
            width: 28px;
        }

        /* 确保两个区域底部对齐 */
        .card.hover-effect {
            display: flex;
            flex-direction: column;
            height: 100%;
            margin-bottom: 0; /* 移除卡片底部margin */
            background-color: #fff;
        }

        .card.hover-effect .card-body {
            flex: 1;
        }

        .quick-actions-section .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
        }

        .quick-actions-section .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(37, 117, 252, 0.3);
        }

        .quick-actions-section .btn-outline-primary {
            border: 2px solid #2575fc;
            color: #2575fc;
        }

        .quick-actions-section .btn-outline-primary:hover {
            background: #2575fc;
            color: white;
            transform: translateY(-3px);
        }

        .quick-actions-section .btn-outline-info {
            border: 2px solid #17a2b8;
            color: #17a2b8;
        }

        .quick-actions-section .btn-outline-info:hover {
            background: #17a2b8;
            color: white;
            transform: translateY(-3px);
        }

        .quick-actions-section .btn-outline-success {
            border: 2px solid #28a745;
            color: #28a745;
        }

        .quick-actions-section .btn-outline-success:hover {
            background: #28a745;
            color: white;
            transform: translateY(-3px);
        }

        /* 确保两个板块容器底部对齐 */
        .container.mt-5.mb-5 .row {
            align-items: stretch; /* 拉伸子元素使其等高 */
        }

        .container.mt-5.mb-5 .col-md-8,
        .container.mt-5.mb-5 .col-md-4 {
            display: flex;
        }

        .container.mt-5.mb-5 .col-md-8 .card,
        .container.mt-5.mb-5 .col-md-4 .card {
            flex: 1; /* 让卡片填满容器高度 */
        }

        /* 卡片悬停效果 */
        .card.hover-effect:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.1) !important;
            transition: all 0.3s ease;
        }

        /* 颜色定义 */
        .bg-stat-primary { background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%); }
        .bg-stat-success { background: linear-gradient(135deg, #00b09b 0%, #96c93d 100%); }
        .bg-stat-danger { background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); }
        .bg-stat-warning { background: linear-gradient(135deg, #f6d365 0%, #fda085 100%); }
        .bg-stat-info { background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%); }
        .bg-stat-purple { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); }

        /* 原有样式 */
        .user-stats {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
        }

        .item-card .card-img-top {
            height: 180px;
            object-fit: cover;
            border-radius: 15px 15px 0 0;
        }

        .badge-type-found {
            background-color: #28a745;
        }

        /* 热门物品和最新发布卡片背景色调整 */
        .card.hover-effect .card-body {
            background-color: #fff; /* 使用白色背景，与上面容器一致 */
        }

        /* 如果希望整个卡片（包括头部）背景一致，可以设置 */
        .card.hover-effect {
            background-color: #fff;
        }

        /* 如果希望头部也保持白色背景，可以这样设置 */
        .card.hover-effect .card-header {
            background-color: #fff !important;
            color: #2c3e50 !important;
            border-bottom: 2px solid #2575fc;
        }

        /* 对于热门物品和最新发布的卡片，可以设置圆角和阴影，与其他卡片保持一致 */
        .card.hover-effect .card {
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
        }

        .card.hover-effect .card:hover {
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.15) !important;
        }

    </style>
</head>
<body>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 视差滚动区域 -->
<div class="parallax-container">
    <!-- 第一张图片层 -->
    <div class="parallax-layer" id="parallaxLayer"></div>

    <!-- 渐变遮罩层 -->
    <div class="gradient-overlay"></div>

    <!-- 动态模糊遮罩层 -->
    <div class="blur-overlay" id="blurOverlay">
        <div class="image-content">
            <h1>欢迎回来，${user.username}！</h1>
            <p class="lead">校园失物招领平台为您服务，让遗失的物品尽快回家</p>
            <div class="d-flex flex-wrap justify-content-center gap-3">
                <a href="${pageContext.request.contextPath}/item/list" class="btn btn-light btn-lg px-4 py-3" style="border-radius: 30px;">
                    <i class="fas fa-search me-2"></i> 查找物品
                </a>
                <a href="${pageContext.request.contextPath}/item/publish" class="btn btn-outline-light btn-lg px-4 py-3" style="border-radius: 30px;">
                    <i class="fas fa-plus-circle me-2"></i> 发布信息
                </a>
            </div>
        </div>
    </div>

    <!-- 滚动提示 -->
    <div class="scroll-hint">
        <i class="fas fa-chevron-down"></i>
        <p>向下滑动查看更多</p>
    </div>
</div>

<!-- 平滑过渡区域 -->
<div class="transition-section"></div>

<!-- 第二张图片的文字层 -->
<div class="text-reveal" id="textReveal">
    <div class="reveal-content">
        <div class="mb-4">
            <i class="fas fa-hands-helping fa-3x text-primary mb-3"></i>
            <h2>校园失物招领平台</h2>
            <p class="lead">连接失主与拾主，让丢失的物品尽快回家</p>
        </div>

        <div class="row mt-4">
            <div class="col-md-6 mb-4 d-flex">
                <div class="text-start p-4 rounded w-100">
                    <h4 class="mb-3"><i class="fas fa-eye text-primary me-2"></i>我们的使命</h4>
                    <p class="mb-0" style="line-height: 1.8;">
                        为校园师生提供安全便捷的失物招领平台；<br>
                        通过科技连接失主与拾主，缩短寻找时间；<br>
                        让每件失物都能找到回家的路，减少损失；<br>
                        促进校园诚信互助，构建和谐校园环境。
                    </p>
                </div>
            </div>
            <div class="col-md-6 mb-4 d-flex">
                <div class="text-start p-4 rounded w-100">
                    <h4 class="mb-3"><i class="fas fa-star text-warning me-2"></i>平台优势</h4>
                    <p class="mb-0" style="line-height: 1.8;">
                        采用智能匹配算法，确保快速精准对接；<br>
                        通过加密通信保障用户隐私安全；<br>
                        提供便捷操作界面，让使用体验更加流畅；<br>
                        建立信用体系，营造诚信互助的校园环境。
                    </p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 功能特性 -->
<div class="container py-5">
    <h2 class="text-center mb-5" style="color: #2c3e50;">平台特色功能</h2>
    <div class="row">
        <div class="col-md-4 mb-4">
            <div class="card text-center p-4 hover-effect">
                <div class="feature-icon">
                    <i class="fas fa-bullhorn"></i>
                </div>
                <h4>快速发布</h4>
                <p class="text-muted">简单几步即可发布失物或招领信息，支持图片上传和详细描述。</p>
            </div>
        </div>
        <div class="col-md-4 mb-4">
            <div class="card text-center p-4 hover-effect">
                <div class="feature-icon">
                    <i class="fas fa-search"></i>
                </div>
                <h4>智能搜索</h4>
                <p class="text-muted">按关键词、地点、时间精准搜索，快速找到匹配的物品信息。</p>
            </div>
        </div>
        <div class="col-md-4 mb-4">
            <div class="card text-center p-4 hover-effect">
                <div class="feature-icon">
                    <i class="fas fa-comments"></i>
                </div>
                <h4>安全沟通</h4>
                <p class="text-muted">通过站内信与对方联系，保护个人隐私，沟通更安全便捷。</p>
            </div>
        </div>
    </div>
</div>

<!-- 统计区域 -->
<div class="container mt-5 mb-5">
    <div class="row">
        <div class="col-md-8">
            <div class="card border-0 hover-effect">
                <div class="card-header bg-gradient-primary text-white" style="border-radius: 15px 15px 0 0;">
                    <h5 class="mb-0"><i class="fas fa-chart-line me-2"></i> 系统统计</h5>
                </div>
                <div class="card-body p-4 stat-section">
                    <div class="row h-100">
                        <!-- 平台总览 -->
                        <div class="col-md-6 mb-4 h-100">
                            <div class="p-3 rounded h-100">
                                <h5 class="text-primary mb-4"><i class="fas fa-chart-bar me-2"></i> 平台总览</h5>
                                <div class="row h-100">
                                    <div class="col-6 mb-3">
                                        <div class="stat-card bg-stat-primary">
                                            <h3>${userCount}</h3>
                                            <p>注册用户</p>
                                        </div>
                                    </div>
                                    <div class="col-6 mb-3">
                                        <div class="stat-card bg-stat-success">
                                            <h3>${itemCount}</h3>
                                            <p>物品信息</p>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="stat-card bg-stat-danger">
                                            <h3>${lostCount}</h3>
                                            <p>失物发布</p>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="stat-card bg-stat-warning">
                                            <h3>${foundCount}</h3>
                                            <p>招领发布</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 我的统计 -->
                        <div class="col-md-6 mb-4 h-100">
                            <div class="p-3 rounded h-100">
                                <h5 class="text-warning mb-4"><i class="fas fa-user-chart me-2"></i> 我的统计</h5>
                                <div class="row h-100">
                                    <div class="col-6 mb-3">
                                        <div class="stat-card bg-stat-info">
                                            <h3>${userLostCount}</h3>
                                            <p>我的失物</p>
                                        </div>
                                    </div>
                                    <div class="col-6 mb-3">
                                        <div class="stat-card bg-stat-purple">
                                            <h3>${userFoundCount}</h3>
                                            <p>我的招领</p>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="stat-card bg-stat-warning">
                                            <h3>${userPendingCount != null ? userPendingCount : 0}</h3>
                                            <p>待认领</p>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="stat-card bg-stat-success">
                                            <h3>${userSearchingCount != null ? userSearchingCount : 0}</h3>
                                            <p>寻找中</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 快速操作区域 -->
        <div class="col-md-4">
            <div class="card border-0 hover-effect h-100">
                <div class="card-header bg-gradient-success text-white" style="border-radius: 15px 15px 0 0;">
                    <h5 class="mb-0"><i class="fas fa-bolt me-2"></i> 快速操作</h5>
                </div>
                <div class="card-body p-4 quick-actions-section">
                    <div class="d-grid gap-3 h-100">
                        <a href="${pageContext.request.contextPath}/item/publish" class="btn btn-primary">
                            <i class="fas fa-plus-circle me-2"></i> 发布新信息
                        </a>
                        <a href="${pageContext.request.contextPath}/item/list" class="btn btn-outline-primary">
                            <i class="fas fa-search me-2"></i> 查找物品
                        </a>
                        <a href="${pageContext.request.contextPath}/user/profile?tab=items" class="btn btn-outline-info">
                            <i class="fas fa-list me-2"></i> 我的发布
                        </a>
                        <a href="${pageContext.request.contextPath}/user/profile" class="btn btn-outline-success">
                            <i class="fas fa-user-circle me-2"></i> 个人中心
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="container mt-5">
    <!-- 热门物品 -->
    <c:if test="${not empty hotItems}">
        <div class="card mb-4 hover-effect">
            <div class="card-header bg-warning text-white">
                <h5 class="mb-0"><i class="fas fa-fire"></i> 热门物品</h5>
            </div>
            <div class="card-body">
                <div class="row">
                    <c:forEach var="item" items="${hotItems}">
                        <div class="col-md-3 col-6 mb-3">
                            <div class="card item-card h-100 hover-effect">
                                <c:choose>
                                    <c:when test="${not empty item.imageUrl}">
                                        <!-- 直接使用数据库中的完整路径 -->
                                        <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                             class="card-img-top" alt="${item.title}">
                                    </c:when>
                                    <c:otherwise>
                                        <img src="${pageContext.request.contextPath}/images/no-image.jpg"
                                             class="card-img-top" alt="暂无图片">
                                    </c:otherwise>
                                </c:choose>
                                <div class="card-body p-3">
                                    <h6 class="card-title text-truncate">${item.title}</h6>
                                    <span class="badge badge-type-${item.type}">
                                            ${item.type == 'lost' ? '失物' : '招领'}
                                    </span>
                                    <small class="d-block text-muted mt-2">
                                        <i class="fas fa-eye"></i> ${item.viewCount} 次查看
                                    </small>
                                    <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                       class="btn btn-sm btn-outline-primary mt-2 w-100">查看详情</a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </c:if>

    <!-- 最新物品 -->
    <c:if test="${not empty latestItems}">
        <div class="card hover-effect">
            <div class="card-header bg-info text-white">
                <h5 class="mb-0"><i class="fas fa-clock"></i> 最新发布</h5>
            </div>
            <div class="card-body">
                <div class="row">
                    <c:forEach var="item" items="${latestItems}">
                        <div class="col-md-4 mb-3">
                            <div class="card h-100 hover-effect">
                                <div class="card-body">
                                    <h6 class="card-title">${item.title}</h6>
                                    <p class="card-text text-muted small text-truncate">${item.description}</p>
                                    <div class="d-flex justify-content-between align-items-center">
                                        <span class="badge bg-${item.type == 'lost' ? 'danger' : 'success'}">
                                                ${item.type == 'lost' ? '失物' : '招领'}
                                        </span>
                                        <small class="text-muted">
                                            <fmt:formatDate value="${item.createTime}" pattern="MM-dd HH:mm" />
                                        </small>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                       class="btn btn-sm btn-outline-primary mt-2 w-100">查看详情</a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </c:if>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // 卡片悬停效果
    $(document).ready(function() {
        $('.card.hover-effect').hover(
            function() {
                $(this).css('transform', 'translateY(-8px)');
                $(this).css('box-shadow', '0 15px 40px rgba(0,0,0,0.15)');
            },
            function() {
                $(this).css('transform', 'translateY(0)');
                $(this).css('box-shadow', '0 5px 15px rgba(0,0,0,0.1)');
            }
        );
    });
</script>
</body>
</html>