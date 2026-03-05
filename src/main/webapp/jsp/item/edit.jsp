<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑物品 - 校园失物招领平台</title>

    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome 图标 -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <c:choose>
        <c:when test="${isAdminEdit}">
            <!-- 管理员模式：引入管理员统一样式 -->
            <jsp:include page="/jsp/admin_components/admin_styles.jsp"/>
        </c:when>
        <c:otherwise>
            <!-- 用户端模式：引入公共样式 -->
            <%@ include file="/jsp/common/common-styles.jsp" %>
        </c:otherwise>
    </c:choose>

    <style>
        body {
            padding-top: 70px;
            background-color: #f8f9fa;
        }

        .edit-container {
            max-width: 800px;
            margin: 30px auto;
            padding: 0 15px;
        }

        .required::after {
            content: " *";
            color: red;
        }

        .date-input {
            max-width: 300px;
        }

        .back-button-container {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            padding: 15px 0;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-weight: 500;
        }

        .admin-edit-header {
            background: linear-gradient(135deg, #dc3545 0%, #b02a37 100%) !important;
        }

        .admin-badge {
            background-color: #dc3545;
            color: white;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 0.8em;
            margin-left: 10px;
        }

        /* 确保卡片样式一致 */
        .card {
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.08);
            border: none;
        }

        .card-header {
            border-radius: 12px 12px 0 0 !important;
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%) !important;
            color: white !important;
            padding: 15px 20px;
        }
    </style>
</head>
<body class="${isAdminEdit ? 'admin-page' : ''}">
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "edit");
    request.setAttribute("showScrollEffect", false);
%>

<c:choose>
<c:when test="${isAdminEdit}">
<!-- 管理员模式：使用管理员头部和侧边栏 -->
<jsp:include page="/jsp/admin_components/admin_header.jsp"/>
<jsp:include page="/jsp/admin_components/admin_sidebar.jsp">
    <jsp:param name="active" value="items"/>
</jsp:include>

<!-- 管理员主容器 -->
<div class="admin-wrapper">
    <div class="admin-main-content">
        </c:when>
        <c:otherwise>
            <!-- 普通用户模式：使用公共头部 -->
            <%@ include file="/jsp/common/common-header.jsp" %>
        </c:otherwise>
        </c:choose>

        <!-- 返回按钮区域 -->
        <div class="container-fluid py-3">
            <div class="container">
                <div class="back-button-container">
                    <c:choose>
                        <c:when test="${isAdminEdit}">
                            <a href="${pageContext.request.contextPath}/admin/items" class="btn btn-outline-secondary">
                                <i class="fas fa-arrow-left me-2"></i> 返回物品管理
                            </a>
                        </c:when>
                        <c:otherwise>
                            <a href="javascript:history.back()" class="btn btn-outline-secondary">
                                <i class="fas fa-arrow-left me-2"></i> 返回上一页
                            </a>
                            <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}" class="btn btn-outline-primary ms-2">
                                <i class="fas fa-info-circle me-2"></i> 详情页
                            </a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <div class="edit-container">
            <div class="card">
                <c:choose>
                    <c:when test="${isAdminEdit}">
                        <div class="card-header admin-edit-header text-white">
                            <h3 class="mb-0">
                                <i class="fas fa-user-shield"></i> 编辑物品信息
                                <span class="admin-badge">管理员模式</span>
                            </h3>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="card-header">
                            <h3 class="mb-0"><i class="fas fa-edit"></i> 编辑物品信息</h3>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="card-body">
                    <!-- 错误消息 -->
                    <c:if test="${not empty error}">
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fas fa-exclamation-triangle"></i> ${error}
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                    </c:if>

                    <!-- 成功消息 -->
                    <c:if test="${not empty success}">
                        <div class="alert alert-success alert-dismissible fade show" role="alert">
                            <i class="fas fa-check-circle"></i> ${success}
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                    </c:if>

                    <c:if test="${not empty item}">
                    <!-- 动态设置表单action -->
                    <c:choose>
                    <c:when test="${isAdminEdit}">
                    <form action="${pageContext.request.contextPath}/admin/items/edit" method="post" id="editForm">
                        </c:when>
                        <c:otherwise>
                        <form action="${pageContext.request.contextPath}/item/edit" method="post" id="editForm">
                            </c:otherwise>
                            </c:choose>

                            <!-- 关键修复：确保itemId字段名正确 -->
                            <input type="hidden" name="itemId" value="${item.itemId}">

                            <!-- 管理员编辑需要type字段 -->
                            <input type="hidden" name="type" value="${item.type}">

                            <!-- 物品标题 -->
                            <div class="mb-3">
                                <label for="title" class="form-label required">物品标题</label>
                                <input type="text" class="form-control" id="title" name="title"
                                       value="${item.title}" required maxlength="100">
                                <div class="form-text">请输入物品的简短描述，最多100个字符</div>
                            </div>

                            <!-- 物品分类 -->
                            <div class="mb-3">
                                <label for="category" class="form-label required">物品分类</label>
                                <select class="form-select" id="category" name="category" required>
                                    <option value="证件" ${item.category == '证件' ? 'selected' : ''}>证件</option>
                                    <option value="钱包" ${item.category == '钱包' ? 'selected' : ''}>钱包</option>
                                    <option value="手机" ${item.category == '手机' ? 'selected' : ''}>手机</option>
                                    <option value="书籍" ${item.category == '书籍' ? 'selected' : ''}>书籍</option>
                                    <option value="其他" ${item.category == '其他' ? 'selected' : ''}>其他</option>
                                </select>
                            </div>

                            <!-- 地点 -->
                            <div class="mb-3">
                                <label for="location" class="form-label required">地点</label>
                                <input type="text" class="form-control" id="location" name="location"
                                       value="${item.location}" required maxlength="100">
                                <div class="form-text">例如：图书馆三楼、教学楼A座等</div>
                            </div>

                            <!-- 日期信息（根据类型动态显示） -->
                            <div class="mb-3">
                                <c:if test="${item.type == 'lost'}">
                                    <div id="lostDateDiv">
                                        <label for="lostDate" class="form-label">丢失时间</label>
                                        <input type="datetime-local" class="form-control date-input" id="lostDate" name="lostDate"
                                               value="<fmt:formatDate value='${item.lostDate}' pattern='yyyy-MM-dd\'T\'HH:mm' />">
                                    </div>
                                </c:if>
                                <c:if test="${item.type == 'found'}">
                                    <div id="foundDateDiv">
                                        <label for="foundDate" class="form-label">捡到时间</label>
                                        <input type="datetime-local" class="form-control date-input" id="foundDate" name="foundDate"
                                               value="<fmt:formatDate value='${item.foundDate}' pattern='yyyy-MM-dd\'T\'HH:mm' />">
                                    </div>
                                </c:if>
                            </div>

                            <!-- 详细描述 -->
                            <div class="mb-3">
                                <label for="description" class="form-label required">详细描述</label>
                                <textarea class="form-control" id="description" name="description"
                                          rows="6" required maxlength="1000">${item.description}</textarea>
                                <div class="form-text">请详细描述物品的特征、颜色、品牌等信息，最多1000个字符</div>
                            </div>

                            <!-- 物品状态 -->
                            <div class="mb-3">
                                <label for="status" class="form-label required">物品状态</label>
                                <select class="form-select" id="status" name="status" required>
                                    <option value="pending" ${item.status == 'pending' ? 'selected' : ''}>待认领</option>
                                    <option value="claimed" ${item.status == 'claimed' ? 'selected' : ''}>已认领</option>
                                    <option value="found" ${item.status == 'found' ? 'selected' : ''}>已找回</option>
                                    <option value="searching" ${item.status == 'searching' ? 'selected' : ''}>寻找中</option>
                                </select>
                                <div class="form-text">选择物品当前的状态</div>
                            </div>

                            <!-- 当前图片预览 -->
                            <div class="mb-3">
                                <label class="form-label">当前图片</label>
                                <c:choose>
                                    <c:when test="${not empty item.imageUrl}">
                                        <div class="mb-2">
                                            <img src="${pageContext.request.contextPath}/${item.imageUrl}"
                                                 alt="物品图片" class="img-thumbnail" style="max-height: 200px;">
                                        </div>
                                        <div class="form-text">
                                            <c:choose>
                                                <c:when test="${isAdminEdit}">
                                                    管理员无法修改图片，如需更换图片请联系物品发布者
                                                </c:when>
                                                <c:otherwise>
                                                    如需更换图片，请使用新的发布功能并上传新图片
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="alert alert-info">
                                            <i class="fas fa-info-circle"></i> 当前没有上传图片
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- 按钮容器 -->
                            <div class="button-container d-flex justify-content-between mt-4">
                                <div>
                                    <c:choose>
                                        <c:when test="${isAdminEdit}">
                                            <a href="${pageContext.request.contextPath}/admin/items"
                                               class="btn btn-secondary">
                                                <i class="fas fa-times me-1"></i> 取消
                                            </a>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="${pageContext.request.contextPath}/item/detail?id=${item.itemId}"
                                               class="btn btn-secondary">
                                                <i class="fas fa-times me-1"></i> 取消
                                            </a>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div>
                                    <button type="submit" class="btn btn-primary" id="submitBtn">
                                        <i class="fas fa-save me-1"></i> 保存修改
                                    </button>
                                </div>
                            </div>
                        </form>
                        </c:if>
                </div>
            </div>
        </div>

        <c:if test="${isAdminEdit}">
    </div> <!-- 结束 admin-main-content -->
</div> <!-- 结束 admin-wrapper -->
</c:if>

<!-- 页脚 - 只在普通用户模式下显示 -->
<c:if test="${not isAdminEdit}">
    <%@ include file="/jsp/common/common-footer.jsp" %>
</c:if>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    $(document).ready(function() {
        // 表单提交处理
        $('#editForm').on('submit', function(e) {
            e.preventDefault();

            // 验证表单
            const title = $('#title').val().trim();
            const location = $('#location').val().trim();
            const description = $('#description').val().trim();
            const status = $('#status').val();

            if (!title || !location || !description || !status) {
                alert('请填写所有必填字段（标有*的字段）');
                return;
            }

            // 获取表单数据
            const formData = $(this).serialize();
            const submitBtn = $('#submitBtn');
            const originalText = submitBtn.html();

            // 显示加载状态
            submitBtn.html('<i class="fas fa-spinner fa-spin me-1"></i> 保存中...');
            submitBtn.prop('disabled', true);

            // 发送AJAX请求
            $.ajax({
                url: $(this).attr('action'),
                type: 'POST',
                data: formData,
                dataType: 'json',
                success: function(response) {
                    // 恢复按钮状态
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);

                    if (response.success) {
                        alert(response.message || '保存成功');

                        // 如果是管理员编辑，重定向到物品管理页面
                        if (response.redirect) {
                            window.location.href = response.redirect;
                        } else if (${isAdminEdit}) {
                            window.location.href = '${pageContext.request.contextPath}/admin/items';
                        } else {
                            window.location.href = '${pageContext.request.contextPath}/item/detail?id=${item.itemId}';
                        }
                    } else {
                        alert('保存失败：' + response.message);
                    }
                },
                error: function(xhr, status, error) {
                    // 恢复按钮状态
                    submitBtn.html(originalText);
                    submitBtn.prop('disabled', false);

                    console.error('提交错误:', error);
                    alert('提交失败，请检查网络连接或稍后重试');
                }
            });
        });

        // 表单验证
        $('#editForm input, #editForm textarea, #editForm select').on('change', function() {
            validateForm();
        });

        function validateForm() {
            const title = $('#title').val().trim();
            const location = $('#location').val().trim();
            const description = $('#description').val().trim();
            const status = $('#status').val();

            const isValid = title && location && description && status;
            $('#submitBtn').prop('disabled', !isValid);

            return isValid;
        }

        // 初始验证
        validateForm();
    });
</script>
</body>
</html>