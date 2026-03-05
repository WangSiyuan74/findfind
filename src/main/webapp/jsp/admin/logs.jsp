<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>日志管理 - 管理员控制台</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>
    <style>
        /* 日志页面特定样式 */
        .stats {
            background: #e7f3fe;
            padding: 12px 15px;
            border-radius: 4px;
            margin-bottom: 15px;
            border-left: 4px solid #2196F3;
        }

        .stats p {
            margin: 0;
            color: #0c5460;
            font-weight: 500;
        }

        .log-details {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 4px;
            font-family: 'Courier New', monospace;
            font-size: 13px;
            white-space: pre-wrap;
            word-wrap: break-word;
            max-height: 400px;
            overflow-y: auto;
        }

        /* 徽章样式 */
        .badge-error {
            background-color: #dc3545;
            color: white;
        }

        .badge-info {
            background-color: #17a2b8;
            color: white;
        }

        .badge-warning {
            background-color: #ffc107;
            color: #212529;
        }

        .badge-secondary {
            background-color: #6c757d;
            color: white;
        }

        /* 输入组 */
        .input-group {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .input-group .form-control {
            flex: 1;
            min-width: 150px;
        }
    </style>
</head>
<body class="admin-page">
<!-- 管理员头部导航栏 -->
<%@ include file="../admin_components/admin_header.jsp" %>

<!-- 侧边栏 -->
<c:set var="active" value="system" scope="request" />
<%@ include file="../admin_components/admin_sidebar.jsp" %>

<!-- 主要内容容器 -->
<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-clipboard-list"></i> 日志管理
                    </h1>
                    <p class="page-subtitle">管理系统日志和监控信息</p>
                </div>
            </div>
        </div>

        <!-- 显示消息 -->
        <c:if test="${not empty message}">
            <div class="alert alert-success">
                    ${message}
            </div>
            <c:remove var="message" scope="session"/>
        </c:if>

        <c:if test="${not empty error}">
            <div class="alert alert-danger">
                    ${error}
            </div>
            <c:remove var="error" scope="session"/>
        </c:if>

        <!-- 搜索卡片 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-search me-2"></i> 日志搜索</h5>
            </div>
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/admin/logs" method="get" id="searchForm">
                    <div class="row g-3">
                        <div class="col-md-3">
                            <label for="username" class="form-label">用户名</label>
                            <input type="text" class="form-control" id="username"
                                   name="username" value="${searchUsername}" placeholder="输入用户名">
                        </div>

                        <div class="col-md-3">
                            <label for="module" class="form-label">模块</label>
                            <select class="form-control" id="module" name="module">
                                <option value="">所有模块</option>
                                <c:forEach var="module" items="${modules}">
                                    <option value="${module}" ${searchModule == module ? 'selected' : ''}>${module}</option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-md-2">
                            <label for="logLevel" class="form-label">日志级别</label>
                            <select class="form-control" id="logLevel" name="logLevel">
                                <option value="">所有级别</option>
                                <option value="INFO" ${searchLogLevel == 'INFO' ? 'selected' : ''}>INFO</option>
                                <option value="ERROR" ${searchLogLevel == 'ERROR' ? 'selected' : ''}>ERROR</option>
                                <option value="WARN" ${searchLogLevel == 'WARN' ? 'selected' : ''}>WARN</option>
                            </select>
                        </div>

                        <div class="col-md-2">
                            <label for="startDate" class="form-label">开始日期</label>
                            <input type="date" class="form-control" id="startDate"
                                   name="startDate" value="${startDate}">
                        </div>

                        <div class="col-md-2">
                            <label for="endDate" class="form-label">结束日期</label>
                            <input type="date" class="form-control" id="endDate"
                                   name="endDate" value="${endDate}">
                        </div>
                    </div>

                    <div class="row mt-3">
                        <div class="col-md-12 text-end">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-search"></i> 搜索
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="resetSearch()">
                                <i class="fas fa-redo"></i> 重置
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- 日志列表卡片 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i> 日志列表</h5>
            </div>
            <div class="card-body">
                <!-- 统计信息 -->
                <div class="stats">
                    <p><i class="fas fa-chart-bar"></i> 共找到 <strong>${totalLogs}</strong> 条日志记录，当前显示第 <strong>${currentPage}</strong> 页 / 共 <strong>${totalPages}</strong> 页</p>
                </div>

                <c:choose>
                    <c:when test="${not empty logs}">
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>用户名</th>
                                    <th>操作</th>
                                    <th>模块</th>
                                    <th>级别</th>
                                    <th>时间</th>
                                    <!-- 删除操作按钮列 -->
                                </tr>
                                </thead>
                                <tbody>
                                <c:forEach var="log" items="${logs}">
                                    <tr>
                                        <td>${log.logId}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${log.userId == 0}">
                                                    <span style="color: #6c757d;">系统</span>
                                                </c:when>
                                                <c:when test="${empty log.username}">
                                                    用户ID:${log.userId}
                                                </c:when>
                                                <c:otherwise>
                                                    <strong>${log.username}</strong>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>${log.action}</td>
                                        <td>
                                            <span class="badge badge-secondary">${log.module}</span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${log.logLevel == 'INFO'}">
                                                    <span class="badge badge-info">${log.logLevel}</span>
                                                </c:when>
                                                <c:when test="${log.logLevel == 'ERROR'}">
                                                    <span class="badge badge-error">${log.logLevel}</span>
                                                </c:when>
                                                <c:when test="${log.logLevel == 'WARN'}">
                                                    <span class="badge badge-warning">${log.logLevel}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-secondary">${log.logLevel}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <fmt:formatDate value="${log.createdAt}" pattern="yyyy-MM-dd HH:mm:ss"/>
                                        </td>
                                        <!-- 删除操作按钮单元格 -->
                                    </tr>
                                </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center py-5">
                            <i class="fas fa-clipboard-list fa-3x text-muted mb-3 opacity-25"></i>
                            <h5 class="text-muted">暂无日志记录</h5>
                            <p class="text-muted small">当前没有找到匹配的日志记录</p>
                        </div>
                    </c:otherwise>
                </c:choose>

                <!-- 分页 -->
                <c:if test="${totalPages > 1}">
                    <nav>
                        <ul class="pagination justify-content-center">
                            <!-- 第一页 -->
                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                <c:url var="firstPageUrl" value="/admin/logs">
                                    <c:param name="page" value="1"/>
                                    <c:if test="${not empty searchUsername}">
                                        <c:param name="username" value="${searchUsername}"/>
                                    </c:if>
                                    <c:if test="${not empty searchModule}">
                                        <c:param name="module" value="${searchModule}"/>
                                    </c:if>
                                    <c:if test="${not empty searchLogLevel}">
                                        <c:param name="logLevel" value="${searchLogLevel}"/>
                                    </c:if>
                                    <c:if test="${not empty startDate}">
                                        <c:param name="startDate" value="${startDate}"/>
                                    </c:if>
                                    <c:if test="${not empty endDate}">
                                        <c:param name="endDate" value="${endDate}"/>
                                    </c:if>
                                </c:url>
                                <a class="page-link" href="${firstPageUrl}">首页</a>
                            </li>

                            <!-- 上一页 -->
                            <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                <c:url var="prevPageUrl" value="/admin/logs">
                                    <c:param name="page" value="${currentPage - 1}"/>
                                    <c:if test="${not empty searchUsername}">
                                        <c:param name="username" value="${searchUsername}"/>
                                    </c:if>
                                    <c:if test="${not empty searchModule}">
                                        <c:param name="module" value="${searchModule}"/>
                                    </c:if>
                                    <c:if test="${not empty searchLogLevel}">
                                        <c:param name="logLevel" value="${searchLogLevel}"/>
                                    </c:if>
                                    <c:if test="${not empty startDate}">
                                        <c:param name="startDate" value="${startDate}"/>
                                    </c:if>
                                    <c:if test="${not empty endDate}">
                                        <c:param name="endDate" value="${endDate}"/>
                                    </c:if>
                                </c:url>
                                <a class="page-link" href="${prevPageUrl}">上一页</a>
                            </li>

                            <!-- 页码 -->
                            <c:forEach begin="1" end="${totalPages}" var="i">
                                <c:choose>
                                    <c:when test="${i == currentPage}">
                                        <li class="page-item active">
                                            <span class="page-link">${i}</span>
                                        </li>
                                    </c:when>
                                    <c:when test="${i >= currentPage - 2 && i <= currentPage + 2}">
                                        <li class="page-item">
                                            <c:url var="pageUrl" value="/admin/logs">
                                                <c:param name="page" value="${i}"/>
                                                <c:if test="${not empty searchUsername}">
                                                    <c:param name="username" value="${searchUsername}"/>
                                                </c:if>
                                                <c:if test="${not empty searchModule}">
                                                    <c:param name="module" value="${searchModule}"/>
                                                </c:if>
                                                <c:if test="${not empty searchLogLevel}">
                                                    <c:param name="logLevel" value="${searchLogLevel}"/>
                                                </c:if>
                                                <c:if test="${not empty startDate}">
                                                    <c:param name="startDate" value="${startDate}"/>
                                                </c:if>
                                                <c:if test="${not empty endDate}">
                                                    <c:param name="endDate" value="${endDate}"/>
                                                </c:if>
                                            </c:url>
                                            <a class="page-link" href="${pageUrl}">${i}</a>
                                        </li>
                                    </c:when>
                                </c:choose>
                            </c:forEach>

                            <!-- 下一页 -->
                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                <c:url var="nextPageUrl" value="/admin/logs">
                                    <c:param name="page" value="${currentPage + 1}"/>
                                    <c:if test="${not empty searchUsername}">
                                        <c:param name="username" value="${searchUsername}"/>
                                    </c:if>
                                    <c:if test="${not empty searchModule}">
                                        <c:param name="module" value="${searchModule}"/>
                                    </c:if>
                                    <c:if test="${not empty searchLogLevel}">
                                        <c:param name="logLevel" value="${searchLogLevel}"/>
                                    </c:if>
                                    <c:if test="${not empty startDate}">
                                        <c:param name="startDate" value="${startDate}"/>
                                    </c:if>
                                    <c:if test="${not empty endDate}">
                                        <c:param name="endDate" value="${endDate}"/>
                                    </c:if>
                                </c:url>
                                <a class="page-link" href="${nextPageUrl}">下一页</a>
                            </li>

                            <!-- 最后一页 -->
                            <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                <c:url var="lastPageUrl" value="/admin/logs">
                                    <c:param name="page" value="${totalPages}"/>
                                    <c:if test="${not empty searchUsername}">
                                        <c:param name="username" value="${searchUsername}"/>
                                    </c:if>
                                    <c:if test="${not empty searchModule}">
                                        <c:param name="module" value="${searchModule}"/>
                                    </c:if>
                                    <c:if test="${not empty searchLogLevel}">
                                        <c:param name="logLevel" value="${searchLogLevel}"/>
                                    </c:if>
                                    <c:if test="${not empty startDate}">
                                        <c:param name="startDate" value="${startDate}"/>
                                    </c:if>
                                    <c:if test="${not empty endDate}">
                                        <c:param name="endDate" value="${endDate}"/>
                                    </c:if>
                                </c:url>
                                <a class="page-link" href="${lastPageUrl}">末页</a>
                            </li>
                        </ul>
                    </nav>
                </c:if>
            </div>
        </div>

        <!-- 清除日志卡片 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-trash-alt me-2"></i> 清除旧日志</h5>
            </div>
            <div class="card-body">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle"></i>
                    <strong>警告：</strong>此操作将永久删除指定天数前的日志记录，不可恢复！
                </div>

                <form action="${pageContext.request.contextPath}/admin/logs" method="post"
                      onsubmit="return confirmClearLogs()">
                    <input type="hidden" name="action" value="clear">
                    <div class="input-group">
                        <input type="number" class="form-control" name="days"
                               value="30" min="1" max="365" required style="max-width: 150px;">
                        <span style="padding: 0 10px; white-space: nowrap;">天前的日志记录</span>
                        <button type="submit" class="btn btn-danger">
                            <i class="fas fa-trash"></i> 立即清除
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- Bootstrap Bundle with Popper -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<!-- JavaScript -->
<script>
    // 重置搜索表单
    function resetSearch() {
        window.location.href = '${pageContext.request.contextPath}/admin/logs';
    }

    // 确认清除日志
    function confirmClearLogs() {
        var days = document.querySelector('input[name="days"]').value;
        return confirm('确定要清除 ' + days + ' 天前的所有日志记录吗？\n\n此操作不可恢复！');
    }

    // 页面加载时设置日期默认值
    document.addEventListener('DOMContentLoaded', function() {
        // 设置开始日期为30天前，结束日期为今天
        var today = new Date();
        var thirtyDaysAgo = new Date();
        thirtyDaysAgo.setDate(today.getDate() - 30);

        // 格式化日期为YYYY-MM-DD
        function formatDate(date) {
            var year = date.getFullYear();
            var month = (date.getMonth() + 1).toString().padStart(2, '0');
            var day = date.getDate().toString().padStart(2, '0');
            return year + '-' + month + '-' + day;
        }

        var startDateInput = document.getElementById('startDate');
        var endDateInput = document.getElementById('endDate');

        // 如果输入框为空，设置默认值
        if (startDateInput && !startDateInput.value) {
            startDateInput.value = formatDate(thirtyDaysAgo);
        }

        if (endDateInput && !endDateInput.value) {
            endDateInput.value = formatDate(today);
        }
    });
</script>
</body>
</html>