<%-- 文件: common-header.jsp --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  使用方式：
  1. 在页面中引入：<%@ include file="/jsp/common/common-header.jsp" %>
  2. 设置变量：request.setAttribute("navActive", "home"); // 设置当前活跃的导航项
  3. 设置变量：request.setAttribute("showScrollEffect", true); // 是否显示滚动效果（首页用）
--%>

<!-- 导航栏 - 根据是否在首页使用滚动效果设置不同的class -->
<nav class="navbar navbar-expand-lg navbar-dark ${requestScope.showScrollEffect ? 'navbar-transparent' : 'navbar-fixed'} fixed-top">
    <div class="container-fluid px-4">
        <!-- 品牌/网站图标 - 始终跳转到当前用户状态的首页 -->
        <a class="navbar-brand me-auto" href="${pageContext.request.contextPath}/">
            <i class="fas fa-search-location"></i> 校园失物招领平台
        </a>

        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navbarNav">
            <!-- 使用ms-auto让导航菜单靠右 -->
            <ul class="navbar-nav ms-auto">
                <!-- 首页链接 -->
                <li class="nav-item">
                    <a class="nav-link ${requestScope.navActive == 'home' ? 'active' : ''}"
                       href="${pageContext.request.contextPath}/">
                        <i class="fas fa-home"></i> 首页
                    </a>
                </li>

                <!-- 失物浏览链接 -->
                <li class="nav-item">
                    <a class="nav-link ${requestScope.navActive == 'list' ? 'active' : ''}"
                       href="${pageContext.request.contextPath}/item/list">
                        <i class="fas fa-search"></i> 失物浏览
                    </a>
                </li>

                <!-- 根据登录状态显示不同的用户菜单 -->
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <!-- 已登录状态 - 显示个人中心和退出登录 -->
                        <li class="nav-item">
                            <a class="nav-link ${requestScope.navActive == 'profile' ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/user/profile">
                                <i class="fas fa-user-circle"></i> 个人中心
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/logout">
                                <i class="fas fa-sign-out-alt"></i> 退出登录
                            </a>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <!-- 未登录状态 - 显示登录和注册 -->
                        <li class="nav-item">
                            <a class="nav-link ${requestScope.navActive == 'login' ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/login">
                                <i class="fas fa-sign-in-alt"></i> 登录
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${requestScope.navActive == 'register' ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/register">
                                <i class="fas fa-user-plus"></i> 注册
                            </a>
                        </li>
                    </c:otherwise>
                </c:choose>

                <!-- 发布信息按钮 - 始终显示，但根据登录状态调整样式和行为 -->
                <li class="nav-item ms-2">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <!-- 已登录 - 绿色按钮 -->
                            <a class="nav-link btn btn-success btn-sm px-3"
                               href="${pageContext.request.contextPath}/item/publish">
                                <i class="fas fa-plus-circle"></i> 发布信息
                            </a>
                        </c:when>
                        <c:otherwise>
                            <!-- 未登录 - 引导到登录页面 -->
                            <a class="nav-link btn btn-outline-light btn-sm px-3"
                               href="${pageContext.request.contextPath}/login?redirect=/item/publish">
                                <i class="fas fa-plus-circle"></i> 发布信息
                            </a>
                        </c:otherwise>
                    </c:choose>
                </li>
            </ul>
        </div>
    </div>
</nav>

<%-- 滚动效果脚本（仅在首页使用） --%>
<c:if test="${requestScope.showScrollEffect}">
    <script>
        $(document).ready(function() {
            // 监听滚动事件 - 仅用于首页
            $(window).scroll(function() {
                var scrollTop = $(this).scrollTop();
                var windowHeight = $(window).height();

                // 当滚动到第二页时（大约滚动到页面高度时）添加深色背景
                if (scrollTop > windowHeight * 0.7) {
                    $('.navbar').addClass('navbar-scrolled');
                    $('.navbar').removeClass('navbar-transparent');
                    $('.navbar').css({
                        'background': 'linear-gradient(135deg, #2c3e50 0%, #34495e 100%) !important',
                        'backdrop-filter': 'blur(10px)',
                        'box-shadow': '0 5px 20px rgba(0,0,0,0.1)',
                        'padding': '8px 0'
                    });
                } else {
                    $('.navbar').removeClass('navbar-scrolled');
                    $('.navbar').addClass('navbar-transparent');
                    $('.navbar').css({
                        'background': 'transparent !important',
                        'backdrop-filter': 'none',
                        'box-shadow': 'none',
                        'padding': '15px 0'
                    });
                }

                // 计算滚动比例 (0到1之间)
                var scrollRatio = scrollTop / (windowHeight * 0.7);
                scrollRatio = Math.min(1, Math.max(0, scrollRatio));

                // 计算模糊强度 (从0px到20px)
                var blurAmount = scrollRatio * 20;

                // 计算透明度 (从1到0.2)
                var opacity = 1 - (scrollRatio * 0.8);

                // 应用模糊效果
                $('#blurOverlay').css({
                    'backdrop-filter': 'blur(' + blurAmount + 'px)',
                    'background': 'rgba(0, 0, 0, ' + (0.2 + scrollRatio * 0.4) + ')'
                });

                // 控制图片内容的淡出
                $('.image-content').css({
                    'opacity': opacity,
                    'transform': 'translateY(' + (scrollRatio * 80) + 'px) scale(' + (1 - scrollRatio * 0.3) + ')'
                });

                // 控制视差滚动效果 - 更平滑
                var parallaxOffset = scrollTop * 0.4;
                $('#parallaxLayer').css({
                    'transform': 'translateY(' + parallaxOffset + 'px) scale(' + (1 + scrollRatio * 0.1) + ')'
                });

                // 当滚动到一定位置时显示第二段文字
                if (scrollTop > windowHeight * 0.3) {
                    $('#textReveal').addClass('active');
                } else {
                    $('#textReveal').removeClass('active');
                }

                // 控制滚动提示的显示
                if (scrollTop > windowHeight * 0.1) {
                    $('.scroll-hint').fadeOut(300);
                } else {
                    $('.scroll-hint').fadeIn(300);
                }
            });

            // 卡片悬停效果
            $('.card').hover(
                function() {
                    $(this).css({
                        'box-shadow': '0 20px 40px rgba(0,0,0,0.15)',
                        'transform': 'translateY(-12px) scale(1.02)'
                    });
                },
                function() {
                    $(this).css({
                        'box-shadow': '0 8px 25px rgba(0,0,0,0.08)',
                        'transform': 'translateY(0) scale(1)'
                    });
                }
            );

            // 初始化时触发一次滚动事件以设置初始状态
            $(window).trigger('scroll');

            // 平滑滚动到第二段文字
            $('.scroll-hint').click(function() {
                $('html, body').animate({
                    scrollTop: $('#textReveal').offset().top - 80
                }, 1200, 'easeInOutCubic');
            });

            // 导航链接平滑滚动
            $('a[href^="#"]').on('click', function(e) {
                if (this.hash !== "") {
                    e.preventDefault();
                    var hash = this.hash;
                    $('html, body').animate({
                        scrollTop: $(hash).offset().top - 80
                    }, 800, 'swing');
                }
            });
        });
    </script>
</c:if>