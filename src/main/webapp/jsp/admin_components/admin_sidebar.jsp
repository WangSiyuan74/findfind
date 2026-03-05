<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- 管理员侧边栏 -->
<div class="sidebar">
  <div class="sidebar-header p-3">
    <div class="sidebar-header-content">
      <h5 class="sidebar-title">管理员菜单</h5>
    </div>
  </div>
  <ul class="nav flex-column sidebar-menu">
    <!-- 仪表盘 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'dashboard' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/dashboard">
        <div class="menu-icon">
          <i class="fas fa-tachometer-alt"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">仪表盘</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 用户管理 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'users' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/users">
        <div class="menu-icon">
          <i class="fas fa-users"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">用户管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 物品管理 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'items' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/items">
        <div class="menu-icon">
          <i class="fas fa-box"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">物品管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 评论管理 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'comments' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/comments">
        <div class="menu-icon">
          <i class="fas fa-comments"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">评论管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 消息管理 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'messages' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/messages">
        <div class="menu-icon">
          <i class="fas fa-envelope"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">消息管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 举报管理 -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'report-manage' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/report-manage">
        <div class="menu-icon">
          <i class="fas fa-flag"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">举报管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

    <!-- 系统管理（改为直接跳转到系统日志） -->
    <li class="nav-item">
      <a class="nav-link ${param.active == 'system' ? 'active' : ''}"
         href="${pageContext.request.contextPath}/admin/logs">
        <div class="menu-icon">
          <i class="fas fa-cog"></i>
        </div>
        <div class="menu-text">
          <span class="menu-title">日志管理</span>
        </div>
        <i class="menu-arrow fas fa-chevron-right"></i>
      </a>
    </li>

  </ul>

  <!-- 快速操作 -->
  <div class="sidebar-footer p-3">
    <h6 class="quick-title">
      <i class="fas fa-bolt"></i> 快速操作
    </h6>
    <div class="quick-operations">
      <a href="${pageContext.request.contextPath}/admin/reports?type=daily"
         class="btn btn-sm btn-outline-info quick-btn">
        <i class="fas fa-chart-line me-1"></i> 今日报表
      </a>
    </div>
  </div>
</div>

<style>
  .sidebar {
    width: 250px;
    background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
    color: white;
    height: 100vh;
    position: fixed;
    left: 0;
    top: 0;
    padding-top: 70px; /* 增加顶部内边距，避免被页头遮挡 */
    overflow-y: auto;
    z-index: 999; /* 确保在页头之下 */
  }

  /* 标题区域样式 - 居中和增大字体 */
  .sidebar-header {
    margin-bottom: 25px;
    padding: 20px 15px !important;
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  }

  .sidebar-header-content {
    text-align: center;
  }

  .sidebar-title {
    color: rgba(255, 255, 255, 0.95);
    font-weight: 600;
    font-size: 1.4rem; /* 增大字体 */
    margin: 0;
    letter-spacing: 0.5px;
  }

  /* 菜单列表样式 */
  .sidebar-menu {
    padding: 0 15px;
  }

  /* 菜单项样式 */
  .sidebar-menu .nav-item {
    margin-bottom: 10px; /* 增加菜单项之间的间距 */
  }

  .sidebar-menu .nav-link {
    color: rgba(255, 255, 255, 0.9);
    padding: 16px 15px; /* 增加内边距 */
    border-radius: 8px; /* 增加圆角 */
    border-left: 4px solid transparent;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    text-decoration: none;
    background: rgba(255, 255, 255, 0.07);
    margin: 3px 0; /* 增加垂直间距 */
  }

  .sidebar-menu .nav-link:hover {
    color: white;
    background-color: rgba(255, 255, 255, 0.15);
    border-left-color: #0d6efd;
    transform: translateX(5px);
  }

  .sidebar-menu .nav-link.active {
    color: white;
    background-color: rgba(255, 255, 255, 0.2);
    border-left-color: #0d6efd;
    font-weight: 600;
    box-shadow: 0 4px 12px rgba(0, 110, 253, 0.25);
  }

  /* 菜单图标 */
  .menu-icon {
    width: 35px;
    text-align: center;
    margin-right: 15px;
    font-size: 1.2rem;
  }

  /* 菜单文本 */
  .menu-text {
    flex: 1;
  }

  .menu-title {
    display: block;
    font-weight: 500;
    font-size: 1rem;
  }

  /* 菜单箭头 */
  .menu-arrow {
    font-size: 0.8rem;
    color: rgba(255, 255, 255, 0.5);
    transition: transform 0.3s;
  }

  /* 快速操作区域 */
  .sidebar-footer {
    border-top: 1px solid rgba(255, 255, 255, 0.15);
    background: rgba(0, 0, 0, 0.25);
    position: absolute;
    bottom: 0;
    width: 100%;
    padding: 20px 15px !important;
  }

  .quick-title {
    color: white;
    font-weight: 600;
    margin-bottom: 15px;
    font-size: 1rem;
    text-align: center;
  }

  .quick-title i {
    color: #ffd54f;
    margin-right: 8px;
  }

  .quick-btn {
    color: rgba(255, 255, 255, 0.9);
    border-color: rgba(255, 255, 255, 0.3);
    background: rgba(255, 255, 255, 0.08);
    width: 100%;
    padding: 10px;
    border-radius: 6px;
    font-weight: 500;
  }

  .quick-btn:hover {
    color: white;
    border-color: #0dcaf0;
    background: rgba(13, 202, 240, 0.25);
    transform: translateY(-2px);
  }

  /* 响应式调整 */
  @media (max-width: 768px) {
    .sidebar {
      width: 100%;
      height: auto;
      position: relative;
      padding-top: 70px;
      border-radius: 0 0 10px 10px;
      margin-top: 0;
    }

    .sidebar-header {
      padding: 15px !important;
    }

    .sidebar-title {
      font-size: 1.3rem;
    }

    .sidebar-menu {
      padding: 10px;
    }

    .sidebar-menu .nav-link {
      padding: 14px 12px;
    }

    .sidebar-footer {
      position: relative;
      margin-top: 20px;
    }
  }

  /* 滚动条样式 */
  .sidebar::-webkit-scrollbar {
    width: 6px;
  }

  .sidebar::-webkit-scrollbar-track {
    background: rgba(0, 0, 0, 0.1);
  }

  .sidebar::-webkit-scrollbar-thumb {
    background: rgba(255, 255, 255, 0.2);
    border-radius: 3px;
  }

  .sidebar::-webkit-scrollbar-thumb:hover {
    background: rgba(255, 255, 255, 0.3);
  }
</style>