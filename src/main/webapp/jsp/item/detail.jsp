<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page isELIgnored="false" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>物品详情 - 校园失物招领平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 图标 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        body {
            padding-top: 70px; /* 为固定导航栏留出空间 */
        }

        .detail-container {
            max-width: 1200px;
            margin: 30px auto;
            padding: 0 15px;
        }

        .item-image {
            max-width: 100%;
            max-height: 500px;
            object-fit: contain;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.1);
            transition: transform 0.3s;
            cursor: pointer;
        }

        .item-image:hover {
            transform: scale(1.02);
        }

        .badge-lost {
            background-color: #dc3545;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .badge-found {
            background-color: #28a745;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .badge-pending {
            background-color: #ffc107;
            color: #000;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .badge-claimed {
            background-color: #17a2b8;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .badge-completed {
            background-color: #6c757d;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .badge-searching {
            background-color: #fd7e14;
            color: #fff;
            font-size: 1rem;
            padding: 8px 15px;
            border-radius: 20px;
        }

        .info-card {
            border-left: 4px solid #2575fc;
            padding-left: 15px;
            margin-bottom: 20px;
            background: linear-gradient(135deg, rgba(37, 117, 252, 0.05) 0%, rgba(106, 17, 203, 0.05) 100%);
            padding: 15px;
            border-radius: 8px;
        }

        .contact-btn {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            border-radius: 8px;
            padding: 10px 20px;
            font-weight: 500;
            white-space: nowrap;
        }

        .contact-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        /* 返回按钮区域 */
        .back-button-container {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            padding: 15px 0;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        /* 评论区域 */
        .comment-item {
            transition: all 0.3s ease;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 15px;
            background: white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .comment-item:hover {
            background-color: #f8f9fa;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        }

        .comment-form {
            background-color: #f8f9fa;
            padding: 20px;
            border-radius: 12px;
            border: 1px solid #dee2e6;
            margin-top: 10px; /* 减少间距 */
        }

        .reply-item {
            margin-left: 60px;
            border-left: 3px solid #dee2e6;
            padding-left: 15px;
            margin-top: 15px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        .btn-warning {
            background: linear-gradient(135deg, #ffc107 0%, #ff9800 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-info {
            background: linear-gradient(135deg, #17a2b8 0%, #138496 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        /* 操作按钮样式 */
        .btn {
            white-space: nowrap;
            transition: all 0.2s ease;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        /* 按钮图标和文字间距 */
        .gap-1 {
            gap: 0.5rem;
        }

        .gap-2 {
            gap: 1rem;
        }

        .gap-3 {
            gap: 1.5rem;
        }

        /* 按钮组样式 */
        .btn-group .btn-primary {
            background: linear-gradient(135deg, #6f42c1 0%, #6610f2 100%);
            border: none;
            color: white;
            padding: 10px 20px;
        }

        .btn-group .btn-primary:hover {
            background: linear-gradient(135deg, #5e35b1 0%, #5500e0 100%);
        }

        /* 按钮统一样式 */
        .btn-warning {
            background: linear-gradient(135deg, #ffc107 0%, #ff9800 100%);
            border: none;
            color: white;
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            border: none;
            color: white;
        }

        .btn-info {
            background: linear-gradient(135deg, #17a2b8 0%, #138496 100%);
            border: none;
            color: white;
        }

        .btn-outline-danger {
            border-color: #dc3545;
            color: #dc3545;
        }

        .btn-outline-danger:hover {
            background-color: #dc3545;
            color: white;
        }

        /* 确保按钮在同一行显示 */
        .d-flex.flex-wrap {
            flex-wrap: wrap;
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .card-body.p-4 {
                padding: 1.5rem !important;
            }

            .d-flex.justify-content-between {
                flex-direction: column;
                align-items: stretch;
                gap: 1rem;
            }

            .d-flex.flex-wrap > div {
                width: 100%;
                justify-content: center;
            }

            .btn {
                width: 100%;
                margin-bottom: 0.5rem;
            }

            .btn-group {
                width: 100%;
            }

            .btn-group .dropdown-toggle {
                width: 100%;
                justify-content: center;
            }

            /* 详情页调整 */
            .detail-container {
                padding: 0 10px;
            }

            .row {
                margin-left: -5px;
                margin-right: -5px;
            }

            .col-md-5, .col-md-7 {
                padding-left: 5px;
                padding-right: 5px;
            }
        }

        /* 在现有的CSS中添加以下样式 */

        /* 操作按钮容器调整 */
        .detail-container .card-body.p-4 {
            padding: 1.5rem !important;
        }

        /* 左侧按钮组间距调整 */
        .detail-container .d-flex.flex-wrap.justify-content-between > div:first-child {
            margin-right: 0.5rem; /* 减少右侧间距 */
        }

        /* 按钮间距调整 */
        .detail-container .gap-1 {
            gap: 0.25rem !important; /* 从0.5rem减少到0.25rem */
        }

        .detail-container .gap-2 {
            gap: 0.5rem !important; /* 从1rem减少到0.5rem */
        }

        .detail-container .gap-3 {
            gap: 0.75rem !important; /* 从1.5rem减少到0.75rem */
        }

        /* 按钮内边距调整 */
        .detail-container .btn-warning,
        .detail-container .btn-danger,
        .detail-container .btn-info {
            padding: 10px 15px !important; /* 从12px 30px减少 */
        }

        /* 下拉按钮调整 */
        .detail-container .btn-group .btn-primary {
            padding: 10px 15px !important;
        }

        /* 联系按钮调整 */
        .detail-container .btn-primary.px-3 {
            padding-left: 15px !important;
            padding-right: 15px !important;
        }

        /* 举报按钮调整 */
        .detail-container .btn-outline-danger {
            padding: 9px 15px !important; /* 稍微调整以匹配其他按钮 */
        }

        /* 确保按钮图标和文字紧凑 */
        .detail-container .btn i {
            margin-right: 4px !important; /* 减少图标和文字的间距 */
        }

        /* 小屏幕下的特殊调整 */
        @media (max-width: 992px) {
            .detail-container .d-flex.flex-wrap.justify-content-between {
                flex-direction: row !important; /* 保持水平排列 */
                flex-wrap: wrap !important;
            }

            .detail-container .d-flex.flex-wrap.justify-content-between > div {
                width: 100%;
                margin-bottom: 10px;
                justify-content: center;
            }

            .detail-container .d-flex.flex-wrap.justify-content-between > div:last-child {
                margin-bottom: 0;
            }
        }

        @media (max-width: 768px) {
            /* 小屏幕下按钮垂直排列 */
            .detail-container .d-flex.flex-wrap.align-items-center {
                flex-direction: column !important;
                align-items: stretch !important;
            }

            .detail-container .d-flex.flex-wrap.align-items-center .btn {
                width: 100%;
                margin-bottom: 5px;
                justify-content: center;
            }

            /* 按钮组在小屏幕下全宽 */
            .detail-container .btn-group {
                width: 100%;
            }

            .detail-container .btn-group .dropdown-toggle {
                width: 100%;
                justify-content: center;
            }
        }

        /* 确保下拉菜单能正常显示 */
        .detail-container .btn-group .dropdown-menu {
            position: absolute !important;
            z-index: 1000 !important;
            transform: translate3d(0px, 38px, 0px) !important;
            top: 100% !important;
            left: 0 !important;
            will-change: transform !important;
        }

        /* 防止下拉菜单被父容器裁剪 */
        .detail-container .btn-group {
            position: relative;
            overflow: visible !important;
        }

        .detail-container .card {
            overflow: visible !important;
        }

        .detail-container .card-body {
            overflow: visible !important;
        }

        /* 确保按钮组容器不会裁剪内容 */
        .detail-container .d-flex.flex-wrap {
            overflow: visible !important;
        }

        /* 特别确保下拉菜单在移动设备上也能正常显示 */
        @media (max-width: 768px) {
            .detail-container .btn-group .dropdown-menu {
                position: static !important;
                transform: none !important;
                width: 100%;
                margin-top: 0.5rem;
            }

            .detail-container .btn-group {
                width: 100%;
                margin-bottom: 0.5rem;
            }

            .detail-container .btn-group .dropdown-toggle {
                width: 100%;
                text-align: left;
            }

            .detail-container .btn-group .dropdown-toggle::after {
                position: absolute;
                right: 15px;
                top: 50%;
                transform: translateY(-50%);
            }
        }

        /* 举报按钮样式 */
        #reportBtn {
            cursor: pointer;
        }

        #reportBtn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }

    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "list");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 返回按钮区域 -->
<div class="container-fluid py-3">
    <div class="container">
        <div class="back-button-container">
            <a href="javascript:history.back()" class="btn btn-outline-secondary">
                <i class="fas fa-arrow-left me-2"></i> 返回上一页
            </a>
            <a href="${pageContext.request.contextPath}/item/list" class="btn btn-outline-primary ms-2">
                <i class="fas fa-list me-2"></i> 物品列表
            </a>
        </div>
    </div>
</div>

<div class="detail-container">
    <!-- 错误消息显示 -->
    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-triangle"></i> ${error}
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- 物品详情 -->
    <c:if test="${not empty item}">
        <div class="row">
            <!-- 左侧：图片区域 -->
            <div class="col-md-5">
                <div class="card mb-4">
                    <div class="card-body text-center">
                        <c:choose>
                            <c:when test="${not empty item.imageUrl}">
                                <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                     class="item-image" alt="${item.title}">
                            </c:when>
                            <c:otherwise>
                                <div class="d-flex align-items-center justify-content-center"
                                     style="height: 300px; background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%); border-radius: 12px;">
                                    <div class="text-center">
                                        <i class="fas fa-image fa-5x text-muted mb-3"></i>
                                        <p class="text-muted">暂无图片</p>
                                    </div>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <!-- 状态和统计 -->
                <div class="card mb-4">
                    <div class="card-body">
                        <div class="row text-center">
                            <div class="col-6">
                                <h5><i class="far fa-eye"></i> 浏览</h5>
                                <h4 class="text-primary">${item.viewCount}</h4>
                            </div>
                            <div class="col-6">
                                <h5><i class="far fa-calendar-alt"></i> 发布时间</h5>
                                <p class="mb-0 text-muted">${item.createTime}</p>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 评论区域 -->
                <div class="card mt-4">
                    <div class="card-header bg-light">
                        <h5 class="mb-0">
                            <i class="fas fa-comments me-2"></i>
                            评论（<span id="commentCount">${not empty comments ? comments.size() : 0}</span>条）
                        </h5>
                    </div>
                    <div class="card-body">
                        <!-- 评论列表 -->
                        <div id="commentsList" class="mb-4">
                            <c:choose>
                                <c:when test="${not empty comments}">
                                    <c:forEach var="comment" items="${comments}">
                                        <div class="comment-item mb-3" id="comment-${comment.commentId}">
                                            <div class="d-flex">
                                                <!-- 用户头像 -->
                                                <div class="flex-shrink-0 me-3">
                                                    <img src="${pageContext.request.contextPath}/uploads/avatars/${not empty comment.userAvatar ? comment.userAvatar : '1.png'}"
                                                         class="rounded-circle"
                                                         width="50" height="50"
                                                         alt="${comment.username}"
                                                         onerror="this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                                                </div>
                                                <!-- 评论内容 -->
                                                <div class="flex-grow-1">
                                                    <div class="d-flex justify-content-between align-items-start">
                                                        <div>
                                                            <strong>${comment.username}</strong>
                                                            <span class="text-muted ms-2" style="font-size: 0.9rem;">
                                                <i class="far fa-clock"></i> ${comment.createTime}
                                            </span>
                                                        </div>
                                                        <!-- 操作按钮（只有评论作者或管理员可以删除） -->
                                                        <c:if test="${not empty sessionScope.user &&
                                             (sessionScope.user.userId == comment.userId ||
                                              sessionScope.user.role == 'admin')}">
                                                            <button type="button" class="btn btn-sm btn-outline-danger"
                                                                    onclick="deleteComment(${comment.commentId})"
                                                                    title="删除评论">
                                                                <i class="fas fa-trash-alt"></i>
                                                            </button>
                                                        </c:if>
                                                    </div>
                                                    <p class="mt-2 mb-1">${comment.content}</p>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <div class="text-center py-4">
                                        <i class="far fa-comments fa-3x text-muted mb-3"></i>
                                        <p class="text-muted">暂无评论，快来第一个评论吧！</p>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <!-- 发表评论表单 -->
                        <div class="comment-form">
                            <c:choose>
                                <c:when test="${not empty sessionScope.user}">
                                    <!-- 登录用户可见 -->
                                    <form id="commentForm" method="post" action="${pageContext.request.contextPath}/comment/add">
                                        <input type="hidden" name="itemId" value="${item.itemId}">
                                        <input type="hidden" name="parentId" value="0"> <!-- 0表示主评论 -->

                                        <div class="mb-3">
                                            <label for="commentContent" class="form-label">
                                                <strong>发表评论</strong>
                                            </label>
                                            <textarea class="form-control" id="commentContent" name="content"
                                                      rows="3" placeholder="请输入您的评论内容..."
                                                      maxlength="500" required></textarea>
                                            <div class="form-text text-end">
                                                <span id="charCount">0</span>/500
                                            </div>
                                        </div>

                                        <div class="d-flex justify-content-between align-items-center">
                                            <button type="submit" class="btn btn-primary">
                                                <i class="fas fa-paper-plane me-1"></i> 发表评论
                                            </button>
                                        </div>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <!-- 未登录用户提示 -->
                                    <div class="alert alert-info">
                                        <div class="d-flex align-items-center">
                                            <i class="fas fa-info-circle fa-lg me-3"></i>
                                            <div>
                                                <strong>登录后即可发表评论</strong>
                                                <p class="mb-0 mt-1">请先<a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="alert-link">登录</a>或<a href="${pageContext.request.contextPath}/jsp/user/register.jsp" class="alert-link">注册</a></p>
                                            </div>
                                        </div>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

            </div>

            <!-- 右侧：详细信息 -->
            <div class="col-md-7">
                <div class="card mb-4">
                    <div class="card-body">
                        <!-- 标题和状态 -->
                        <div class="d-flex justify-content-between align-items-start mb-4">
                            <h2 class="card-title">${item.title}</h2>
                            <div>
                                <span class="badge ${item.type == 'lost' ? 'badge-lost' : 'badge-found'}">
                                        ${item.type == 'lost' ? '丢失物品' : '捡到物品'}
                                </span>
                                <span class="badge ${item.status == 'pending' ? 'badge-pending' :
                                      item.status == 'claimed' ? 'badge-claimed' :
                                      item.status == 'found' ? 'badge-found' :
                                      item.status == 'searching' ? 'badge-searching' : 'badge-secondary'}">
                                        ${item.status == 'pending' ? '待认领' :
                                                item.status == 'claimed' ? '已认领' :
                                                        item.status == 'found' ? '已找回' :
                                                                item.status == 'searching' ? '寻找中' : '未知状态'}
                                </span>
                            </div>
                        </div>

                        <!-- 基本信息 -->
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="info-card">
                                    <h6><i class="fas fa-folder"></i> 物品分类</h6>
                                    <h5 class="mt-2">${item.category}</h5>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="info-card">
                                    <h6><i class="fas fa-map-marker-alt"></i> 地点</h6>
                                    <h5 class="mt-2">${item.location}</h5>
                                </div>
                            </div>
                        </div>

                        <!-- 时间信息 -->
                        <div class="row mb-4">
                            <c:if test="${item.type == 'lost' && not empty item.lostDate}">
                                <div class="col-md-6">
                                    <div class="info-card">
                                        <h6><i class="fas fa-calendar-times"></i> 丢失时间</h6>
                                        <h5 class="mt-2">${item.lostDate}</h5>
                                    </div>
                                </div>
                            </c:if>
                            <c:if test="${item.type == 'found' && not empty item.foundDate}">
                                <div class="col-md-6">
                                    <div class="info-card">
                                        <h6><i class="fas fa-calendar-check"></i> 捡到时间</h6>
                                        <h5 class="mt-2">${item.foundDate}</h5>
                                    </div>
                                </div>
                            </c:if>
                        </div>

                        <!-- 详细描述 -->
                        <div class="mb-4">
                            <h5><i class="fas fa-align-left"></i> 详细描述</h5>
                            <div class="card">
                                <div class="card-body">
                                    <p class="card-text" style="white-space: pre-line;">${item.description}</p>
                                </div>
                            </div>
                        </div>

                        <!-- 发布者信息 -->
                        <div class="card mb-4">
                            <div class="card-header bg-light">
                                <h5 class="mb-0"><i class="fas fa-user"></i> 发布者信息</h5>
                            </div>
                            <div class="card-body">
                                <div class="d-flex align-items-center">
                                    <c:choose>
                                        <c:when test="${not empty item.userAvatar and item.userAvatar != ''}">
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/${item.userAvatar}"
                                                 class="rounded-circle me-3" width="60" height="60" alt="头像"
                                                 onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/avatars/1.png';">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                                 class="rounded-circle me-3" width="60" height="60" alt="头像">
                                        </c:otherwise>
                                    </c:choose>

                                    <div>
                                        <h5 class="mb-1">${item.username}</h5>
                                        <p class="text-muted mb-0">用户ID: ${item.userId} | 发布于 ${item.createTime}</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 操作按钮区域 -->
                <div class="card mb-4">
                    <div class="card-body p-4">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                            <!-- 左侧：发布者操作按钮 -->
                            <div class="d-flex flex-wrap align-items-center gap-2">
                                <c:if test="${not empty sessionScope.user && sessionScope.user.userId == item.userId}">
                                    <a href="${pageContext.request.contextPath}/item/edit?id=${item.itemId}"
                                       class="btn btn-warning d-flex align-items-center gap-1">
                                        <i class="fas fa-edit"></i> 编辑
                                    </a>
                                    <button type="button" class="btn btn-danger d-flex align-items-center gap-1"
                                            onclick="confirmDelete(${item.itemId})">
                                        <i class="fas fa-trash"></i> 删除
                                    </button>
                                    <button type="button" class="btn btn-info d-flex align-items-center gap-1"
                                            data-bs-toggle="modal" data-bs-target="#updateImageModal">
                                        <i class="fas fa-image"></i> 修改图片
                                    </button>

                                    <!-- 状态更新按钮 -->
                                    <div class="btn-group">
                                        <button type="button" class="btn btn-primary d-flex align-items-center gap-1 dropdown-toggle"
                                                data-bs-toggle="dropdown" aria-expanded="false">
                                            <i class="fas fa-sync-alt"></i> 更新状态
                                        </button>
                                        <ul class="dropdown-menu">
                                            <li>
                                                <a class="dropdown-item" href="#"
                                                   onclick="updateStatus(${item.itemId}, 'pending')">
                                                    <i class="fas fa-clock me-2"></i> 标记为待认领
                                                </a>
                                            </li>
                                            <li>
                                                <a class="dropdown-item" href="#"
                                                   onclick="updateStatus(${item.itemId}, 'claimed')">
                                                    <i class="fas fa-check-circle me-2"></i> 标记为已认领
                                                </a>
                                            </li>
                                            <li>
                                                <a class="dropdown-item" href="#"
                                                   onclick="updateStatus(${item.itemId}, 'found')">
                                                    <i class="fas fa-check-circle me-2"></i> 标记为已找回
                                                </a>
                                            </li>
                                            <li>
                                                <a class="dropdown-item" href="#"
                                                   onclick="updateStatus(${item.itemId}, 'searching')">
                                                    <i class="fas fa-search me-2"></i> 标记为寻找中
                                                </a>
                                            </li>
                                        </ul>
                                    </div>
                                </c:if>
                            </div>

                            <!-- 右侧：联系按钮 -->
                            <!-- 右侧：联系按钮 -->
                            <div class="d-flex flex-wrap align-items-center gap-2">
                                <c:if test="${not empty sessionScope.user}">
                                    <!-- 只有当用户已登录，并且不是物品发布者时才显示举报按钮 -->
                                    <c:if test="${sessionScope.user.userId != item.userId}">
                                        <button type="button" class="btn btn-outline-danger d-flex align-items-center gap-1"
                                                id="reportBtn" data-item-id="${item.itemId}">
                                            <i class="fas fa-flag"></i> 举报
                                        </button>
                                    </c:if>

                                    <!-- 只有当用户已登录，并且不是物品发布者时才显示联系发布者按钮 -->
                                    <c:if test="${sessionScope.user.userId != item.userId}">
                                        <!-- 确保参数正确传递 -->
                                        <c:url var="messageUrl" value="../message/send.jsp">
                                            <c:param name="itemId" value="${item.itemId}" />
                                            <c:param name="receiverId" value="${item.userId}" />
                                            <c:param name="itemTitle" value="${item.title}" />
                                        </c:url>
                                        <a href="${pageContext.request.contextPath}/messages/send?itemId=${item.itemId}&receiverId=${item.userId}&itemTitle=${fn:escapeXml(item.title)}"
                                           class="btn btn-primary d-flex align-items-center gap-1 px-3">
                                            <i class="fas fa-envelope me-1"></i> 联系发布者
                                        </a>
                                    </c:if>
                                </c:if>

                                <!-- 如果用户未登录，显示登录提示 -->
                                <c:if test="${empty sessionScope.user}">
                                    <button type="button" class="btn btn-outline-danger d-flex align-items-center gap-1"
                                            onclick="redirectToLogin()">
                                        <i class="fas fa-flag"></i> 举报
                                    </button>
                                    <a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="btn btn-primary d-flex align-items-center gap-1 px-3">
                                        <i class="fas fa-sign-in-alt me-1"></i> 登录后联系
                                    </a>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </c:if>
</div>

<!-- 修改图片模态框 -->
<div class="modal fade" id="updateImageModal" tabindex="-1" aria-labelledby="updateImageModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="updateImageModalLabel">修改物品图片</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form id="updateImageForm" enctype="multipart/form-data">
                <div class="modal-body">
                    <input type="hidden" name="itemId" id="itemIdForImage" value="${item.itemId}">

                    <!-- 当前图片预览 -->
                    <div class="mb-3 text-center">
                        <h6>当前图片：</h6>
                        <c:choose>
                            <c:when test="${not empty item.imageUrl}">
                                <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                     class="img-thumbnail mb-2" style="max-height: 150px;" alt="当前物品图片">
                            </c:when>
                            <c:otherwise>
                                <div class="text-muted mb-2">暂无图片</div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <!-- 新图片选择 -->
                    <div class="mb-3">
                        <label for="newItemImage" class="form-label">选择新图片</label>
                        <input class="form-control" type="file" id="newItemImage" name="itemImage" accept="image/*" required>
                        <div class="form-text">支持格式：JPG, PNG, GIF，最大5MB</div>
                    </div>

                    <!-- 新图片预览 -->
                    <div class="mb-3">
                        <h6>新图片预览：</h6>
                        <img id="imagePreview" class="img-thumbnail d-none" style="max-height: 150px;" alt="新图片预览">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                    <button type="submit" class="btn btn-primary">更新图片</button>
                </div>
            </form>
        </div>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<%@ include file="/jsp/user/report_modal.jsp" %>
<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // 全局变量
    const contextPath = '${pageContext.request.contextPath}';

    // 确认删除
    function confirmDelete(itemId) {
        console.log("confirmDelete函数被调用，itemId:", itemId);

        // 防止重复点击
        const deleteBtn = event.target;
        if (deleteBtn.hasAttribute('data-deleting')) {
            console.log("删除操作正在进行中，请等待...");
            return;
        }

        // 标记为正在删除
        deleteBtn.setAttribute('data-deleting', 'true');
        const originalText = deleteBtn.innerHTML;
        deleteBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 删除中...';
        deleteBtn.disabled = true;

        if (confirm('确定要删除这个物品吗？删除后将无法恢复！')) {
            console.log("用户确认删除，开始发送请求");

            // 使用正确的URL路径
            const url = contextPath + '/item/delete';
            console.log("请求URL:", url);
            console.log("请求参数id:", itemId);

            // 方法1：使用URLSearchParams（推荐）
            const params = new URLSearchParams();
            params.append('id', itemId.toString());

            // 发送POST请求
            fetch(url, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: params
            })
                .then(response => {
                    console.log("收到响应，状态码:", response.status);
                    return response.json();
                })
                .then(data => {
                    console.log("响应数据:", data);

                    // 恢复按钮状态
                    deleteBtn.removeAttribute('data-deleting');
                    deleteBtn.innerHTML = originalText;
                    deleteBtn.disabled = false;

                    if (data.success) {
                        alert(data.message);
                        // 删除成功后重定向到用户物品列表页面
                        setTimeout(() => {
                            window.location.href = contextPath + '/user/items';
                        }, 500);
                    } else {
                        alert('删除失败：' + data.message);
                    }
                })
                .catch(error => {
                    console.error('删除请求失败:', error);
                    alert('删除失败，请稍后重试');

                    // 恢复按钮状态
                    deleteBtn.removeAttribute('data-deleting');
                    deleteBtn.innerHTML = originalText;
                    deleteBtn.disabled = false;
                });
        } else {
            console.log("用户取消删除");

            // 恢复按钮状态
            deleteBtn.removeAttribute('data-deleting');
            deleteBtn.innerHTML = originalText;
            deleteBtn.disabled = false;
        }
    }

    // 更新状态
    function updateStatus(itemId, status) {
        console.log('=== 开始更新状态 ===');
        console.log('itemId:', itemId);
        console.log('status:', status);
        console.log('contextPath:', contextPath);

        if (confirm('确定要更新物品状态吗？')) {
            // 显示加载中
            const originalStatusText = $('.btn-group .dropdown-toggle').text();
            $('.btn-group .dropdown-toggle').html('<i class="fas fa-spinner fa-spin"></i> 更新中...');

            $.ajax({
                url: contextPath + '/item/update-status',
                type: 'POST',
                contentType: 'application/x-www-form-urlencoded; charset=UTF-8',
                data: {
                    itemId: itemId,
                    status: status
                },
                dataType: 'json',
                success: function(response, textStatus, jqXHR) {
                    console.log('请求成功，响应:', response);
                    console.log('响应状态:', textStatus);
                    console.log('HTTP状态码:', jqXHR.status);

                    if (response && response.success) {
                        alert('状态更新成功！');
                        // 延迟0.5秒刷新页面，让用户看到成功提示
                        setTimeout(function() {
                            location.reload();
                        }, 500);
                    } else {
                        alert('状态更新失败：' + (response ? response.message : '未知错误'));
                        // 恢复按钮状态
                        $('.btn-group .dropdown-toggle').html(originalStatusText);
                    }
                },
                error: function(jqXHR, textStatus, errorThrown) {
                    console.error('请求失败:');
                    console.error('状态:', textStatus);
                    console.error('错误:', errorThrown);
                    console.error('响应文本:', jqXHR.responseText);
                    console.error('HTTP状态码:', jqXHR.status);

                    let errorMsg = '请求失败，请稍后重试！';

                    if (jqXHR.status === 401) {
                        errorMsg = '请先登录';
                    } else if (jqXHR.status === 403) {
                        errorMsg = '权限不足，只有发布者可以修改状态';
                    } else if (jqXHR.status === 404) {
                        errorMsg = '物品不存在';
                    } else if (jqXHR.status === 400) {
                        errorMsg = '参数错误';
                    }

                    alert(errorMsg);
                    // 恢复按钮状态
                    $('.btn-group .dropdown-toggle').html(originalStatusText);
                },
                complete: function() {
                    console.log('请求完成');
                }
            });
        }
    }

    // 图片点击放大
    $(document).ready(function() {
        // 图片放大功能
        $('.item-image').click(function() {
            const imgSrc = $(this).attr('src');
            if (imgSrc) {
                const modalHtml = `
                    <div class="modal fade" id="imageModal" tabindex="-1" aria-hidden="true">
                        <div class="modal-dialog modal-dialog-centered modal-lg">
                            <div class="modal-content">
                                <div class="modal-header">
                                    <h5 class="modal-title">图片预览</h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                </div>
                                <div class="modal-body text-center">
                                    <img src="\${imgSrc}" class="img-fluid" alt="物品图片">
                                </div>
                            </div>
                        </div>
                    </div>
                `;
                $('body').append(modalHtml);
                $('#imageModal').modal('show');
                $('#imageModal').on('hidden.bs.modal', function() {
                    $(this).remove();
                });
            }
        });

        // 图片预览功能
        $('#newItemImage').on('change', function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    $('#imagePreview')
                        .attr('src', e.target.result)
                        .removeClass('d-none');
                }
                reader.readAsDataURL(file);
            }
        });

        // 图片上传表单提交
        $('#updateImageForm').on('submit', function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            const submitBtn = $(this).find('button[type="submit"]');
            const originalText = submitBtn.html();

            submitBtn.html('<i class="fas fa-spinner fa-spin"></i> 上传中...');
            submitBtn.prop('disabled', true);

            $.ajax({
                url: contextPath + '/item/updateImage',
                type: 'POST',
                data: formData,
                processData: false,
                contentType: false,
                success: function(response) {
                    if (response.success) {
                        alert('图片更新成功！');
                        $('#updateImageModal').modal('hide');
                        location.reload();
                    } else {
                        alert('图片更新失败：' + response.message);
                        submitBtn.html(originalText);
                        submitBtn.prop('disabled', false);
                    }
                },
                error: function() {
                    alert('上传失败，请稍后重试！');
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                }
            });
        });

        // 评论相关功能
        initCommentFunctions();
    });

    // 初始化评论功能
    function initCommentFunctions() {
        // 字符计数
        $('#commentContent').on('input', function() {
            const length = $(this).val().length;
            $('#charCount').text(length);
        });

        // 表单提交 - 修复：使用正确的URL和方法
        $('#commentForm').on('submit', function(e) {
            e.preventDefault();

            const content = $('#commentContent').val().trim();
            if (!content) {
                showAlert('评论内容不能为空', 'error');
                return;
            }

            const formData = $(this).serialize();
            const submitBtn = $(this).find('button[type="submit"]');
            const originalText = submitBtn.html();

            submitBtn.html('<i class="fas fa-spinner fa-spin me-1"></i>发表中...');
            submitBtn.prop('disabled', true);

            $.ajax({
                url: contextPath + '/comment/add',
                type: 'POST',
                data: formData,
                success: function(response) {
                    // 注意：这里response可能是字符串或对象，需要处理
                    let result;
                    try {
                        result = typeof response === 'string' ? JSON.parse(response) : response;
                    } catch (e) {
                        console.error('解析响应失败:', e);
                        showAlert('服务器响应格式错误', 'error');
                        return;
                    }

                    if (result.success) {
                        // 清空表单
                        $('#commentContent').val('');
                        $('#charCount').text('0');

                        // 添加新评论到列表
                        addNewComment(result.comment);

                        // 更新评论数量
                        updateCommentCount(1);

                        showAlert('评论发表成功', 'success');
                    } else {
                        showAlert('发表失败：' + result.message, 'error');
                    }
                },
                error: function(xhr, status, error) {
                    console.error('AJAX错误:', status, error);
                    showAlert('发表失败：网络错误或服务器无响应', 'error');
                },
                complete: function() {
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                }
            });
        });
    }

    // 添加新评论到页面
    function addNewComment(comment) {
        const commentHtml = `
            <div class="comment-item mb-3" id="comment-\${comment.commentId}">
                <div class="d-flex">
                    <div class="flex-shrink-0 me-3">
                        <img src="\${contextPath}/uploads/avatars/\${comment.userAvatar || '1.png'}"
                             class="rounded-circle"
                             width="50" height="50"
                             alt="\${comment.username}"
                             onerror="this.src='\${contextPath}/uploads/avatars/1.png'">
                    </div>
                    <div class="flex-grow-1">
                        <div class="d-flex justify-content-between align-items-start">
                            <div>
                                <strong>\${comment.username}</strong>
                                <span class="text-muted ms-2" style="font-size: 0.9rem;">
                                    <i class="far fa-clock"></i> \${comment.createTime}
                                </span>
                            </div>
                            <button type="button" class="btn btn-sm btn-outline-danger"
                                    onclick="deleteComment(\${comment.commentId})"
                                    title="删除评论">
                                <i class="fas fa-trash-alt"></i>
                            </button>
                        </div>
                        <p class="mt-2 mb-1">\${comment.content}</p>
                    </div>
                </div>
            </div>
        `;

        // 添加到评论列表顶部
        if ($('#commentsList .text-center').length > 0) {
            $('#commentsList').html(commentHtml);
        } else {
            $('#commentsList').prepend(commentHtml);
        }
    }

    // 删除评论
    function deleteComment(commentId) {
        if (confirm('确定要删除这条评论吗？此操作不可恢复！')) {
            $.ajax({
                url: contextPath + '/comment/delete',
                type: 'POST',
                data: { commentId: commentId },
                success: function(response) {
                    let result;
                    try {
                        result = typeof response === 'string' ? JSON.parse(response) : response;
                    } catch (e) {
                        console.error('解析响应失败:', e);
                        showAlert('服务器响应格式错误', 'error');
                        return;
                    }

                    if (result.success) {
                        $('#comment-' + commentId).fadeOut(300, function() {
                            $(this).remove();
                            updateCommentCount(-1);
                        });
                        showAlert('评论删除成功', 'success');
                    } else {
                        showAlert('删除失败：' + result.message, 'error');
                    }
                },
                error: function() {
                    showAlert('请求失败，请稍后重试', 'error');
                }
            });
        }
    }

    // 更新评论数量
    function updateCommentCount(change) {
        const countElement = $('#commentCount');
        const currentCount = parseInt(countElement.text()) || 0;
        const newCount = Math.max(0, currentCount + change);
        countElement.text(newCount);
    }

    // 显示提示消息
    function showAlert(message, type) {
        $('.alert-comment').remove();

        const alertClass = type === 'success' ? 'alert-success' : 'alert-danger';
        const alertHtml = `
            <div class="alert alert-comment \${alertClass} alert-dismissible fade show" role="alert">
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                \${message}
            </div>
        `;

        $('.comment-form').before(alertHtml);

        setTimeout(() => {
            $('.alert-comment').alert('close');
        }, 3000);
    }

    // 举报按钮事件处理
    $(document).ready(function() {
        // 举报按钮点击事件
        $('#reportBtn').click(function(e) {
            e.preventDefault();
            e.stopPropagation();

            console.log('举报按钮被点击');

            // 获取物品ID
            const itemId = $(this).data('item-id');
            console.log('物品ID:', itemId);

            if (!itemId) {
                alert('无法获取物品信息');
                return false;
            }

            // 直接设置模态框中的物品ID
            $('#reportItemId').val(itemId);

            // 显示模态框
            const reportModal = new bootstrap.Modal(document.getElementById('reportModal'));
            reportModal.show();

            return false;
        });

        // 举报表单提交
        $('#reportForm').submit(function(e) {
            e.preventDefault();

            const formData = $(this).serialize();
            const submitBtn = $(this).find('button[type="submit"]');
            const originalText = submitBtn.html();

            submitBtn.html('<i class="fas fa-spinner fa-spin"></i> 提交中...');
            submitBtn.prop('disabled', true);

            $.ajax({
                url: contextPath + '/report/add',
                type: 'POST',
                data: formData,
                success: function(response) {
                    let result;
                    try {
                        result = typeof response === 'string' ? JSON.parse(response) : response;
                    } catch (e) {
                        console.error('解析响应失败:', e);
                        alert('服务器响应格式错误');
                        return;
                    }

                    if (result.success) {
                        alert('举报提交成功！感谢您的反馈。');
                        $('#reportModal').modal('hide');
                        $('#reportForm')[0].reset();
                    } else {
                        alert('提交失败：' + result.message);
                    }
                },
                error: function(xhr, status, error) {
                    console.error('举报提交失败:', error);
                    alert('提交失败，请稍后重试！');
                },
                complete: function() {
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);
                }
            });
        });
    });

    // 跳转到登录页面
    function redirectToLogin() {
        if (confirm('请先登录后再进行举报操作！是否立即前往登录页面？')) {
            window.location.href = contextPath + '/jsp/user/login.jsp';
        }
    }

    // 修改现有的 showLoginRequired 函数
    function showLoginRequired() {
        if (confirm('请先登录后再进行此操作！是否立即前往登录页面？')) {
            window.location.href = contextPath + '/jsp/user/login.jsp';
        }
    }

</script>
</body>
</html>