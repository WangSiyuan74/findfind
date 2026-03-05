<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>举报管理 - 校园失物招领平台</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>

    <style>
        .report-status {
            padding: 3px 10px;
            border-radius: 15px;
            font-size: 0.85rem;
            font-weight: 500;
        }

        .status-pending {
            background-color: #fff3cd;
            color: #856404;
        }

        .status-investigating {
            background-color: #cce5ff;
            color: #004085;
        }

        .status-resolved {
            background-color: #d4edda;
            color: #155724;
        }

        .status-rejected {
            background-color: #f8d7da;
            color: #721c24;
        }

        /* 统计卡片样式 */
        .stat-card {
            border-radius: 10px;
            border: none;
            box-shadow: 0 0.125rem 0.25rem rgba(0, 0, 0, 0.075);
            transition: transform 0.3s;
            height: 100%;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
        }

        .icon-circle {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
    </style>
</head>
<body class="admin-page">
<!-- 管理员头部导航栏 -->
<%@ include file="../admin_components/admin_header.jsp" %>

<!-- 侧边栏 -->
<jsp:include page="../admin_components/admin_sidebar.jsp">
    <jsp:param name="active" value="report-manage" />
</jsp:include>

<!-- 主要内容容器 -->
<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-flag me-2"></i> 举报管理
                    </h1>
                    <p class="page-subtitle">管理系统用户举报内容</p>
                </div>
                <div>
                    <span class="badge bg-primary stat-badge">共 ${totalReports} 个举报</span>
                </div>
            </div>
        </div>

        <!-- 显示消息 -->
        <c:if test="${not empty param.msg}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                    ${param.msg}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    ${param.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- 统计卡片 -->
        <div class="row mb-4">
            <div class="col-xl-3 col-md-6">
                <div class="card stat-card">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-muted mb-0">待处理</h6>
                                <h3 class="mb-0 text-warning">${pendingReports}</h3>
                            </div>
                            <div class="icon-circle bg-warning text-white">
                                <i class="fas fa-clock fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="card stat-card">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-muted mb-0">已处理</h6>
                                <h3 class="mb-0 text-success">${resolvedReports}</h3>
                            </div>
                            <div class="icon-circle bg-success text-white">
                                <i class="fas fa-check-circle fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="card stat-card">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-muted mb-0">今日新增</h6>
                                <h3 class="mb-0 text-info">${newReportsToday}</h3>
                            </div>
                            <div class="icon-circle bg-info text-white">
                                <i class="fas fa-plus-circle fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="card stat-card">
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="text-muted mb-0">处理率</h6>
                                <h3 class="mb-0 text-primary">${handlingRate}%</h3>
                            </div>
                            <div class="icon-circle bg-primary text-white">
                                <i class="fas fa-chart-line fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 搜索栏 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-search me-2"></i> 搜索条件</h5>
            </div>
            <div class="card-body">
                <form method="get" class="row g-3">
                    <div class="col-md-3">
                        <input type="text" class="form-control" name="search" placeholder="搜索举报内容或ID" value="${param.search}">
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" name="reportType">
                            <option value="">所有举报类型</option>
                            <option value="spam" ${param.reportType == 'spam' ? 'selected' : ''}>垃圾信息</option>
                            <option value="fraud" ${param.reportType == 'fraud' ? 'selected' : ''}>欺诈信息</option>
                            <option value="inappropriate" ${param.reportType == 'inappropriate' ? 'selected' : ''}>不当内容</option>
                            <option value="duplicate" ${param.reportType == 'duplicate' ? 'selected' : ''}>重复发布</option>
                            <option value="illegal" ${param.reportType == 'illegal' ? 'selected' : ''}>违法信息</option>
                            <option value="other" ${param.reportType == 'other' ? 'selected' : ''}>其他问题</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <select class="form-select" name="status">
                            <option value="">所有状态</option>
                            <option value="pending" ${param.status == 'pending' ? 'selected' : ''}>待处理</option>
                            <option value="investigating" ${param.status == 'investigating' ? 'selected' : ''}>调查中</option>
                            <option value="resolved" ${param.status == 'resolved' ? 'selected' : ''}>已处理</option>
                            <option value="rejected" ${param.status == 'rejected' ? 'selected' : ''}>已驳回</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <button type="submit" class="btn btn-primary me-2">
                            <i class="fas fa-search"></i> 搜索
                        </button>
                        <a href="?page=1" class="btn btn-outline-secondary">
                            <i class="fas fa-redo"></i> 重置
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- 举报列表 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i> 举报列表</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>举报类型</th>
                            <th>举报内容</th>
                            <th>举报人</th>
                            <th>被举报对象</th>
                            <th>状态</th>
                            <th>举报时间</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="report" items="${reports}">
                            <tr>
                                <td>#${report.reportId}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${report.reportType == 'spam'}">
                                            <span class="badge bg-warning">垃圾信息</span>
                                        </c:when>
                                        <c:when test="${report.reportType == 'fraud'}">
                                            <span class="badge bg-danger">欺诈信息</span>
                                        </c:when>
                                        <c:when test="${report.reportType == 'inappropriate'}">
                                            <span class="badge bg-danger">不当内容</span>
                                        </c:when>
                                        <c:when test="${report.reportType == 'duplicate'}">
                                            <span class="badge bg-info">重复发布</span>
                                        </c:when>
                                        <c:when test="${report.reportType == 'illegal'}">
                                            <span class="badge bg-dark">违法信息</span>
                                        </c:when>
                                        <c:when test="${report.reportType == 'other'}">
                                            <span class="badge bg-secondary">其他问题</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${report.reportType}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div style="max-width: 300px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                                            ${report.description}
                                    </div>
                                </td>
                                <td>
                                    <c:if test="${not empty report.reporterName}">
                                        用户：${report.reporterName}
                                    </c:if>
                                    <c:if test="${empty report.reporterName}">
                                        用户#${report.reporterId}
                                    </c:if>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${report.targetType == 'item'}">
                                            <c:if test="${not empty report.targetTitle}">
                                                <strong>${report.targetTitle}</strong>
                                                <br><small class="text-muted">(物品#${report.targetId})</small>
                                            </c:if>
                                            <c:if test="${empty report.targetTitle}">
                                                物品#${report.targetId}
                                            </c:if>
                                        </c:when>
                                        <c:when test="${report.targetType == 'user'}">
                                            <c:if test="${not empty report.targetTitle}">
                                                <strong>${report.targetTitle}</strong>
                                                <br><small class="text-muted">(用户#${report.targetId})</small>
                                            </c:if>
                                            <c:if test="${empty report.targetTitle}">
                                                用户#${report.targetId}
                                            </c:if>
                                        </c:when>
                                        <c:otherwise>
                                            ${report.targetType}#${report.targetId}
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${report.status == 'pending'}">
                                            <span class="report-status status-pending">待处理</span>
                                        </c:when>
                                        <c:when test="${report.status == 'investigating'}">
                                            <span class="report-status status-investigating">调查中</span>
                                        </c:when>
                                        <c:when test="${report.status == 'resolved'}">
                                            <span class="report-status status-resolved">已处理</span>
                                        </c:when>
                                        <c:when test="${report.status == 'rejected'}">
                                            <span class="report-status status-rejected">已驳回</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="report-status">${report.status}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td><small class="text-muted">${report.createdAt}</small></td>
                                <td>
                                    <button class="btn btn-sm btn-outline-primary"
                                            onclick="viewReport(${report.reportId})"
                                            title="查看详情">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <c:if test="${report.status == 'pending' || report.status == 'investigating'}">
                                        <button class="btn btn-sm btn-outline-success" onclick="resolveReport(${report.reportId})" title="标记为已处理">
                                            <i class="fas fa-check"></i>
                                        </button>
                                        <button class="btn btn-sm btn-outline-danger" onclick="rejectReport(${report.reportId})" title="驳回举报">
                                            <i class="fas fa-times"></i>
                                        </button>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>

                        <c:if test="${empty reports}">
                            <tr>
                                <td colspan="8" class="text-center py-4">
                                    <i class="fas fa-flag fa-3x text-muted mb-3"></i>
                                    <p class="text-muted">暂无举报记录</p>
                                </td>
                            </tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- 分页 -->
                <c:if test="${totalPages > 1}">
                    <nav aria-label="举报分页" class="mt-4">
                        <ul class="pagination justify-content-center">
                            <c:if test="${currentPage > 1}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=${currentPage - 1}">上一页</a>
                                </li>
                            </c:if>
                            <c:if test="${currentPage == 1}">
                                <li class="page-item disabled">
                                    <a class="page-link" href="#">上一页</a>
                                </li>
                            </c:if>

                            <c:forEach begin="1" end="${totalPages}" var="pageNum">
                                <c:choose>
                                    <c:when test="${pageNum == currentPage}">
                                        <li class="page-item active">
                                            <a class="page-link" href="#">${pageNum}</a>
                                        </li>
                                    </c:when>
                                    <c:otherwise>
                                        <li class="page-item">
                                            <a class="page-link" href="?page=${pageNum}">${pageNum}</a>
                                        </li>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>

                            <c:if test="${currentPage < totalPages}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=${currentPage + 1}">下一页</a>
                                </li>
                            </c:if>
                            <c:if test="${currentPage == totalPages}">
                                <li class="page-item disabled">
                                    <a class="page-link" href="#">下一页</a>
                                </li>
                            </c:if>
                        </ul>
                    </nav>
                </c:if>
            </div>
        </div>
    </div>
</div>

<!-- 引入脚本 -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    $(document).ready(function() {
        // 初始化工具提示
        $('[data-bs-toggle="tooltip"]').tooltip();

        // 自动关闭警告框
        setTimeout(function() {
            $('.alert').alert('close');
        }, 5000);
    });

    // 查看举报详情
    function viewReport(reportId) {
        window.location.href = '${pageContext.request.contextPath}/admin/report-detail?id=' + reportId;
    }

    // 处理举报
    function resolveReport(reportId) {
        if (confirm('确定将此举报标记为已处理吗？')) {
            updateReportStatus(reportId, 'resolved');
        }
    }

    // 驳回举报
    function rejectReport(reportId) {
        if (confirm('确定驳回此举报吗？')) {
            updateReportStatus(reportId, 'rejected');
        }
    }

    // 更新举报状态
    function updateReportStatus(reportId, status) {
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/report-manage',
            type: 'POST',
            data: {
                action: 'updateStatus',
                reportId: reportId,
                status: status
            },
            success: function(response) {
                let result = typeof response === 'string' ? JSON.parse(response) : response;
                if (result.success) {
                    alert('操作成功！');
                    location.reload();
                } else {
                    alert('操作失败：' + result.message);
                }
            },
            error: function() {
                alert('网络错误，请稍后重试');
            }
        });
    }
</script>
</body>
</html>