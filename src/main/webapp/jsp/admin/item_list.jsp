<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>物品管理 - 管理员控制台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" type="text/css" href="https://cdn.datatables.net/1.13.4/css/dataTables.bootstrap5.min.css">
    <style>
        .item-img-thumb {
            width: 60px;
            height: 60px;
            object-fit: cover;
            border-radius: 5px;
        }
        .badge-lost { background-color: #dc3545; }
        .badge-found { background-color: #28a745; }
        .badge-pending { background-color: #ffc107; color: #000; }
        .badge-claimed { background-color: #17a2b8; }
        .badge-completed { background-color: #6c757d; }
        .badge-searching { background-color: #6f42c1; }
    </style>
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>
</head>
<body class="admin-page">
<!-- 管理员头部 -->
<%@ include file="../admin_components/admin_header.jsp" %>
<!-- 侧边栏 -->
<jsp:include page="../admin_components/admin_sidebar.jsp">
    <jsp:param name="active" value="items" />
</jsp:include>

<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-box"></i> 物品管理
                    </h1>
                    <p class="page-subtitle">管理平台物品信息和状态</p>
                </div>
                <div class="title-actions">
                    <button class="btn btn-outline-secondary" onclick="exportItems()">
                        <i class="fas fa-download"></i> 导出
                    </button>
                </div>
            </div>
        </div>

        <!-- 筛选和搜索 -->
        <div class="admin-card mb-4">
            <div class="admin-card-header">
                <h5><i class="fas fa-filter me-2"></i>筛选条件</h5>
            </div>
            <div class="card-body">
                <form id="filterForm" class="row g-3">
                    <div class="col-md-2">
                        <label class="form-label">类型</label>
                        <select name="type" class="form-select" onchange="this.form.submit()">
                            <option value="">全部</option>
                            <option value="lost" ${param.type == 'lost' ? 'selected' : ''}>丢失找回</option>
                            <option value="found" ${param.type == 'found' ? 'selected' : ''}>捡到物品</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label">分类</label>
                        <select name="category" class="form-select" onchange="this.form.submit()">
                            <option value="">全部分类</option>
                            <option value="证件" ${param.category == '证件' ? 'selected' : ''}>证件</option>
                            <option value="钱包" ${param.category == '钱包' ? 'selected' : ''}>钱包</option>
                            <option value="手机" ${param.category == '手机' ? 'selected' : ''}>手机</option>
                            <option value="书籍" ${param.category == '书籍' ? 'selected' : ''}>书籍</option>
                            <option value="其他" ${param.category == '其他' ? 'selected' : ''}>其他</option>
                        </select>
                    </div>
                    <div class="col-md-2">
                        <label class="form-label">状态</label>
                        <select name="status" class="form-select" onchange="this.form.submit()">
                            <option value="">全部状态</option>
                            <option value="pending" ${param.status == 'pending' ? 'selected' : ''}>待认领</option>
                            <option value="claimed" ${param.status == 'claimed' ? 'selected' : ''}>已认领</option>
                            <option value="found" ${param.status == 'found' ? 'selected' : ''}>已找回</option>
                            <option value="searching" ${param.status == 'searching' ? 'selected' : ''}>寻找中</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">发布时间</label>
                        <select name="dateRange" class="form-select" onchange="this.form.submit()">
                            <option value="">全部时间</option>
                            <option value="today" ${param.dateRange == 'today' ? 'selected' : ''}>今日</option>
                            <option value="week" ${param.dateRange == 'week' ? 'selected' : ''}>本周</option>
                            <option value="month" ${param.dateRange == 'month' ? 'selected' : ''}>本月</option>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">搜索</label>
                        <div class="input-group">
                            <input type="text" class="form-control" name="keyword"
                                   placeholder="标题/描述/地点" value="${param.keyword}">
                            <button class="btn btn-outline-primary" type="submit">
                                <i class="fas fa-search"></i>
                            </button>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- 物品表格 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i>物品列表</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table id="itemsTable" class="table table-hover">
                        <thead>
                        <tr>
                            <th width="50">ID</th>
                            <th width="80">图片</th>
                            <th>标题</th>
                            <th>发布者</th>
                            <th>类型</th>
                            <th>分类</th>
                            <th>地点</th>
                            <th width="100">状态</th>
                            <th width="150">发布时间</th>
                            <th width="120">操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="item" items="${itemList}">
                            <tr>
                                <td>${item.itemId}</td>
                                <td>
                                    <c:if test="${not empty item.imageUrl}">
                                        <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                             class="item-img-thumb" alt="物品图片">
                                    </c:if>
                                    <c:if test="${empty item.imageUrl}">
                                        <div class="item-img-thumb bg-light d-flex align-items-center justify-content-center">
                                            <i class="fas fa-image text-muted"></i>
                                        </div>
                                    </c:if>
                                </td>
                                <td>
                                    <strong>${item.title}</strong>
                                    <br><small class="text-muted">浏览: ${item.viewCount}</small>
                                </td>
                                <td>
                                    <c:if test="${not empty item.username}">
                                        ${item.username}
                                    </c:if>
                                    <c:if test="${empty item.username}">
                                        用户已删除
                                    </c:if>
                                </td>
                                <td>
                                    <span class="badge ${item.type == 'lost' ? 'badge-lost' : 'badge-found'}">
                                            ${item.type == 'lost' ? '丢失' : '捡到'}
                                    </span>
                                </td>
                                <td>${item.category}</td>
                                <td>${item.location}</td>
                                <td>
                                    <span class="badge ${item.status == 'pending' ? 'badge-pending' :
                              item.status == 'claimed' ? 'badge-claimed' :
                              item.status == 'found' ? 'badge-found' :
                              item.status == 'searching' ? 'badge-searching' : 'badge-secondary'}">
                                            ${item.status == 'pending' ? '待认领' :
                                                    item.status == 'claimed' ? '已认领' :
                                                            item.status == 'found' ? '已找回' :
                                                                    item.status == 'searching' ? '寻找中' : '未知状态'}
                                    </span>
                                </td>
                                <td>${item.createTime}</td>
                                <td>
                                    <div class="btn-group btn-group-sm" role="group">
                                        <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                           class="btn btn-outline-info" title="查看">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <a href="${pageContext.request.contextPath}/admin/items/edit?id=${item.itemId}"
                                           class="btn btn-outline-primary" title="编辑">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <button type="button" class="btn btn-outline-danger"
                                                onclick="deleteItem(${item.itemId})" title="删除">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script type="text/javascript" charset="utf8"
        src="https://cdn.datatables.net/1.13.4/js/jquery.dataTables.min.js"></script>
<script type="text/javascript" charset="utf8"
        src="https://cdn.datatables.net/1.13.4/js/dataTables.bootstrap5.min.js"></script>

<script>
    $(document).ready(function() {
    // 初始化DataTables
    $('#itemsTable').DataTable({
        language: {
            "decimal":        "",
            "emptyTable":     "表中数据为空",
            "info":           "显示第 _START_ 至 _END_ 项结果，共 _TOTAL_ 项",
            "infoEmpty":      "显示第 0 至 0 项结果，共 0 项",
            "infoFiltered":   "(由 _MAX_ 项结果过滤)",
            "infoPostFix":    "",
            "thousands":      ",",
            "lengthMenu":     "显示 _MENU_ 项结果",
            "loadingRecords": "载入中...",
            "processing":     "处理中...",
            "search":         "搜索:",
            "zeroRecords":    "没有匹配结果",
            "paginate": {
                "first":      "首页",
                "last":       "末页",
                "next":       "下页",
                "previous":   "上页"
            }
        },
        lengthMenu: [[10, 25, 50, -1], [10, 25, 50, "全部"]],
        pageLength: 25,
        order: [[0, 'desc']], // 默认按ID降序
        columnDefs: [
            {
                targets: [1, 7, 8, 9], // 第2列(图片), 第8列(状态), 第9列(时间), 第10列(操作)
                orderable: false // 禁止排序
            }
        ]
    });

    // 添加筛选表单的提交处理
    $('#filterForm select').on('change', function() {
    $('#filterForm').submit();
});

    // 筛选表单提交
    $('#filterForm').on('submit', function(e) {
    // 这里可以添加筛选逻辑，或者直接让表单正常提交
    // 如果使用Ajax筛选，可以在这里处理
});
});

    // 删除物品函数
    function deleteItem(itemId) {
    if (!confirm('确定要删除这个物品吗？此操作将删除物品的所有评论和消息，不可恢复！')) {
    return;
}

    // 找到被点击的按钮
    const deleteBtn = event.target.closest('button');
    const originalHtml = deleteBtn.innerHTML;

    // 显示加载状态
    deleteBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i>';
    deleteBtn.disabled = true;

    $.ajax({
    url: '${pageContext.request.contextPath}/admin/items/delete',
    type: 'POST',
    data: {
    itemId: itemId,
    _csrf: '${_csrf.token}' // 如果有CSRF保护
},
    success: function(response) {
    // 恢复按钮状态
    deleteBtn.innerHTML = originalHtml;
    deleteBtn.disabled = false;

    let result;
    try {
    result = typeof response === 'string' ? JSON.parse(response) : response;
} catch (e) {
    // 如果响应不是JSON，直接显示
    showAlert('danger', response || '删除成功');
    reloadPage();
    return;
}

    if (result.success) {
    showAlert('success', result.message || '删除成功');

    // 从表格中移除该行
    const row = $(deleteBtn).closest('tr');
    const table = $('#itemsTable').DataTable();
    table.row(row).remove().draw();

    } else {
    showAlert('danger', result.message || '删除失败');
    }
},
    error: function(xhr, status, error) {
    // 恢复按钮状态
    deleteBtn.innerHTML = originalHtml;
    deleteBtn.disabled = false;

    console.error('删除请求失败:', error);
    showAlert('danger', '请求失败，请稍后重试！');
    }
});
}

    // 显示提示消息
    function showAlert(type, message) {
    // 移除旧的提示
    $('.alert-dismissible').remove();

    // 根据类型选择图标
    let iconClass;
    switch(type) {
    case 'success': iconClass = 'check-circle'; break;
    case 'danger': iconClass = 'exclamation-triangle'; break;
    case 'warning': iconClass = 'exclamation-circle'; break;
    case 'info': iconClass = 'info-circle'; break;
    default: iconClass = 'info-circle';
    }

    // 创建alert
    const alertHtml = `
            <div class="alert alert-${type} alert-dismissible fade show position-fixed top-0 start-50 translate-middle-x mt-3"
                 style="z-index: 9999; min-width: 300px;" role="alert">
                <div class="d-flex align-items-center">
                    <i class="fas fa-${iconClass} me-2"></i>
                    <span class="flex-grow-1">${message}</span>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </div>
        `;

    // 添加到页面
    $('body').append(alertHtml);

    // 3秒后自动消失
    setTimeout(() => {
        $('.alert-dismissible').alert('close');
    }, 3000);
}

    // 重新加载页面
    function reloadPage() {
    setTimeout(() => {
        window.location.reload();
    }, 1500);
    }

    function exportItems() {
        // 收集当前的筛选条件
        const params = $('#filterForm').serialize();
        // 跳转到导出URL，带上筛选参数和action参数
        window.location.href = '${pageContext.request.contextPath}/admin/items?' + params + '&action=export';
    }
</script>
</body>
</html>