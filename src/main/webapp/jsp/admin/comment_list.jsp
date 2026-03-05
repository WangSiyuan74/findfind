<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>评论管理 - 管理员控制台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" type="text/css" href="https://cdn.datatables.net/1.13.4/css/dataTables.bootstrap5.min.css">
    <style>
        .comment-content {
            max-width: 300px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        /* 模态框样式 */
        .modal-content {
            border-radius: 10px;
            border: none;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        }
        .comment-detail {
            background-color: #f8f9fa;
            border-radius: 5px;
            padding: 15px;
            margin: 10px 0;
        }
        .comment-detail p {
            margin-bottom: 5px;
        }
        .badge-status {
            padding: 5px 10px;
            border-radius: 15px;
            font-size: 12px;
        }
    </style>
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>
</head>
<body class="admin-page">
<%@ include file="../admin_components/admin_header.jsp" %>
<jsp:include page="../admin_components/admin_sidebar.jsp">
    <jsp:param name="active" value="comments" />
</jsp:include>

<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-comments"></i> 评论管理
                    </h1>
                    <p class="page-subtitle">管理系统用户评论内容</p>
                </div>
            </div>
        </div>

        <!-- 评论表格 -->
        <div class="admin-card">
            <div class="admin-card-header">
                <h5><i class="fas fa-list me-2"></i>评论列表</h5>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table id="commentsTable" class="table table-hover">
                        <thead>
                        <tr>
                            <th width="50">ID</th>
                            <th>评论内容</th>
                            <th>评论者</th>
                            <th>物品标题</th>
                            <th width="150">评论时间</th>
                            <th width="100">操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="comment" items="${commentList}">
                            <tr>
                                <td>${comment.commentId}</td>
                                <td>
                                    <div class="comment-content" title="${comment.content}">
                                            ${comment.content}
                                    </div>
                                </td>
                                <td>${comment.username}</td>
                                <td>
                                    <c:if test="${not empty comment.itemTitle}">
                                        <a href="${pageContext.request.contextPath}/item/detail?id=${comment.itemId}"
                                           target="_blank">${comment.itemTitle}</a>
                                    </c:if>
                                    <c:if test="${empty comment.itemTitle}">
                                        物品已删除
                                    </c:if>
                                </td>
                                <td>${comment.createTime}</td>
                                <td>
                                    <div class="btn-group btn-group-sm" role="group">
                                        <button type="button" class="btn btn-outline-info"
                                                onclick="viewComment(${comment.commentId})" title="查看">
                                            <i class="fas fa-eye"></i>
                                        </button>
                                        <button type="button" class="btn btn-outline-danger"
                                                onclick="deleteComment(${comment.commentId})" title="删除">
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

<!-- 评论详情模态框 -->
<div class="modal fade" id="commentModal" tabindex="-1" aria-labelledby="commentModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="commentModalLabel">
                    <i class="fas fa-comment-dots"></i> 评论详情
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="关闭"></button>
            </div>
            <div class="modal-body">
                <div class="row">
                    <div class="col-md-6">
                        <div class="comment-detail">
                            <h6><i class="fas fa-id-badge"></i> 基本信息</h6>
                            <p><strong>评论ID：</strong> <span id="modalCommentId"></span></p>
                            <p><strong>物品ID：</strong> <span id="modalItemId"></span></p>
                            <p><strong>用户ID：</strong> <span id="modalUserId"></span></p>
                            <p><strong>创建时间：</strong> <span id="modalCreateTime"></span></p>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="comment-detail">
                            <h6><i class="fas fa-user"></i> 用户信息</h6>
                            <p><strong>用户名：</strong> <span id="modalUsername"></span></p>
                            <p><strong>物品标题：</strong> <span id="modalItemTitle"></span></p>
                        </div>
                    </div>
                </div>
                <div class="comment-detail mt-3">
                    <h6><i class="fas fa-align-left"></i> 评论内容</h6>
                    <div id="modalContent" class="border p-3 rounded bg-white" style="min-height: 100px;">
                        <!-- 评论内容会显示在这里 -->
                    </div>
                </div>

                <!-- 如果有关联的回复 -->
                <div class="comment-detail mt-3" id="repliesSection" style="display: none;">
                    <h6><i class="fas fa-reply"></i> 关联回复</h6>
                    <div id="repliesList" class="border p-3 rounded bg-white">
                        <!-- 回复列表会显示在这里 -->
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times"></i> 关闭
                </button>
                <button type="button" class="btn btn-danger" onclick="deleteCurrentComment()">
                    <i class="fas fa-trash"></i> 删除此评论
                </button>
                <button type="button" class="btn btn-primary" onclick="goToItemDetail()">
                    <i class="fas fa-external-link-alt"></i> 前往物品详情
                </button>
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
        $('#commentsTable').DataTable({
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
                },
                "aria": {
                    "sortAscending":  ": 升序排列",
                    "sortDescending": ": 降序排列"
                }
            },
            lengthMenu: [[10, 25, 50, -1], [10, 25, 50, "全部"]],
            pageLength: 25
        });
    });

    // 当前选中的评论ID
    let currentCommentId = null;
    let currentItemId = null;

    // 查看评论详情
    function viewComment(commentId) {
        currentCommentId = commentId;

        // 显示加载中
        $('#modalContent').html('<div class="text-center py-3"><i class="fas fa-spinner fa-spin"></i> 加载中...</div>');

        // 通过AJAX获取评论详情
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/comments',
            type: 'GET',
            data: {
                action: 'view',
                commentId: commentId
            },
            success: function(response) {
                if (response.success) {
                    // 填充模态框数据
                    fillCommentModal(response.data);

                    // 显示模态框
                    const commentModal = new bootstrap.Modal(document.getElementById('commentModal'));
                    commentModal.show();
                } else {
                    alert('获取评论详情失败：' + response.message);
                }
            },
            error: function() {
                alert('请求失败，请稍后重试！');
            }
        });
    }

    // 填充评论详情到模态框
    function fillCommentModal(comment) {
        $('#modalCommentId').text(comment.commentId);
        $('#modalItemId').text(comment.itemId);
        $('#modalUserId').text(comment.userId);
        $('#modalCreateTime').text(comment.createTime);
        $('#modalUsername').text(comment.username || '未知用户');
        $('#modalItemTitle').html(comment.itemTitle ?
            '<a href="${pageContext.request.contextPath}/item/detail?id=' + comment.itemId + '" target="_blank">' + comment.itemTitle + '</a>' :
            '<span class="text-muted">物品已删除</span>');

        // 处理评论内容，支持换行
        const content = comment.content || '无内容';
        $('#modalContent').html(content.replace(/\n/g, '<br>'));

        // 保存当前物品ID用于跳转
        currentItemId = comment.itemId;

    }

    // 删除当前显示的评论
    function deleteCurrentComment() {
        if (confirm('确定要删除这条评论吗？此操作不可恢复！')) {
            deleteComment(currentCommentId);
            // 关闭模态框
            bootstrap.Modal.getInstance(document.getElementById('commentModal')).hide();
        }
    }

    // 跳转到物品详情页
    function goToItemDetail() {
        if (currentItemId) {
            window.open('${pageContext.request.contextPath}/item/detail?id=' + currentItemId, '_blank');
        } else {
            alert('无法找到物品信息');
        }
    }

    // 删除评论函数
    function deleteComment(commentId) {
        console.log('开始删除评论，ID:', commentId);  // 添加调试信息

        if (confirm('确定要删除这条评论吗？此操作不可恢复！')) {
            $.ajax({
                url: '${pageContext.request.contextPath}/admin/comments',
                type: 'POST',
                data: {
                    action: 'delete',  // 添加action参数
                    commentId: commentId
                },
                success: function(response) {
                    console.log('响应内容:', response);  // 调试

                    // 处理响应，可能是字符串也可能是对象
                    var result = response;
                    if (typeof response === 'string') {
                        try {
                            result = JSON.parse(response);
                        } catch (e) {
                            console.error('JSON解析错误:', e);
                            alert('服务器返回了无效的响应格式');
                            return;
                        }
                    }

                    if (result && result.success) {
                        alert('删除成功！');
                        location.reload();
                    } else {
                        var errorMsg = result && result.message ? result.message : '未知错误';
                        alert('删除失败：' + errorMsg);
                    }
                },
                error: function(xhr, status, error) {
                    console.error('AJAX错误:', status, error);
                    console.error('响应状态码:', xhr.status);
                    console.error('响应内容:', xhr.responseText);
                    alert('请求失败，请稍后重试！');
                }
            });
        }
    }
</script>
</body>
</html>