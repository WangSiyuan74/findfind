<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>物品列表 - 校园失物招领平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 图标 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        body {
            padding-top: 70px; /* 为固定导航栏留出空间 */
            background-color: #f8f9fa;
        }

        .item-card {
            transition: transform 0.3s, box-shadow 0.3s;
            height: 100%;
            border-radius: 12px;
            overflow: hidden;
            border: none;
            margin-bottom: 25px;
        }

        .item-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .item-img {
            height: 200px;
            object-fit: cover;
            width: 100%;
        }

        /* 修改为渐变色彩 */
        .badge-lost {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            border: none;
        }

        .badge-found {
            background: linear-gradient(135deg, #00b09b 0%, #96c93d 100%);
            color: white;
            border: none;
        }

        .badge-pending {
            background: linear-gradient(135deg, #f6d365 0%, #fda085 100%);
            color: #000;
            border: none;
        }

        .badge-claimed {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: white;
            border: none;
        }

        .badge-completed {
            background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
            color: #2c3e50;
            border: none;
        }

        .badge-status-lost {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
        }

        .badge-status-searching {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            border: none;
        }

        /* 修改筛选卡片为渐变 */
        .filter-card {
            border-radius: 12px;
            border: none;
            box-shadow: 0 4px 15px rgba(0,0,0,0.08);
            background: white;
        }

        .filter-header {
            border-radius: 12px 12px 0 0 !important;
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%) !important;
            color: white !important;
        }

        /* 修改统计卡片为渐变 */
        .stat-card {
            border-radius: 12px;
            border: none;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            transition: all 0.3s;
            color: white;
            height: 100%; /* 确保所有卡片高度一致 */
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .stat-card:hover {
            transform: translateY(-3px);
        }

        /* 第一个统计卡片 - 失物招领 */
        .bg-danger {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%) !important;
            border: none;
        }

        /* 第二个统计卡片 - 捡到物品 */
        .bg-success {
            background: linear-gradient(135deg, #00b09b 0%, #96c93d 100%) !important;
            border: none;
        }

        /* 第三个统计卡片 - 待认领 */
        .bg-warning {
            background: linear-gradient(135deg, #f6d365 0%, #fda085 100%) !important;
            border: none;
        }

        /* 第四个统计卡片 - 寻找中 */
        .bg-info {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%) !important;
            border: none;
        }

        /* 统计卡片标题和数字样式 */
        .stat-card .card-title {
            font-size: 1rem;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
        }

        .stat-card .card-text {
            font-size: 2.2rem;
            font-weight: 700;
            margin-bottom: 0;
        }

        .stat-card .card-body {
            padding: 1.2rem;
            text-align: center;
        }

        .stat-card .card-title i {
            margin-right: 0.5rem;
            font-size: 1.2rem;
        }

        /* 统计卡片容器 - 确保所有卡片在同一行且大小一致 */
        .stats-container {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 1.5rem;
        }

        .stats-container .col-md-3 {
            padding: 0 !important;
            flex: 1;
            min-width: 200px;
        }

        .btn-publish-fixed {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            box-shadow: 0 4px 15px rgba(37, 117, 252, 0.3);
            transition: all 0.3s ease;
        }

        .btn-publish-fixed:hover {
            transform: scale(1.1);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.4);
        }

        /* 按钮样式统一 */
        .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #1c6ae4 0%, #5a0db9 100%);
            border: none;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(37, 117, 252, 0.3);
        }

        .btn-outline-primary {
            border: 2px solid #2575fc;
            color: #2575fc;
            background: transparent;
        }

        .btn-outline-primary:hover {
            background: #2575fc;
            color: white;
            border-color: #2575fc;
        }

        .empty-state {
            padding: 60px 20px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.08);
        }

        /* 响应式调整 */
        @media (max-width: 992px) {
            .stats-container .col-md-3 {
                flex: 0 0 calc(50% - 8px);
                max-width: calc(50% - 8px);
            }
        }

        @media (max-width: 576px) {
            .stats-container .col-md-3 {
                flex: 0 0 100%;
                max-width: 100%;
            }

            .stat-card .card-text {
                font-size: 1.8rem;
            }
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
        </div>
    </div>
</div>

<div class="container mt-4">
    <!-- 搜索和筛选区域 -->
    <div class="card filter-card mb-4">
        <div class="card-header bg-primary text-white filter-header">
            <h5 class="mb-0"><i class="fas fa-filter"></i> 筛选与搜索</h5>
        </div>
        <div class="card-body">
            <form action="${pageContext.request.contextPath}/item/list" method="get" class="row g-3">
                <div class="col-md-3">
                    <label class="form-label">类型</label>
                    <select name="type" class="form-select">
                        <option value="">全部类型</option>
                        <option value="lost" ${param.type == 'lost' ? 'selected' : ''}>失物招领</option>
                        <option value="found" ${param.type == 'found' ? 'selected' : ''}>捡到物品</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label">分类</label>
                    <select name="category" class="form-select">
                        <option value="">全部分类</option>
                        <option value="证件" ${param.category == '证件' ? 'selected' : ''}>证件</option>
                        <option value="钱包" ${param.category == '钱包' ? 'selected' : ''}>钱包</option>
                        <option value="手机" ${param.category == '手机' ? 'selected' : ''}>手机</option>
                        <option value="书籍" ${param.category == '书籍' ? 'selected' : ''}>书籍</option>
                        <option value="其他" ${param.category == '其他' ? 'selected' : ''}>其他</option>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label">地点</label>
                    <input type="text" name="location" class="form-control" placeholder="输入地点" value="${param.location}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">状态</label>
                    <select name="status" class="form-select">
                        <option value="">全部状态</option>
                        <option value="pending" ${param.status == 'pending' ? 'selected' : ''}>待认领</option>
                        <option value="claimed" ${param.status == 'claimed' ? 'selected' : ''}>已认领</option>
                        <option value="found" ${param.status == 'found' ? 'selected' : ''}>已找回</option>
                        <option value="searching" ${param.status == 'searching' ? 'selected' : ''}>寻找中</option>
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label">关键词</label>
                    <input type="text" name="keyword" class="form-control" placeholder="输入物品标题或描述" value="${param.keyword}">
                </div>
                <div class="col-md-3">
                    <label class="form-label">排序</label>
                    <select name="orderBy" class="form-select">
                        <option value="newest" ${param.orderBy == 'newest' ? 'selected' : ''}>最新发布</option>
                        <option value="oldest" ${param.orderBy == 'oldest' ? 'selected' : ''}>最早发布</option>
                        <option value="views" ${param.orderBy == 'views' ? 'selected' : ''}>最多浏览</option>
                    </select>
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fas fa-search"></i> 搜索
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- 统计信息 - 四个卡片放在统一行 -->
    <div class="row stats-container">
        <!-- 失物招领 -->
        <div class="col-md-3">
            <div class="card text-white bg-danger stat-card">
                <div class="card-body">
                    <h5 class="card-title"><i class="fas fa-search"></i> 失物招领</h5>
                    <p class="card-text">${lostCount}</p>
                </div>
            </div>
        </div>

        <!-- 捡到物品 -->
        <div class="col-md-3">
            <div class="card text-white bg-success stat-card">
                <div class="card-body">
                    <h5 class="card-title"><i class="fas fa-hands-helping"></i> 捡到物品</h5>
                    <p class="card-text">${foundCount}</p>
                </div>
            </div>
        </div>

        <!-- 待认领 -->
        <div class="col-md-3">
            <div class="card text-white bg-warning stat-card">
                <div class="card-body">
                    <h5 class="card-title"><i class="fas fa-clock"></i> 待认领</h5>
                    <p class="card-text">${pendingCount}</p>
                </div>
            </div>
        </div>

        <!-- 寻找中 -->
        <div class="col-md-3">
            <div class="card text-white bg-info stat-card">
                <div class="card-body">
                    <h5 class="card-title"><i class="fas fa-search"></i> 寻找中</h5>
                    <p class="card-text">${searchingCount}</p>
                </div>
            </div>
        </div>
    </div>

    <!-- 物品列表 -->
    <div class="row">
        <c:choose>
            <c:when test="${not empty itemList}">
                <c:forEach var="item" items="${itemList}">
                    <div class="col-md-4 mb-4">
                        <div class="card item-card">
                            <!-- 物品图片 -->
                            <c:choose>
                                <c:when test="${not empty item.imageUrl}">
                                    <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                         class="card-img-top item-img" alt="${item.title}">
                                </c:when>
                                <c:otherwise>
                                    <div class="item-img bg-light d-flex align-items-center justify-content-center">
                                        <i class="fas fa-image fa-3x text-muted"></i>
                                    </div>
                                </c:otherwise>
                            </c:choose>

                            <div class="card-body">
                                <!-- 标题和状态 -->
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <h5 class="card-title">${item.title}</h5>
                                    <div>
                                        <span class="badge ${item.type == 'lost' ? 'badge-lost' : 'badge-found'}">
                                                ${item.type == 'lost' ? '丢失' : '捡到'}
                                        </span>
                                        <span class="badge ${item.status == 'pending' ? 'badge-pending' :
                                              item.status == 'claimed' ? 'badge-claimed' :
                                              item.status == 'found' ? 'badge-found' :
                                              item.status == 'searching' ? 'badge-status-searching' : 'badge-secondary'}">
                                                ${item.status == 'pending' ? '待认领' :
                                                        item.status == 'claimed' ? '已认领' :
                                                                item.status == 'found' ? '已找回' :
                                                                        item.status == 'searching' ? '寻找中' : '未知状态'}
                                        </span>
                                    </div>
                                </div>

                                <!-- 物品信息 -->
                                <p class="card-text">
                                    <small class="text-muted">
                                        <i class="fas fa-map-marker-alt"></i> ${item.location}<br>
                                        <i class="fas fa-folder"></i> ${item.category}<br>
                                        <c:if test="${item.type == 'lost'}">
                                            <i class="fas fa-calendar-times"></i>
                                            丢失时间: ${item.lostDate}<br>
                                        </c:if>
                                        <c:if test="${item.type == 'found'}">
                                            <i class="fas fa-calendar-check"></i>
                                            捡到时间: ${item.foundDate}<br>
                                        </c:if>
                                    </small>
                                </p>

                                <!-- 发布者信息 -->
                                <div class="d-flex align-items-center mt-3">
                                    <c:choose>
                                        <c:when test="${not empty item.userAvatar}">
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/${item.userAvatar}"
                                                 class="rounded-circle me-2" width="30" height="30" alt="头像"
                                                 onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}/uploads/avatars/1.png"
                                                 class="rounded-circle me-2" width="30" height="30" alt="默认头像">
                                        </c:otherwise>
                                    </c:choose>
                                    <div>
                                        <small>${item.username}</small><br>
                                        <small class="text-muted">
                                            <i class="far fa-clock"></i> ${item.createTime}
                                        </small>
                                    </div>
                                </div>

                                <!-- 操作按钮 -->
                                <div class="mt-3">
                                    <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                       class="btn btn-outline-primary btn-sm w-100">
                                        <i class="fas fa-info-circle"></i> 查看详情
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <div class="col-12">
                    <div class="empty-state text-center">
                        <i class="fas fa-info-circle fa-3x mb-3" style="color: #6c757d;"></i>
                        <h4>暂无物品信息</h4>
                        <p>还没有人发布物品信息，你可以成为第一个发布者</p>
                        <a href="${pageContext.request.contextPath}/item/publish" class="btn btn-primary mt-2">
                            <i class="fas fa-plus-circle"></i> 发布物品
                        </a>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- 发布按钮（固定在右下角） -->
    <c:if test="${not empty sessionScope.user}">
        <div class="position-fixed bottom-0 end-0 p-3" style="z-index: 1000;">
            <a href="${pageContext.request.contextPath}/item/publish"
               class="btn btn-primary btn-publish-fixed shadow-lg">
                <i class="fas fa-plus fa-lg"></i>
            </a>
        </div>
    </c:if>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</body>
</html>
[file content end]