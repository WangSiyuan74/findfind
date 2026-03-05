<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "home");
    // 开启滚动效果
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

        /* 按钮样式改进 */
        .reveal-content .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            font-weight: 600;
            font-size: 1.1rem;
            padding: 15px 35px;
            border-radius: 50px;
            transition: all 0.3s ease;
        }

        .reveal-content .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(37, 117, 252, 0.3);
        }

        .reveal-content .btn-outline-primary {
            border: 2px solid #2575fc;
            color: #2575fc;
            font-weight: 600;
            font-size: 1.1rem;
            padding: 15px 35px;
            border-radius: 50px;
            transition: all 0.3s ease;
        }

        .reveal-content .btn-outline-primary:hover {
            background: #2575fc;
            color: white;
            transform: translateY(-3px);
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .reveal-content {
                padding: 40px 20px;
                margin-top: 30px;
            }

            .reveal-content h2 {
                font-size: 2.2rem;
            }

            .reveal-content .lead {
                font-size: 1.2rem;
            }

            .reveal-content .btn-primary,
            .reveal-content .btn-outline-primary {
                padding: 12px 25px;
                font-size: 1rem;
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

        /* 功能特性 */
        .feature-icon {
            font-size: 3rem;
            color: #2575fc;
            margin-bottom: 20px;
        }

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

        /* 修改快速开始和使用帮助区域 */
        .card-header.bg-gradient-primary,
        .card-header.bg-gradient-info {
            background: white !important; /* 标题背景改为白色 */
            color: #2c3e50 !important; /* 字体颜色改为深色 */
            border-bottom: 2px solid #2575fc; /* 添加蓝色下划线 */
        }

        /* 修改快速开始区域内部样式 */
        .card-body .rounded {
            background-color: #f8f9fa;
            padding: 20px !important; /* 增加内边距 */
        }

        /* 修改标题颜色 */
        .card-body .rounded h5 {
            color: #2c3e50 !important; /* 确保标题为黑色 */
        }

        /* 修改列表颜色 */
        .card-body ol, .card-body ul {
            color: #333; /* 列表文字改为深色 */
        }

        .card-body li {
            color: #333; /* 列表项文字改为深色 */
        }

        /* 统一注册和登录按钮为蓝色 */
        .btn-primary, .btn-warning.text-white {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            color: white !important;
            border-radius: 25px;
            padding: 10px 25px;
        }

        .btn-warning.text-white:hover {
            background: linear-gradient(135deg, #1c6ae4 0%, #5a0db9 100%);
            color: white !important;
        }

        /* 调整使用帮助区域的底部间距 */
        .card-body.p-4 {
            padding-bottom: 10px !important; /* 减少底部留白 */
        }

        /* 调整查看帮助文档按钮 */
        .btn-outline-info {
            border-color: #2575fc;
            color: #2575fc;
            margin-top: 10px; /* 减少上方间距 */
        }

        .btn-outline-info:hover {
            background-color: #2575fc;
            color: white;
        }

        /* 调整常见问题列表 */
        .list-unstyled li {
            margin-bottom: 8px; /* 减少列表项间距 */
            color: #333; /* 改为深色 */
        }

        .list-unstyled li i {
            color: #2575fc; /* 图标改为蓝色 */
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
        @media (max-width: 992px) {
            .navbar-nav .nav-item {
                margin-left: 10px;
                margin-right: 10px;
            }

            .image-content h1 {
                font-size: 2.8rem;
            }

            .image-content p {
                font-size: 1.3rem;
            }
        }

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
            }
        }

        /* 页脚优化 */
        .footer {
            margin-top: 20px;
        }

    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "home");
    // 开启滚动效果
    request.setAttribute("showScrollEffect", true);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 视差滚动区域 -->
<div class="parallax-container">
    <!-- 第一张图片层 -->
    <div class="parallax-layer" id="parallaxLayer"></div>

    <!-- 渐变遮罩层 - 修复衔接 -->
    <div class="gradient-overlay"></div>

    <!-- 动态模糊遮罩层 -->
    <div class="blur-overlay" id="blurOverlay">
        <div class="image-content">
            <h1>每一件失物 都在等待回家的路</h1>
            <p class="lead">连接失主与拾主 让遗失不再遗憾</p>
            <a href="${pageContext.request.contextPath}/item/list" class="btn btn-light btn-lg px-4 py-3" style="border-radius: 30px;">
                <i class="fas fa-search me-2"></i> 开始寻找
            </a>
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
        <div class="col-md-4">
            <div class="card text-center p-4">
                <div class="feature-icon">
                    <i class="fas fa-bullhorn"></i>
                </div>
                <h4>快速发布</h4>
                <p class="text-muted">简单几步即可发布失物或招领信息，支持图片上传和详细描述。</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card text-center p-4">
                <div class="feature-icon">
                    <i class="fas fa-search"></i>
                </div>
                <h4>智能搜索</h4>
                <p class="text-muted">按关键词、地点、时间精准搜索，快速找到匹配的物品信息。</p>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card text-center p-4">
                <div class="feature-icon">
                    <i class="fas fa-comments"></i>
                </div>
                <h4>安全沟通</h4>
                <p class="text-muted">通过站内信与对方联系，保护个人隐私，沟通更安全便捷。</p>
            </div>
        </div>
    </div>
</div>

<!-- 快速开始区域 -->
<div class="container mt-5 mb-5">
    <div class="row">
        <div class="col-md-8">
            <div class="card border-0">
                <div class="card-header bg-gradient-primary text-white" style="border-radius: 15px 15px 0 0;">
                    <h5 class="mb-0"><i class="fas fa-rocket me-2"></i> 快速开始</h5>
                </div>
                <div class="card-body p-4">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="p-3 rounded" style="background-color: #f8f9fa;">
                                <h5 class="text-primary"><i class="fas fa-user-plus me-2"></i> 新用户</h5>
                                <ol class="mt-3">
                                    <li class="mb-2">点击右上角"注册"按钮</li>
                                    <li class="mb-2">填写基本信息完成注册</li>
                                    <li class="mb-2">登录后即可发布信息</li>
                                </ol>
                                <a href="${pageContext.request.contextPath}/jsp/user/register.jsp" class="btn btn-primary mt-3">
                                    <i class="fas fa-user-plus me-2"></i> 立即注册
                                </a>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="p-3 rounded" style="background-color: #f8f9fa;">
                                <h5 class="text-warning"><i class="fas fa-key me-2"></i> 已有账号</h5>
                                <ol class="mt-3">
                                    <li class="mb-2">点击右上角"登录"按钮</li>
                                    <li class="mb-2">输入用户名和密码</li>
                                    <li class="mb-2">开始使用所有功能</li>
                                </ol>
                                <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn btn-warning text-white mt-3">
                                    <i class="fas fa-sign-in-alt me-2"></i> 立即登录
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <!-- 使用帮助区域 -->
        <div class="col-md-4">
            <div class="card border-0">
                <div class="card-header bg-gradient-info text-white" style="border-radius: 15px 15px 0 0;">
                    <h5 class="mb-0"><i class="fas fa-question-circle me-2"></i> 使用帮助</h5>
                </div>
                <div class="card-body p-4" style="padding-bottom: 10px;">
                    <h6 class="mb-3" style="color: #2c3e50;">常见问题</h6>
                    <ul class="list-unstyled">
                        <li class="mb-2"><i class="fas fa-check-circle text-primary me-2"></i> 如何发布信息？</li>
                        <li class="mb-2"><i class="fas fa-check-circle text-primary me-2"></i> 如何联系失主/拾主？</li>
                        <li class="mb-2"><i class="fas fa-check-circle text-primary me-2"></i> 信息审核需要多久？</li>
                        <li class="mb-2"><i class="fas fa-check-circle text-primary me-2"></i> 如何修改个人信息？</li>
                        <li class="mb-0"><i class="fas fa-check-circle text-primary me-2"></i> 遇到问题如何反馈？</li>
                    </ul>
                    <div class="mt-2">
                        <a href="${pageContext.request.contextPath}/jsp/service/help.jsp" class="btn btn-outline-info">
                            <i class="fas fa-book me-2"></i> 查看帮助文档
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>