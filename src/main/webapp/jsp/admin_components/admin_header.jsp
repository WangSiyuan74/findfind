<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 检查是否是管理员
    com.example.findfind.model.User user = (com.example.findfind.model.User) session.getAttribute("user");
    if (user == null || !"admin".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<nav class="navbar navbar-expand-lg navbar-dark navbar-fixed fixed-top">
    <div class="container-fluid px-4">
        <!-- 左侧：品牌Logo - 与前台样式一致 -->
        <a class="navbar-brand me-auto" href="${pageContext.request.contextPath}/admin/dashboard">
            <i class="fas fa-search-location"></i> 校园失物招领管理平台
        </a>

        <!-- 移动端切换按钮 -->
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#adminNavbar">
            <span class="navbar-toggler-icon"></span>
        </button>

        <!-- 右侧：用户信息和功能 -->
        <div class="collapse navbar-collapse" id="adminNavbar">
            <ul class="navbar-nav ms-auto">
                <!-- 用户信息 -->
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="userDropdown" role="button"
                       data-bs-toggle="dropdown">
                        <i class="fas fa-user-shield"></i> ${user.username}
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/profile">
                                <i class="fas fa-user"></i> 个人中心
                            </a>
                        </li>
                        <li>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/admin/dashboard">
                                <i class="fas fa-tachometer-alt"></i> 控制台首页
                            </a>
                        </li>
                        <li><hr class="dropdown-divider"></li>
                        <li>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/logout">
                                <i class="fas fa-sign-out-alt"></i> 退出登录
                            </a>
                        </li>
                    </ul>
                </li>
            </ul>
        </div>
    </div>
</nav>

<style>
    /* 管理员导航栏样式 - 与前台一致 */
    .navbar-fixed {
        background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%) !important;
        backdrop-filter: blur(10px);
        box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        padding: 8px 0;
        position: fixed;
        top: 0;
        width: 100%;
        z-index: 1000;
    }

    /* 品牌图标调整 - 与前台一致 */
    .navbar-brand {
        font-size: 1.5rem;
        font-weight: 600;
        padding: 5px 15px;
        border-radius: 10px;
        background: rgba(255, 255, 255, 0.1);
        transition: all 0.3s;
        margin-left: 10px;
    }

    .navbar-brand:hover {
        background: rgba(255, 255, 255, 0.2);
        transform: translateY(-2px);
    }

    .navbar-brand i {
        margin-right: 8px;
        color: #4fc3f7;
    }

    /* 导航链接样式 */
    .nav-link {
        color: rgba(255, 255, 255, 0.85) !important;
        padding: 8px 16px !important;
        transition: all 0.3s;
        border-radius: 5px;
        margin: 0 5px;
    }

    .nav-link:hover {
        color: white !important;
        background-color: rgba(255, 255, 255, 0.1);
    }

    /* 下拉菜单样式 */
    .dropdown-menu {
        background-color: white;
        border: none;
        box-shadow: 0 10px 30px rgba(0,0,0,0.15);
        border-radius: 10px;
        margin-top: 10px;
    }

    .dropdown-item {
        padding: 10px 20px;
        transition: all 0.3s;
        border-radius: 5px;
        margin: 2px 5px;
    }

    .dropdown-item:hover {
        background-color: #f8f9fa;
        transform: translateX(5px);
    }

    .dropdown-item i {
        width: 20px;
        margin-right: 10px;
        color: #6c757d;
    }

    .dropdown-divider {
        margin: 8px 15px;
    }

    /* 响应式调整 */
    @media (max-width: 768px) {
        .navbar-brand {
            font-size: 1.3rem;
            margin-left: 0;
        }

        .nav-link {
            margin: 5px 0;
        }
    }
</style>