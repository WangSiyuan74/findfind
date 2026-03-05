<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>举报详情 - 校园失物招领平台</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        .main-container {
            margin-left: 250px;
            padding-top: 56px;
            min-height: 100vh;
            background-color: #f8f9fa;
        }

        @media (max-width: 768px) {
            .main-container {
                margin-left: 0;
                padding-top: 0;
            }
        }

        .content {
            padding: 20px;
        }

        .detail-card {
            border-radius: 10px;
            box-shadow: 0 0.125rem 0.5rem rgba(0, 0, 0, 0.1);
        }

        .status-badge {
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.9rem;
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

        .info-row {
            border-bottom: 1px solid #eee;
            padding: 12px 0;
        }

        .info-label {
            font-weight: 600;
            color: #555;
        }

        .info-value {
            color: #333;
        }
    </style>
</head>
<body>
<!-- 管理员头部导航栏 -->
<%@ include file="../admin_components/admin_header.jsp" %>

<!-- 侧边栏 -->
<c:set var="active" value="report-manage" scope="request" />
<%@ include file="../admin_components/admin_sidebar.jsp" %>

<!-- 主内容区域 -->
<div class="main-container">
    <div class="content">
        <!-- 返回按钮 -->
        <div class="mb-4">
            <a href="${pageContext.request.contextPath}/admin/report-manage" class="btn btn-outline-secondary">
                <i class="fas fa-arrow-left me-2"></i>返回举报列表
            </a>
        </div>

        <!-- 错误消息 -->
        <c:if test="${not empty error}">
            <div class="alert alert-danger" role="alert">
                <i class="fas fa-exclamation-triangle"></i> ${error}
            </div>
        </c:if>

        <!-- 举报详情 -->
        <c:if test="${not empty report}">
            <div class="card detail-card">
                <div class="card-header bg-primary text-white">
                    <h4 class="mb-0">
                        <i class="fas fa-flag me-2"></i>举报详情 #${report.reportId}
                    </h4>
                </div>

                <div class="card-body">
                    <!-- 基本信息 -->
                    <div class="row mb-4">
                        <div class="col-md-6">
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">举报ID：</div>
                                    <div class="col-8 info-value">#${report.reportId}</div>
                                </div>
                            </div>
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">举报类型：</div>
                                    <div class="col-8 info-value">
                                        <span class="badge bg-info">${reportTypeChinese}</span>
                                    </div>
                                </div>
                            </div>
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">举报状态：</div>
                                    <div class="col-8 info-value">
                                        <span class="status-badge ${report.status == 'pending' ? 'status-pending' :
                                            report.status == 'investigating' ? 'status-investigating' :
                                            report.status == 'resolved' ? 'status-resolved' : 'status-rejected'}">
                                                ${statusChinese}
                                        </span>
                                    </div>
                                </div>
                            </div>
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">举报人：</div>
                                    <div class="col-8 info-value">
                                        <c:if test="${not empty report.reporterName}">
                                            用户：${report.reporterName} (ID: ${report.reporterId})
                                        </c:if>
                                        <c:if test="${empty report.reporterName}">
                                            用户 #${report.reporterId}
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">被举报对象：</div>
                                    <div class="col-8 info-value">
                                        <c:choose>
                                            <c:when test="${report.targetType == 'item'}">
                                                物品 #${report.targetId}
                                                <a href="${pageContext.request.contextPath}/item/detail?id=${report.targetId}"
                                                   target="_blank" class="btn btn-sm btn-outline-primary ms-2">
                                                    查看物品
                                                </a>
                                            </c:when>
                                            <c:when test="${report.targetType == 'user'}">
                                                用户 #${report.targetId}
                                                <a href="${pageContext.request.contextPath}/admin/user-detail?id=${report.targetId}"
                                                   target="_blank" class="btn btn-sm btn-outline-primary ms-2">
                                                    查看用户
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                ${report.targetType} #${report.targetId}
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">举报时间：</div>
                                    <div class="col-8 info-value">${report.createdAt}</div>
                                </div>
                            </div>
                            <div class="info-row">
                                <div class="row">
                                    <div class="col-4 info-label">最后更新：</div>
                                    <div class="col-8 info-value">${report.updatedAt}</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- 举报描述 -->
                    <div class="mb-4">
                        <h5><i class="fas fa-align-left me-2"></i>举报描述</h5>
                        <div class="card">
                            <div class="card-body">
                                <p class="card-text" style="white-space: pre-line;">${report.description}</p>
                            </div>
                        </div>
                    </div>

                    <!-- 处理操作（只有待处理或调查中的举报可以操作） -->
                    <c:if test="${report.status == 'pending' || report.status == 'investigating'}">
                        <div class="border-top pt-4 mt-4">
                            <h5><i class="fas fa-cogs me-2"></i>处理操作</h5>
                            <div class="d-flex gap-3 mt-3">
                                <button type="button" class="btn btn-success" onclick="handleReport(${report.reportId}, 'resolved')">
                                    <i class="fas fa-check me-1"></i>标记为已处理
                                </button>
                                <button type="button" class="btn btn-warning" onclick="handleReport(${report.reportId}, 'investigating')">
                                    <i class="fas fa-search me-1"></i>标记为调查中
                                </button>
                                <button type="button" class="btn btn-danger" onclick="handleReport(${report.reportId}, 'rejected')">
                                    <i class="fas fa-times me-1"></i>驳回举报
                                </button>
                            </div>
                        </div>
                    </c:if>

                    <!-- 已处理或已驳回的举报显示处理信息 -->
                    <c:if test="${report.status == 'resolved' || report.status == 'rejected'}">
                        <div class="alert ${report.status == 'resolved' ? 'alert-success' : 'alert-danger'}">
                            <h5><i class="fas fa-info-circle me-2"></i>
                                <c:choose>
                                    <c:when test="${report.status == 'resolved'}">此举报已处理</c:when>
                                    <c:when test="${report.status == 'rejected'}">此举报已被驳回</c:when>
                                </c:choose>
                            </h5>
                            <p class="mb-0">最后更新时间：${report.updatedAt}</p>
                        </div>
                    </c:if>
                </div>
            </div>
        </c:if>
    </div>
</div>

<!-- 引入脚本 -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // 处理举报
    function handleReport(reportId, status) {
        let message = '';
        let confirmMessage = '';

        switch(status) {
            case 'resolved':
                confirmMessage = '确定将此举报标记为已处理吗？';
                break;
            case 'investigating':
                confirmMessage = '确定将此举报标记为调查中吗？';
                break;
            case 'rejected':
                confirmMessage = '确定驳回此举报吗？';
                break;
        }

        if (confirm(confirmMessage)) {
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
                        // 刷新页面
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
    }

    // 初始化页面
    $(document).ready(function() {
        // 可以添加其他页面初始化代码
    });
</script>
</body>
</html>