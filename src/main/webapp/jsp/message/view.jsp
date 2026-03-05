<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>消息详情 - 校园失物招领平台</title>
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

        .message-detail-container {
            max-width: 900px;
            margin: 30px auto;
            padding: 40px;
            background-color: white;
            border-radius: 12px;
            box-shadow: 0 8px 30px rgba(0,0,0,0.08);
        }

        .message-header {
            border-bottom: 2px solid #f0f0f0;
            padding-bottom: 20px;
            margin-bottom: 30px;
        }

        .message-body {
            padding: 20px 0;
            line-height: 1.8;
        }

        .message-footer {
            border-top: 2px solid #f0f0f0;
            padding-top: 20px;
            margin-top: 30px;
        }

        .badge-unread {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            color: white;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.85rem;
        }

        .badge-read {
            background: linear-gradient(135deg, #28a745 0%, #218838 100%);
            color: white;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.85rem;
        }

        .card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            margin-bottom: 20px;
        }

        .card-header {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            border-bottom: 1px solid rgba(0,0,0,0.1);
            font-weight: 600;
            border-radius: 12px 12px 0 0 !important;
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
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(37, 117, 252, 0.3);
        }

        .btn-danger {
            background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 500;
        }

        .btn-danger:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(220, 53, 69, 0.3);
        }

        .btn-secondary {
            background: linear-gradient(135deg, #6c757d 0%, #545b62 100%);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 500;
        }

        .message-content {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            border-left: 4px solid #2575fc;
            white-space: pre-line;
            line-height: 1.6;
        }

        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            object-fit: cover;
        }

        @media (max-width: 768px) {
            .message-detail-container {
                padding: 20px;
                margin: 15px auto;
            }

            .btn {
                width: 100%;
                margin-bottom: 10px;
            }

            .d-flex.justify-content-between {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "messages");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 返回按钮区域 -->
<div class="container-fluid py-3">
    <div class="container">
        <div class="back-button-container">
            <a href="${pageContext.request.contextPath}/messages/inbox" class="btn btn-outline-primary">
                <i class="fas fa-arrow-left me-2"></i> 消息列表
            </a>
        </div>
    </div>
</div>

<div class="container">
    <div class="message-detail-container">
        <!-- 错误信息显示 -->
        <c:if test="${not empty error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle"></i> ${error}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </c:if>

        <!-- 消息详情 -->
        <c:if test="${not empty message}">
            <!-- 消息头部 -->
            <div class="message-header">
                <div class="d-flex justify-content-between align-items-start">
                    <div>
                        <h1 class="mb-3">${message.title}</h1>
                        <div class="d-flex align-items-center">
                            <span class="badge
                                <c:choose>
                                    <c:when test="${message.isRead == 0}">
                                        badge-unread
                                    </c:when>
                                    <c:otherwise>
                                        badge-read
                                    </c:otherwise>
                                </c:choose> me-3">
                                <c:choose>
                                    <c:when test="${message.isRead == 0}">
                                        未读
                                    </c:when>
                                    <c:otherwise>
                                        已读
                                    </c:otherwise>
                                </c:choose>
                            </span>
                            <span class="text-muted">
                                <i class="far fa-clock me-1"></i>
                                <fmt:formatDate value="${message.createTime}" pattern="yyyy-MM-dd HH:mm:ss" />
                            </span>
                        </div>
                    </div>
                    <div class="text-end">
                        <small class="text-muted d-block">消息ID: ${message.messageId}</small>
                    </div>
                </div>
            </div>

            <!-- 发件人和收件人信息 -->
            <div class="row mb-4">
                <div class="col-md-6 mb-3">
                    <div class="card h-100">
                        <div class="card-header">
                            <h5 class="mb-0"><i class="fas fa-user me-2"></i>发件人</h5>
                        </div>
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <img src="${pageContext.request.contextPath}/uploads/avatars/
                                     <c:choose>
                                         <c:when test="${not empty message.fromUserAvatar and message.fromUserAvatar != ''}">
                                             ${message.fromUserAvatar}
                                         </c:when>
                                         <c:otherwise>
                                             1.png
                                         </c:otherwise>
                                     </c:choose>"
                                     class="user-avatar me-3"
                                     alt="${message.fromUserName}"
                                     onerror="this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                                <div>
                                    <h5 class="mb-1">${message.fromUserName}</h5>
                                    <p class="text-muted mb-0">ID: ${message.fromUserId}</p>
                                    <c:if test="${message.fromUserId == sessionScope.user.userId}">
                                        <span class="badge bg-info mt-1">我自己</span>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="col-md-6 mb-3">
                    <div class="card h-100">
                        <div class="card-header">
                            <h5 class="mb-0"><i class="fas fa-user-friends me-2"></i>收件人</h5>
                        </div>
                        <div class="card-body">
                            <div class="d-flex align-items-center">
                                <img src="${pageContext.request.contextPath}/uploads/avatars/
                                     <c:choose>
                                         <c:when test="${not empty message.toUserAvatar and message.toUserAvatar != ''}">
                                             ${message.toUserAvatar}
                                         </c:when>
                                         <c:otherwise>
                                             1.png
                                         </c:otherwise>
                                     </c:choose>"
                                     class="user-avatar me-3"
                                     alt="${message.toUserName}"
                                     onerror="this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                                <div>
                                    <h5 class="mb-1">${message.toUserName}</h5>
                                    <p class="text-muted mb-0">ID: ${message.toUserId}</p>
                                    <c:if test="${message.toUserId == sessionScope.user.userId}">
                                        <span class="badge bg-info mt-1">我自己</span>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 物品信息  -->
            <c:if test="${message.itemId > 0}">
                <div class="card mb-4">
                    <div class="card-header">
                        <h5 class="mb-0"><i class="fas fa-box me-2"></i>相关物品</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <h5 class="card-title mb-1">${message.itemTitle}</h5>
                                <p class="card-text mb-0 text-muted">物品ID: ${message.itemId}</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/item/detail?id=${message.itemId}"
                               class="btn btn-outline-primary">
                                <i class="fas fa-external-link-alt me-1"></i> 查看物品详情
                            </a>
                        </div>
                    </div>
                </div>
            </c:if>

            <!-- 消息内容 -->
            <div class="message-body">
                <h4 class="mb-3"><i class="fas fa-align-left me-2"></i>消息内容</h4>
                <div class="message-content">
                        ${message.content}
                </div>
            </div>

            <!-- 操作按钮 -->
            <div class="message-footer">
                <div class="d-flex justify-content-between">
                    <div class="d-flex">
                        <!-- 回复按钮 -->
                        <c:choose>
                            <c:when test="${message.fromUserId == sessionScope.user.userId}">
                                <!-- 如果当前用户是发送者，回复给接收者 -->
                                <a href="${pageContext.request.contextPath}/messages/send?itemId=${message.itemId}&receiverId=${message.toUserId}&itemTitle=${fn:escapeXml(message.itemTitle)}"
                                   class="btn btn-primary me-2">
                                    <i class="fas fa-reply me-1"></i> 继续发送
                                </a>
                            </c:when>
                            <c:otherwise>
                                <!-- 如果当前用户是接收者，回复给发送者 -->
                                <a href="${pageContext.request.contextPath}/messages/send?itemId=${message.itemId}&receiverId=${message.fromUserId}&itemTitle=${fn:escapeXml(message.itemTitle)}"
                                   class="btn btn-primary me-2">
                                    <i class="fas fa-reply me-1"></i> 回复
                                </a>
                            </c:otherwise>
                        </c:choose>

                        <!-- 删除按钮 -->
                        <button type="button" class="btn btn-danger"
                                onclick="confirmDelete(${message.messageId})">
                            <i class="fas fa-trash me-1"></i> 删除消息
                        </button>
                    </div>
                </div>
            </div>
        </c:if>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // 确认删除消息
    function confirmDelete(messageId) {
        if (confirm('确定要删除这条消息吗？此操作不可撤销！')) {
            // 从当前URL获取消息类型（是收件箱还是已发送）
            const currentUrl = window.location.href;
            let messageType = "inbox"; // 默认

            // 如果有更精确的判断逻辑，可以在这里添加
            // 例如：if (currentUrl.includes('sent=true')) { messageType = "sent"; }

            // 或者从页面元素中获取类型
            const isSentMessage = ${message.fromUserId == sessionScope.user.userId};
            messageType = isSentMessage ? "sent" : "inbox";

            // 构建删除URL - 添加 type 参数
            const deleteUrl = '${pageContext.request.contextPath}/messages/delete?id=' + messageId + '&type=' + messageType;

            // 使用 location.href 直接跳转（更简单可靠）
            window.location.href = deleteUrl;
        }
    }
</script>
</body>
</html>