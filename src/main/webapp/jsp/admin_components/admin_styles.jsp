<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- 管理员界面统一样式 -->
<style>
    /* ============================
       管理员界面统一样式表
       解决字体大小和位置不一致问题
    ============================ */

    :root {
        /* 统一尺寸变量 */
        --sidebar-width: 250px;
        --header-height: 70px;
        --header-height-mobile: 56px;
        --content-padding: 20px;
        --card-border-radius: 0.5rem;

        /* 统一颜色变量 */
        --primary: #4e73df;
        --secondary: #6e707e;
        --success: #1cc88a;
        --info: #36b9cc;
        --warning: #f6c23e;
        --danger: #e74a3b;
        --light: #f8f9fc;
        --dark: #5a5c69;
        --border: #e3e6f0;
    }

    /* =====================
       1. 基础布局修复
    ===================== */

    /* 所有管理员页面统一基础样式 */
    body.admin-page {
        background-color: #f8f9fa !important;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
        margin: 0 !important;
        padding: 0 !important;
        color: #333333;
        line-height: 1.6;
    }

    /* 主容器统一 */
    .admin-main-wrapper,
    .main-container,
    .admin-wrapper {
        margin-left: var(--sidebar-width) !important;
        padding-top: var(--header-height) !important;
        min-height: 100vh !important;
        background-color: #f8f9fa !important;
        transition: margin-left 0.3s ease !important;
    }

    /* 内容区域统一 */
    .admin-main-content,
    .content,
    .container {
        padding: var(--content-padding) !important;
    }

    /* =====================
       2. 页面标题统一
    ===================== */

    /* 统一页面标题区域 */
    .admin-page-title {
        margin-bottom: 30px !important;
        padding-bottom: 15px !important;
        border-bottom: 1px solid var(--border) !important;
        background: white !important;
        padding: 20px !important;
        border-radius: var(--card-border-radius) !important;
        box-shadow: 0 0.15rem 1.75rem 0 rgba(58, 59, 69, 0.1) !important;
    }

    /* 统一标题样式 */
    .admin-page-title h1 {
        font-size: 1.8rem !important;
        font-weight: 600 !important;
        color: var(--dark) !important;
        margin: 0 !important;
        display: flex !important;
        align-items: center !important;
        gap: 10px !important;
    }

    .admin-page-title h1 i {
        color: var(--primary) !important;
        font-size: 1.6rem !important;
        width: 32px !important;
        text-align: center !important;
    }

    /* 统一副标题 */
    .admin-page-title .page-subtitle {
        color: #6c757d !important;
        font-size: 0.95rem !important;
        margin-top: 8px !important;
        margin-bottom: 0 !important;
    }

    /* 统一标题栏操作按钮 */
    .admin-page-title .title-actions {
        margin-top: 15px !important;
        padding-top: 15px !important;
        border-top: 1px solid #e9ecef !important;
    }

    /* 统一统计徽章样式 */
    .admin-page-title .stat-badge {
        font-size: 0.85rem !important;
        padding: 0.5em 1em !important;
        border-radius: 20px !important;
        font-weight: 500 !important;
    }

    /* =====================
       3. 卡片样式统一
    ===================== */

    /* 统一卡片容器 */
    .admin-card,
    .card {
        border: none !important;
        border-radius: var(--card-border-radius) !important;
        box-shadow: 0 0.15rem 1.75rem 0 rgba(58, 59, 69, 0.15) !important;
        margin-bottom: 1.5rem !important;
        background: white !important;
        overflow: hidden !important;
    }

    /* 统一卡片头部 */
    .admin-card-header,
    .card-header {
        background-color: white !important;
        border-bottom: 1px solid var(--border) !important;
        padding: 1rem 1.25rem !important;
        border-radius: var(--card-border-radius) var(--card-border-radius) 0 0 !important;
    }

    .admin-card-header h5,
    .card-header h5,
    .admin-card-header h4,
    .card-header h4 {
        margin: 0 !important;
        color: var(--dark) !important;
        font-weight: 600 !important;
        font-size: 1.1rem !important;
        display: flex !important;
        align-items: center !important;
        gap: 8px !important;
    }

    .admin-card-header i,
    .card-header i {
        color: var(--primary) !important;
        font-size: 1rem !important;
    }

    /* 统一卡片主体 */
    .admin-card-body,
    .card-body {
        padding: 1.25rem !important;
    }

    /* =====================
       4. 表格样式统一
    ===================== */

    /* 统一表格容器 */
    .table-responsive {
        border-radius: var(--card-border-radius) !important;
        overflow: hidden !important;
    }

    /* 统一表格样式 */
    .admin-table,
    .table {
        width: 100% !important;
        margin-bottom: 0 !important;
        border-collapse: separate !important;
        border-spacing: 0 !important;
    }

    .admin-table thead th,
    .table thead th {
        background-color: #f8f9fa !important;
        color: var(--dark) !important;
        font-weight: 600 !important;
        padding: 12px 15px !important;
        border-bottom: 2px solid var(--border) !important;
        vertical-align: middle !important;
        font-size: 0.9rem !important;
        text-transform: uppercase !important;
        letter-spacing: 0.5px !important;
    }

    .admin-table tbody td,
    .table tbody td {
        padding: 12px 15px !important;
        vertical-align: middle !important;
        border-bottom: 1px solid #f0f0f0 !important;
        font-size: 0.95rem !important;
    }

    .admin-table tbody tr:hover,
    .table tbody tr:hover {
        background-color: #f8f9fa !important;
    }

    /* =====================
       5. 按钮样式统一
    ===================== */

    /* 统一按钮组样式 */
    .btn-group-sm > .btn,
    .btn-group-xs > .btn {
        padding: 0.25rem 0.5rem !important;
        font-size: 0.75rem !important;
        border-radius: 4px !important;
    }

    /* 统一操作按钮 */
    .action-buttons .btn {
        margin-right: 5px !important;
        margin-bottom: 5px !important;
    }

    /* =====================
       6. 徽章样式统一
    ===================== */

    /* 统一状态徽章 */
    .badge {
        padding: 0.5em 0.8em !important;
        font-size: 0.75rem !important;
        font-weight: 600 !important;
        border-radius: 20px !important;
        text-transform: uppercase !important;
        letter-spacing: 0.5px !important;
    }

    /* =====================
       7. 表单样式统一
    ===================== */

    /* 统一表单标签 */
    .form-label {
        font-weight: 600 !important;
        color: var(--dark) !important;
        margin-bottom: 0.5rem !important;
        font-size: 0.9rem !important;
    }

    /* 统一表单控件 */
    .form-control,
    .form-select {
        border: 1px solid #d1d3e2 !important;
        border-radius: 0.35rem !important;
        padding: 0.5rem 0.75rem !important;
        font-size: 0.9rem !important;
        transition: all 0.15s ease !important;
    }

    .form-control:focus,
    .form-select:focus {
        border-color: var(--primary) !important;
        box-shadow: 0 0 0 0.2rem rgba(78, 115, 223, 0.25) !important;
    }

    /* =====================
       8. 模态框样式统一
    ===================== */

    /* 统一模态框标题 */
    .modal-header h5 {
        font-size: 1.25rem !important;
        font-weight: 600 !important;
        color: var(--dark) !important;
    }

    .modal-header i {
        color: var(--primary) !important;
        margin-right: 8px !important;
    }

    /* =====================
       9. 响应式修复
    ===================== */

    @media (max-width: 768px) {
        /* 移动端布局调整 */
        .admin-main-wrapper,
        .main-container,
        .admin-wrapper {
            margin-left: 0 !important;
            padding-top: var(--header-height-mobile) !important;
        }

        /* 移动端标题调整 */
        .admin-page-title {
            padding: 15px !important;
            margin-bottom: 20px !important;
        }

        .admin-page-title h1 {
            font-size: 1.5rem !important;
        }

        /* 移动端内容调整 */
        .admin-main-content,
        .content,
        .container {
            padding: 15px !important;
        }

        /* 移动端表格调整 */
        .table-responsive {
            font-size: 0.85rem !important;
        }

        .admin-table thead th,
        .table thead th {
            padding: 8px 10px !important;
            font-size: 0.8rem !important;
        }

        .admin-table tbody td,
        .table tbody td {
            padding: 8px 10px !important;
            font-size: 0.85rem !important;
        }

        /* 移动端按钮调整 */
        .btn-group-sm > .btn,
        .btn-group-xs > .btn {
            padding: 0.2rem 0.4rem !important;
            font-size: 0.7rem !important;
        }
    }

    @media (max-width: 576px) {
        /* 超小屏幕进一步调整 */
        .admin-page-title h1 {
            font-size: 1.3rem !important;
        }

        .admin-card-header h5,
        .card-header h5 {
            font-size: 1rem !important;
        }
    }

    /* =====================
       10. 兼容性修复
       （确保现有页面不受影响）
    ===================== */

    /* 修复仪表盘页面 */
    .admin-dashboard .stat-card {
        margin-bottom: 20px !important;
    }

    /* 修复个人中心页面 */
    .admin-profile-tab .admin-form-section {
        margin-bottom: 20px !important;
    }

    /* 修复日志页面 */
    .admin-logs .form-row {
        margin-bottom: 15px !important;
    }

    /* 修复报表页面 */
    .report-header {
        margin-bottom: 20px !important;
    }

    /* 确保所有页面都有统一的字体 */
    body,
    h1, h2, h3, h4, h5, h6,
    p, span, div,
    table, th, td,
    input, select, textarea,
    button, a {
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif !important;
    }
</style>