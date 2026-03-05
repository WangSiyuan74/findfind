<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<style>
    /* 基础样式 */
    body {
        background-color: #f8f9fa;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    }

    /* 导航栏基础样式 */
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

    /* 管理员导航栏统一样式 */
    .admin-navbar {
        background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%) !important;
        backdrop-filter: blur(10px);
        box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        padding: 8px 0;
    }

    .navbar-transparent {
        background: transparent !important;
        transition: all 0.5s ease;
        padding: 15px 0;
    }

    .navbar-scrolled {
        background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%) !important;
        backdrop-filter: blur(10px);
        box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        padding: 8px 0;
    }

    /* 品牌图标调整 */
    .navbar-brand {
        font-size: 1.5rem;
        font-weight: 600;
        padding: 5px 15px;
        border-radius: 10px;
        background: rgba(255, 255, 255, 0.1);
        transition: all 0.3s;
    }

    .navbar-brand:hover {
        background: rgba(255, 255, 255, 0.2);
        transform: translateY(-2px);
    }

    /* 导航栏容器 */
    .navbar > .container-fluid {
        display: flex;
        justify-content: space-between;
        align-items: center;
        width: 100%;
        padding: 0 15px;
    }

    /* 导航菜单靠右 */
    #navbarNav {
        flex: 1;
        display: flex;
        justify-content: flex-end;
    }

    /* 导航项间距 */
    .navbar-nav .nav-item {
        margin-left: 20px;
    }

    .navbar-nav .nav-link {
        padding: 8px 16px !important;
        white-space: nowrap;
    }

    /* 发布信息按钮 */
    .navbar-nav .nav-item:last-child .nav-link {
        margin-left: 15px;
        padding: 6px 12px !important;
        border-radius: 25px !important;
    }

    /* 页脚样式 */
    .footer {
        background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
        color: white;
        padding: 40px 0 20px;
        margin-top: 60px;
    }

    .footer h5 {
        color: #fff;
        margin-bottom: 15px;
        font-weight: 600;
    }

    .footer ul li {
        margin-bottom: 10px;
    }

    .footer a {
        color: #ddd;
        text-decoration: none;
        transition: color 0.3s;
    }

    .footer a:hover {
        color: #fff;
        text-decoration: underline;
    }

    /* 版权信息 */
    .copyright {
        text-align: center;
        padding-top: 10px;
        border-top: 1px solid rgba(255, 255, 255, 0.1);
        margin-top: 10px;
        color: #aaa;
        font-size: 0.9rem;
    }

    /* 响应式设计 */
    @media (max-width: 768px) {
        .navbar-nav .nav-item {
            margin-left: 10px !important;
        }
    }

    /* 卡片通用样式 */
    .card {
        border-radius: 18px;
        box-shadow: 0 8px 25px rgba(0,0,0,0.08);
        transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        margin-bottom: 30px;
        border: none;
        overflow: hidden;
    }

    .card:hover {
        transform: translateY(-12px) scale(1.02);
        box-shadow: 0 20px 40px rgba(0,0,0,0.15);
    }

    .card-body {
        padding: 30px;
    }

    /* 表单控件样式 */
    .form-label {
        font-weight: 500;
        color: #495057;
        margin-bottom: 8px;
    }

    .form-control {
        padding: 12px 16px;
        border: 2px solid #e9ecef;
        border-radius: 8px;
        font-size: 15px;
        transition: all 0.3s;
    }

    .form-control:focus {
        border-color: #007bff;
        box-shadow: 0 0 0 3px rgba(0, 123, 255, 0.15);
    }

    /* 错误信息样式 */
    .error-message {
        background-color: #f8d7da;
        color: #721c24;
        padding: 12px 15px;
        border-radius: 6px;
        margin-bottom: 20px;
        border: 1px solid #f5c6cb;
        display: flex;
        align-items: center;
    }

    .error-message i {
        margin-right: 10px;
    }

    /* 内容容器样式 */
    .content-container {
        max-width: 1200px;
        margin: 40px auto;
        padding: 40px;
        background: white;
        border-radius: 12px;
        box-shadow: 0 8px 30px rgba(0, 0, 0, 0.08);
    }

    .card-header-custom {
        background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
        color: white;
        border-radius: 8px 8px 0 0 !important;
        padding: 20px;
    }

    /* 登录/注册容器 */
    .auth-container {
        max-width: 500px;
        margin: 40px auto;
        padding: 40px;
        background: white;
        border-radius: 12px;
        box-shadow: 0 8px 30px rgba(0, 0, 0, 0.08);
    }

    .auth-header {
        text-align: center;
        margin-bottom: 30px;
    }

    .auth-icon {
        font-size: 48px;
        color: #007bff;
        margin-bottom: 15px;
    }

    .auth-title {
        font-size: 24px;
        font-weight: 600;
        color: #2c3e50;
        margin-bottom: 8px;
    }

    .auth-subtitle {
        color: #7f8c8d;
        font-size: 14px;
        line-height: 1.5;
    }

    .btn-auth {
        width: 100%;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        border: none;
        padding: 14px;
        border-radius: 8px;
        font-size: 16px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.3s;
        margin-top: 10px;
    }

    .btn-auth:hover {
        transform: translateY(-2px);
        box-shadow: 0 6px 20px rgba(102, 126, 234, 0.3);
    }

    .auth-links {
        text-align: center;
        margin-top: 20px;
        padding-top: 20px;
        border-top: 1px solid #e9ecef;
    }

    .auth-links a {
        color: #007bff;
        text-decoration: none;
        transition: color 0.3s;
    }

    .auth-links a:hover {
        text-decoration: underline;
    }
</style>