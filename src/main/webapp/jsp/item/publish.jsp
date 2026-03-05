<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>发布物品 - 校园失物招领平台</title>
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

        .publish-container {
            max-width: 800px;
            margin: 30px auto;
            padding: 40px;
            background-color: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0,0,0,0.08);
        }

        .form-icon {
            font-size: 4rem;
            color: #2575fc;
            margin-bottom: 20px;
        }

        .preview-img {
            max-width: 200px;
            max-height: 200px;
            margin-top: 10px;
            border-radius: 8px;
            border: 2px dashed #ddd;
            padding: 5px;
        }

        .required::after {
            content: " *";
            color: red;
        }

        /* 返回按钮区域 */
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

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        /* 新增：统一表单元素样式 */
        .form-label {
            display: flex;
            align-items: center;
            margin-bottom: 8px;
            font-weight: 500;
            color: #2c3e50;
            min-height: 24px; /* 确保标签高度一致 */
        }

        .form-label i {
            margin-right: 6px;
            font-size: 1rem;
            width: 20px; /* 固定图标宽度 */
            text-align: center;
        }

        .form-control, .form-select {
            height: 45px; /* 统一输入框高度 */
            padding: 10px 12px;
            border-radius: 8px;
            border: 1px solid #dee2e6;
        }

        .form-control:focus, .form-select:focus {
            border-color: #2575fc;
            box-shadow: 0 0 0 0.25rem rgba(37, 117, 252, 0.25);
        }

        .form-text {
            margin-top: 5px;
            font-size: 0.875rem;
            color: #6c757d;
            min-height: 20px; /* 确保帮助文本高度一致 */
        }

        /* 统一行内元素对齐 */
        .row.mb-3 {
            align-items: flex-start; /* 确保行内元素顶部对齐 */
        }

        .row.mb-3 > div {
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
        }

        /* 统一按钮对齐 */
        .publish-container .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 45px; /* 统一按钮高度 */
            padding: 10px 20px;
        }

        .publish-container .btn i {
            font-size: 1rem;
            margin-right: 6px;
        }

        /* 确保日期输入框与其他输入框对齐 */
        #dateInput {
            height: 45px;
            padding: 10px 12px;
        }

        /* 响应式调整 */
        @media (max-width: 768px) {
            .publish-container {
                padding: 20px;
                margin: 15px auto;
            }

            .row.mb-3 > div {
                margin-bottom: 15px;
            }
        }

    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "publish");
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

<div class="container">
    <div class="publish-container">
        <div class="text-center mb-4">
            <div class="form-icon">
                <i class="fas fa-plus-circle"></i>
            </div>
            <h2>发布物品信息</h2>
            <p class="text-muted">请详细填写物品信息，以便更快找到失主或物品</p>
        </div>

        <!-- 显示错误或成功消息 -->
        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-circle me-2"></i>
            <%= request.getAttribute("error") %>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/item/publish" method="post" enctype="multipart/form-data" id="publishForm">
            <!-- 物品基本信息 -->
            <div class="row mb-3">
                <div class="col-md-6">
                    <label for="title" class="form-label required">
                        <i class="fas fa-heading"></i> 物品标题
                    </label>
                    <input type="text" class="form-control" id="title" name="title"
                           placeholder="例如：在图书馆丢失的黑色钱包" required maxlength="100">
                    <div class="form-text">请简要描述物品特征</div>
                </div>

                <div class="col-md-6">
                    <label for="type" class="form-label required">
                        <i class="fas fa-question-circle"></i> 类型
                    </label>
                    <select class="form-select" id="type" name="type" required>
                        <option value="lost">丢失物品</option>
                        <option value="found">捡到物品</option>
                    </select>
                </div>
            </div>

            <!-- 日期和地点 -->
            <div class="row mb-3">
                <div class="col-md-4">
                    <label for="category" class="form-label">
                        <i class="fas fa-tag"></i> 物品分类
                    </label>
                    <select class="form-select" id="category" name="category">
                        <option value="证件">证件</option>
                        <option value="钱包">钱包</option>
                        <option value="手机">手机</option>
                        <option value="钥匙">钥匙</option>
                        <option value="书籍">书籍</option>
                        <option value="衣物">衣物</option>
                        <option value="文具">文具</option>
                        <option value="电子产品">电子产品</option>
                        <option value="其他" selected>其他</option>
                    </select>
                </div>

                <div class="col-md-4">
                    <label for="location" class="form-label required">
                        <i class="fas fa-map-marker-alt"></i> 地点
                    </label>
                    <input type="text" class="form-control" id="location" name="location"
                           placeholder="例如：图书馆三楼" required>
                </div>

                <div class="col-md-4">
                    <label id="dateLabel" class="form-label">
                        <i class="far fa-calendar-alt"></i> 时间
                    </label>
                    <input type="date" class="form-control" id="dateInput" name="lost_date">
                    <div class="form-text" id="dateHelp">选择物品丢失/捡到的时间</div>
                </div>
            </div>

            <!-- 图片上传 -->
            <div class="mb-3">
                <label for="image" class="form-label">
                    <i class="fas fa-image"></i> 物品图片
                </label>
                <input type="file" class="form-control" id="image" name="image" accept="image/*">
                <div class="form-text">支持JPG、PNG格式，大小不超过10MB</div>

                <!-- 图片预览 -->
                <div id="imagePreview" class="mt-2" style="display: none;">
                    <img id="preview" class="preview-img" src="" alt="图片预览">
                    <button type="button" class="btn btn-sm btn-danger mt-2" onclick="removeImage()">
                        <i class="fas fa-trash"></i> 移除图片
                    </button>
                </div>
            </div>

            <!-- 详细描述 -->
            <div class="mb-4">
                <label for="description" class="form-label required">
                    <i class="fas fa-align-left"></i> 详细描述
                </label>
                <textarea class="form-control" id="description" name="description"
                          rows="6" placeholder="请详细描述物品特征、品牌、颜色、包含的物品等..." required></textarea>
                <div class="form-text">详细描述有助于更快找到失主或物品</div>
            </div>

            <!-- 发布按钮 -->
            <div class="d-grid gap-2 d-md-flex justify-content-md-end mt-4">
                <a href="${pageContext.request.contextPath}/item/list" class="btn btn-secondary me-md-2 d-flex align-items-center justify-content-center">
                    <i class="fas fa-times me-1"></i> 取消
                </a>
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-paper-plane"></i> 发布物品
                </button>
            </div>
        </form>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    $(document).ready(function() {
        // 根据类型切换日期标签
        $('#type').change(function() {
            const type = $(this).val();
            if (type === 'lost') {
                $('#dateLabel').html('<i class="far fa-calendar-alt"></i> 丢失时间');
                $('#dateHelp').text('选择物品丢失的时间');
                $('#dateInput').attr('name', 'lost_date');
            } else {
                $('#dateLabel').html('<i class="far fa-calendar-alt"></i> 捡到时间');
                $('#dateHelp').text('选择物品捡到的时间');
                $('#dateInput').attr('name', 'found_date');
            }
        });

        // 设置默认日期为今天
        const today = new Date().toISOString().split('T')[0];
        $('#dateInput').val(today);

        // 图片预览
        $('#image').change(function() {
            const file = this.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    $('#preview').attr('src', e.target.result);
                    $('#imagePreview').show();
                }
                reader.readAsDataURL(file);
            }
        });
    });

    function removeImage() {
        $('#image').val('');
        $('#preview').attr('src', '');
        $('#imagePreview').hide();
    }

    // 表单验证
    document.getElementById('publishForm').addEventListener('submit', function(event) {
        const title = document.getElementById('title').value.trim();
        const location = document.getElementById('location').value.trim();
        const description = document.getElementById('description').value.trim();

        if (!title || !location || !description) {
            alert('请填写所有必填项（标有*的字段）');
            event.preventDefault();
            return false;
        }

        return true;
    });
</script>
</body>
</html>