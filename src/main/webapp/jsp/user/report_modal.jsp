<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!-- 举报模态框 -->
<div class="modal fade" id="reportModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title">
                    <i class="fas fa-flag me-2"></i>举报此物品
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <!-- 举报类型选择 -->
                <div class="mb-4">
                    <h6 class="mb-3"><i class="fas fa-exclamation-circle me-2"></i>请选择举报类型：</h6>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeSpam" value="spam" checked>
                                <label class="form-check-label" for="typeSpam">
                                    <strong class="d-block">垃圾信息</strong>
                                    <small class="text-muted">包含广告、恶意推广等无关内容</small>
                                </label>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeFraud" value="fraud">
                                <label class="form-check-label" for="typeFraud">
                                    <strong class="d-block">欺诈信息</strong>
                                    <small class="text-muted">虚假信息、诈骗行为</small>
                                </label>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeInappropriate" value="inappropriate">
                                <label class="form-check-label" for="typeInappropriate">
                                    <strong class="d-block">不当内容</strong>
                                    <small class="text-muted">色情、暴力、违法等信息</small>
                                </label>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeDuplicate" value="duplicate">
                                <label class="form-check-label" for="typeDuplicate">
                                    <strong class="d-block">重复发布</strong>
                                    <small class="text-muted">重复发布相同内容</small>
                                </label>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeIllegal" value="illegal">
                                <label class="form-check-label" for="typeIllegal">
                                    <strong class="d-block">违法信息</strong>
                                    <small class="text-muted">违禁物品、非法交易</small>
                                </label>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="radio" name="reportType" id="typeOther" value="other">
                                <label class="form-check-label" for="typeOther">
                                    <strong class="d-block">其他问题</strong>
                                    <small class="text-muted">其他需要举报的问题</small>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 举报描述 -->
                <div class="mb-4">
                    <label for="reportDescription" class="form-label">
                        <strong><i class="fas fa-edit me-2"></i>举报描述（必填）：</strong>
                        <small class="text-muted">请详细描述举报原因，这将帮助我们更快处理</small>
                    </label>
                    <textarea class="form-control" id="reportDescription" rows="4"
                              placeholder="请详细描述举报原因，例如：该物品包含哪些违规内容..."></textarea>
                </div>

                <!-- 注意事项 -->
                <div class="alert alert-warning">
                    <h6><i class="fas fa-exclamation-triangle me-2"></i>注意事项：</h6>
                    <ul class="mb-0 small">
                        <li>请确保举报内容真实有效，恶意举报可能影响您的账号信誉</li>
                        <li>我们将在24小时内处理您的举报，并通过站内信通知处理结果</li>
                        <li>您的举报信息将被严格保密，不会向被举报方透露</li>
                        <li>多次有效举报将获得平台积分奖励</li>
                    </ul>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>取消
                </button>
                <button type="button" class="btn btn-danger" id="submitReportBtn">
                    <i class="fas fa-paper-plane me-1"></i>提交举报
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 举报成功提示模态框 -->
<div class="modal fade" id="reportSuccessModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-sm">
        <div class="modal-content">
            <div class="modal-header bg-success text-white">
                <h5 class="modal-title">
                    <i class="fas fa-check-circle me-2"></i>举报成功
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-center py-4">
                <div class="mb-3">
                    <i class="fas fa-check-circle fa-4x text-success"></i>
                </div>
                <h5>感谢您的举报</h5>
                <p class="text-muted">我们将在24小时内处理您的举报，并通过站内信通知处理结果。</p>
            </div>
            <div class="modal-footer justify-content-center">
                <button type="button" class="btn btn-success" data-bs-dismiss="modal">
                    <i class="fas fa-thumbs-up me-1"></i>确定
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 登录提示模态框 -->
<div class="modal fade" id="loginRequiredModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-sm">
        <div class="modal-content">
            <div class="modal-header bg-warning">
                <h5 class="modal-title">
                    <i class="fas fa-exclamation-triangle me-2"></i>请先登录
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-center py-4">
                <div class="mb-3">
                    <i class="fas fa-user-lock fa-4x text-warning"></i>
                </div>
                <h5>需要登录才能举报</h5>
                <p class="text-muted">请先登录您的账号以使用举报功能。</p>
            </div>
            <div class="modal-footer justify-content-center">
                <a href="${pageContext.request.contextPath}/user/login.jsp" class="btn btn-primary">
                    <i class="fas fa-sign-in-alt me-1"></i>前往登录
                </a>
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
                    <i class="fas fa-times me-1"></i>取消
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    // 全局变量，存储当前物品ID
    window.currentItemId = null;

    // 显示提示信息
    function showReportAlert(message, type) {
        // 移除旧的提示
        $('.report-alert').remove();

        const alertClass = type === 'error' ? 'alert-danger' :
            type === 'warning' ? 'alert-warning' : 'alert-info';

        const alertHtml = `
        <div class="alert report-alert ${alertClass} alert-dismissible fade show mb-3" role="alert">
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            ${message}
        </div>
    `;

        $('#reportModal .modal-body').prepend(alertHtml);

        // 5秒后自动关闭
        setTimeout(function() {
            $('.report-alert').alert('close');
        }, 5000);
    }

    // 全局函数：显示举报模态框
    window.showReportModal = function() {
        console.log('showReportModal被调用');

        // 获取itemId
        let itemId = $('#reportBtn').data('itemId') || $('#hiddenItemId').val();
        window.currentItemId = itemId;

        console.log('模态框itemId:', itemId);

        if (!itemId) {
            showReportAlert('无法获取物品信息', 'error');
            return;
        }

        // 检查登录状态
        $.ajax({
            url: '${pageContext.request.contextPath}/item/report',
            type: 'GET',
            data: { itemId: itemId },
            success: function(response) {
                console.log('登录检查响应:', response);
                try {
                    const result = typeof response === 'string' ? JSON.parse(response) : response;

                    if (result.hasReported) {
                        showReportAlert('您已经举报过此物品', 'info');
                        return;
                    }

                    // 显示举报模态框
                    $('#reportModal').modal('show');

                } catch (e) {
                    console.log('JSON解析失败，直接显示模态框');
                    $('#reportModal').modal('show');
                }
            },
            error: function(xhr, status, error) {
                console.log('登录检查失败:', error);
                // 失败时也显示模态框
                $('#reportModal').modal('show');
            }
        });
    };


    // 举报处理
    $(document).ready(function() {
        // 绑定举报提交事件
        $('#submitReportBtn').off('click').on('click', function(e) {
            e.preventDefault();
            e.stopPropagation();

            // 获取itemId
            let itemId = $('#reportBtn').data('itemId') || $('#hiddenItemId').val();
            if (!itemId) {
                const urlParams = new URLSearchParams(window.location.search);
                itemId = urlParams.get('id');
            }

            // 获取表单数据
            const reportType = $('input[name="reportType"]:checked').val();
            const description = $('#reportDescription').val().trim();

            // 简单验证：只检查是否为空
            if (!description) {
                alert('请填写举报描述');
                return false;
            }

            // 显示加载状态
            const btn = $(this);
            btn.prop('disabled', true).html('<i class="fas fa-spinner fa-spin"></i> 提交中...');

            // 发送请求
            $.ajax({
                url: '${pageContext.request.contextPath}/item/report',
                type: 'POST',
                data: {
                    itemId: itemId,
                    reportType: reportType,
                    description: description
                },
                success: function(response) {
                    let result = typeof response === 'string' ? JSON.parse(response) : response;

                    if (result.success) {
                        // 成功处理
                        $('#reportModal').modal('hide');
                        setTimeout(() => {
                            $('#reportSuccessModal').modal('show');
                            // 清空表单
                            $('#reportDescription').val('');
                            $('input[name="reportType"]').first().prop('checked', true);
                        }, 300);
                    } else {
                        alert('举报失败: ' + result.message);
                    }
                },
                error: function() {
                    alert('网络错误，请稍后重试');
                },
                complete: function() {
                    btn.prop('disabled', false).html('<i class="fas fa-paper-plane me-1"></i>提交举报');
                }
            });

            return false;
        });
    });
</script>