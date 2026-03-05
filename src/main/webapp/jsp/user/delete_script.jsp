    <%@ page contentType="text/html;charset=UTF-8" language="java" %>
<script>
    // 统一的删除功能
    $(document).ready(function() {
        console.log('删除脚本加载完成');

        // 删除按钮点击事件
        $(document).on('click', '.delete-item-btn', function(e) {
            e.preventDefault();
            e.stopPropagation();

            const itemId = $(this).data('item-id');
            const itemTitle = $(this).data('item-title') || '该物品';

            console.log('点击删除，ID:', itemId, '标题:', itemTitle);

            if (itemId) {
                showDeleteConfirmModal(itemId, itemTitle);
            } else {
                showDeleteErrorModal('无法获取物品ID，请刷新页面重试');
            }
        });
    });

    // 显示删除确认模态框
    function showDeleteConfirmModal(itemId, itemTitle) {
        console.log('显示删除确认框，ID:', itemId);

        // 如果已经有模态框存在，先移除
        $('#deleteConfirmModal').remove();

        // 安全处理字符串
        const safeTitle = $('<div>').text(itemTitle).html();

        const modalHtml = `
  <div class="modal fade" id="deleteConfirmModal" tabindex="-1" aria-labelledby="deleteModalLabel">
    <div class="modal-dialog modal-dialog-centered">
      <div class="modal-content">
        <div class="modal-header bg-danger text-white">
          <h5 class="modal-title" id="deleteModalLabel">
            <i class="fas fa-exclamation-triangle me-2"></i>确认删除
          </h5>
          <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="关闭"></button>
        </div>
        <div class="modal-body">
          <div class="alert alert-warning">
            <i class="fas fa-exclamation-circle me-2"></i>
            <strong>警告：此操作不可撤销！</strong>
          </div>
          <p>您确定要删除物品 "<strong>` + safeTitle + `</strong>" 吗？</p>
              <p>删除后，以下信息将被永久移除：</p>
              <ul>
                <li>物品的所有信息</li>
                <li>物品的图片</li>
                <li>相关的评论</li>
                <li>相关的消息记录</li>
              </ul>
            </div>
            <div class="modal-footer">
              <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                <i class="fas fa-times me-1"></i> 取消
              </button>
              <button type="button" class="btn btn-danger" id="confirmDeleteBtn">
                <i class="fas fa-trash me-1"></i> 确认删除
              </button>
            </div>
          </div>
        </div>
      </div>
    `;

        $('body').append(modalHtml);

        // 为确认按钮绑定事件
        $('#deleteConfirmModal').on('click', '#confirmDeleteBtn', function() {
            console.log('用户确认删除，ID:', itemId);
            $(this).prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-1"></i>删除中...');
            performDelete(itemId);
        });

        // 显示模态框
        const deleteModal = new bootstrap.Modal(document.getElementById('deleteConfirmModal'), {
            backdrop: 'static',
            keyboard: false
        });
        deleteModal.show();
    }

    // 执行删除操作
    function performDelete(itemId) {
        console.log('执行删除操作，ID:', itemId);

        // 关闭确认模态框
        if ($('#deleteConfirmModal').length) {
            $('#deleteConfirmModal').modal('hide');
        }

        // 显示加载中
        showDeleteLoadingModal('正在删除物品...');

        // 发送删除请求（使用POST方法）
        $.ajax({
            url: '${pageContext.request.contextPath}/item/delete',
            type: 'POST',
            data: { id: itemId },
            dataType: 'json',
            success: function(response) {
                console.log('删除响应:', response);

                // 隐藏加载模态框
                hideDeleteLoadingModal();

                if (response && response.success) {
                    // 显示删除成功模态框
                    showDeleteSuccessModal('物品删除成功！', () => {
                        console.log('删除成功，即将跳转');
                        // 1秒后跳转到我的发布页面
                        setTimeout(() => {
                            window.location.href = '${pageContext.request.contextPath}/user/profile?tab=items';
                        }, 1000);
                    });
                } else {
                    const errorMsg = response ? response.message : '未知错误';
                    console.error('删除失败:', errorMsg);
                    showDeleteErrorModal('删除失败：' + errorMsg);
                }
            },
            error: function(jqXHR, status, error) {
                console.error('删除请求错误:', status, error);

                // 隐藏加载模态框
                hideDeleteLoadingModal();

                let errorMessage = '删除失败，请稍后重试！';

                if (jqXHR.status === 401) {
                    errorMessage = '请先登录';
                } else if (jqXHR.status === 403) {
                    errorMessage = '权限不足';
                } else if (jqXHR.status === 404) {
                    errorMessage = '物品不存在';
                }

                showDeleteErrorModal(errorMessage);
            }
        });
    }

    // 显示删除加载中模态框
    function showDeleteLoadingModal(message) {
        $('#deleteLoadingModal').remove();

        const loadingHtml = `
      <div class="modal" id="deleteLoadingModal" style="display: block; background-color: rgba(0,0,0,0.5);">
        <div class="modal-dialog modal-dialog-centered" style="opacity: 1;">
          <div class="modal-content">
            <div class="modal-body text-center py-4">
              <div class="mb-3">
                <i class="fas fa-spinner fa-spin fa-3x text-primary"></i>
              </div>
              <h4 class="mb-0">${message || '处理中...'}</h4>
            </div>
          </div>
        </div>
      </div>
    `;window

        $('body').append(loadingHtml);

        // 防止背景滚动
        $('body').css('overflow', 'hidden');
    }

    // 隐藏删除加载模态框
    function hideDeleteLoadingModal() {
        $('#deleteLoadingModal').remove();
        $('body').css('overflow', 'auto');
    }

    // 显示删除成功模态框（避免与其他showSuccessModal冲突）
    function showDeleteSuccessModal(message, callback) {
        console.log('显示删除成功框，消息:', message);

        $('#deleteSuccessModal').remove();

        // 确保消息正确
        const displayMessage = message.includes('删除成功') ? message : '物品删除成功！';

        const successHtml = `
      <div class="modal fade" id="deleteSuccessModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
          <div class="modal-content">
            <div class="modal-body text-center py-4">
              <div class="mb-3">
                <i class="fas fa-check-circle fa-4x text-success"></i>
              </div>
              <h4 class="mb-3">${displayMessage}</h4>
              <div class="mt-4">
                <button type="button" class="btn btn-success" id="deleteSuccessOkBtn">
                  <i class="fas fa-check me-1"></i> 确定
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;

        $('body').append(successHtml);

        // 为确定按钮绑定事件
        $('#deleteSuccessOkBtn').on('click', function() {
            console.log('点击删除成功确定按钮');
            $('#deleteSuccessModal').modal('hide');
        });

        // 使用Bootstrap模态框
        const successModal = new bootstrap.Modal(document.getElementById('deleteSuccessModal'));

        // 监听模态框隐藏事件
        $('#deleteSuccessModal').on('hidden.bs.modal', function() {
            console.log('删除成功模态框关闭');
            $(this).remove();
            if (typeof callback === 'function') {
                setTimeout(callback, 100);
            }
        });

        successModal.show();
    }

    // 显示删除错误模态框（避免与其他showErrorModal冲突）
    function showDeleteErrorModal(message) {
        console.log('显示删除错误框，消息:', message);

        $('#deleteErrorModal').remove();

        // 安全处理消息
        const safeMessage = $('<div>').text(message).html();

        const errorHtml = `
      <div class="modal fade" id="deleteErrorModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
          <div class="modal-content">
            <div class="modal-body text-center py-4">
              <div class="mb-3">
                <i class="fas fa-exclamation-circle fa-4x text-danger"></i>
              </div>
              <h4 class="mb-3">${safeMessage}</h4>
              <div class="mt-4">
                <button type="button" class="btn btn-danger" id="deleteErrorCloseBtn">
                  <i class="fas fa-times me-1"></i> 关闭
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;

        $('body').append(errorHtml);

        // 为关闭按钮绑定事件
        $('#deleteErrorCloseBtn').on('click', function() {
            $('#deleteErrorModal').modal('hide');
        });

        const errorModal = new bootstrap.Modal(document.getElementById('deleteErrorModal'));
        errorModal.show();
    }

    // 调试函数：检查当前页面中的函数定义
    function debugDeleteFunctions() {
        console.log('=== 删除相关函数检查 ===');
        console.log('showDeleteConfirmModal:', typeof showDeleteConfirmModal);
        console.log('showDeleteSuccessModal:', typeof showDeleteSuccessModal);
        console.log('showDeleteErrorModal:', typeof showDeleteErrorModal);
        console.log('如果有其他同名函数冲突，可能需要重命名');
    }

    // 页面加载完成后执行调试
    $(document).ready(function() {
        setTimeout(debugDeleteFunctions, 1000);
    });
</script>