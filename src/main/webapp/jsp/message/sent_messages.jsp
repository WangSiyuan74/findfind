<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>已发送消息 - 校园失物招领平台</title>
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

        .sent-container {
            max-width: 1200px;
            margin: 30px auto;
            padding: 0 15px;
        }

        .message-item {
            transition: all 0.3s ease;
            border-left: 4px solid transparent;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 15px;
            background: white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .message-item:hover {
            transform: translateY(-3px);
            box-shadow: 0 6px 20px rgba(0,0,0,0.1);
        }

        .message-item.read {
            border-left-color: #28a745;
            background: linear-gradient(135deg, rgba(40, 167, 69, 0.05) 0%, rgba(33, 136, 56, 0.05) 100%);
        }

        .message-item.unread {
            border-left-color: #ffc107;
            background: linear-gradient(135deg, rgba(255, 193, 7, 0.05) 0%, rgba(255, 152, 0, 0.05) 100%);
        }

        .message-title {
            font-weight: 500;
            color: #2c3e50;
            margin-bottom: 5px;
        }

        .message-receiver {
            color: #6c757d;
            font-size: 0.9rem;
        }

        .message-time {
            color: #999;
            font-size: 0.85rem;
        }

        .message-preview {
            color: #666;
            font-size: 0.95rem;
            line-height: 1.5;
            margin-top: 8px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .badge-read {
            background: linear-gradient(135deg, #28a745 0%, #218838 100%);
            color: white;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 0.75rem;
        }

        .badge-unread {
            background: linear-gradient(135deg, #ffc107 0%, #ff9800 100%);
            color: #000;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 0.75rem;
        }

        .badge-item {
            background: linear-gradient(135deg, #2575fc 0%, #6a11cb 100%);
            color: white;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 0.75rem;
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

        .btn-outline-primary {
            border-color: #2575fc;
            color: #2575fc;
        }

        .btn-outline-primary:hover {
            background-color: #2575fc;
            color: white;
        }

        /* 选项卡样式 */
        .nav-tabs {
            border-bottom: 2px solid #dee2e6;
            margin-bottom: 20px;
        }

        .nav-tabs .nav-link {
            border: none;
            color: #6c757d;
            font-weight: 500;
            padding: 10px 20px;
            margin-right: 5px;
            border-radius: 8px 8px 0 0;
        }

        .nav-tabs .nav-link:hover {
            color: #2575fc;
            background-color: rgba(37, 117, 252, 0.05);
        }

        .nav-tabs .nav-link.active {
            color: #2575fc;
            background-color: white;
            border-bottom: 3px solid #2575fc;
        }

        /* 用户头像 */
        .user-avatar-sm {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            object-fit: cover;
        }

        @media (max-width: 768px) {
            .sent-container {
                padding: 0 10px;
            }

            .message-item {
                padding: 12px;
            }

            .btn {
                width: 100%;
                margin-bottom: 10px;
            }

            .d-flex.justify-content-between {
                flex-direction: column;
                gap: 10px;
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


<div class="sent-container">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h1>
            <i class="fas fa-paper-plane me-2"></i> 已发送消息
            <c:if test="${not empty sentMessages}">
                <span class="badge bg-primary ms-2">${fn:length(sentMessages)}</span>
            </c:if>
        </h1>
    </div>

    <ul class="nav nav-tabs">
        <li class="nav-item">
            <a class="nav-link" href="${pageContext.request.contextPath}/messages/inbox">
                <i class="fas fa-inbox me-1"></i> 收件箱
                <c:if test="${not empty unreadCount and unreadCount > 0}">
                    <span class="badge bg-danger ms-1">${unreadCount}</span>
                </c:if>
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link active" href="${pageContext.request.contextPath}/messages/sent">
                <i class="fas fa-paper-plane me-1"></i> 已发送
            </a>
        </li>
    </ul>

    <!-- 消息列表 -->
    <c:choose>
        <c:when test="${empty sentMessages}">
            <div class="text-center py-5">
                <div class="mb-4">
                    <i class="fas fa-paper-plane fa-4x text-muted"></i>
                </div>
                <h4 class="mb-3">暂无已发送消息</h4>
                <p class="text-muted mb-4">您还没有发送过任何消息</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="messages-list">
                <c:forEach var="msg" items="${sentMessages}">
                    <div class="message-item ${msg.isRead == true ? 'read' : 'unread'}"
                         onclick="window.location.href='${pageContext.request.contextPath}/messages/view?id=${msg.messageId}'"
                         style="cursor: pointer;">
                        <div class="d-flex">
                            <!-- 用户头像 -->
                            <div class="flex-shrink-0 me-3">
                                <img src="${pageContext.request.contextPath}/uploads/avatars/${not empty msg.toUserAvatar ? msg.toUserAvatar : '1.png'}"
                                     class="user-avatar-sm"
                                     alt="${msg.toUserName}"
                                     onerror="this.src='${pageContext.request.contextPath}/uploads/avatars/1.png'">
                            </div>

                            <!-- 消息内容 -->
                            <div class="flex-grow-1">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div>
                                        <h5 class="message-title">
                                                ${msg.title}
                                            <c:if test="${msg.itemId > 0}">
                                                <span class="badge-item ms-2">物品相关</span>
                                            </c:if>
                                        </h5>
                                        <div class="message-receiver">
                                            <i class="fas fa-user me-1"></i> 收件人: ${msg.toUserName}
                                            <c:if test="${not empty msg.itemTitle}">
                                                <span class="ms-2">
                                                    <i class="fas fa-box me-1"></i> ${msg.itemTitle}
                                                </span>
                                            </c:if>
                                        </div>
                                    </div>
                                    <div class="text-end">
                                        <div class="message-time">
                                            <i class="far fa-clock me-1"></i>
                                            <c:catch var="dateError">
                                                <c:if test="${not empty msg.createTime}">
                                                    <c:choose>
                                                        <c:when test="${msg.createTime.getClass().name == 'java.time.LocalDateTime'}">
                                                            <!-- 处理LocalDateTime -->
                                                            ${msg.createTime.toLocalDate()} ${msg.createTime.toLocalTime()}
                                                        </c:when>
                                                        <c:when test="${msg.createTime.getClass().name == 'java.sql.Timestamp'}">
                                                            <!-- 处理Timestamp -->
                                                            <fmt:formatDate value="${msg.createTime}" pattern="MM-dd HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <!-- 其他类型 -->
                                                            <fmt:formatDate value="${msg.createTime}" pattern="MM-dd HH:mm"/>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </c:if>
                                            </c:catch>
                                        </div>
                                        <span class="badge-${msg.isRead ? 'read' : 'unread'} mt-1 d-inline-block">
                                                ${msg.isRead ? '已读' : '未读'}
                                        </span>
                                    </div>
                                </div>

                                <div class="message-preview mt-2">
                                        ${fn:substring(msg.content, 0, 100)}...
                                </div>

                                <!-- 操作按钮 -->
                                <div class="mt-3">
                                    <a href="${pageContext.request.contextPath}/messages/view?id=${msg.messageId}"
                                       class="btn btn-sm btn-outline-primary me-2">
                                        <i class="fas fa-eye me-1"></i> 查看详情
                                    </a>
                                    <c:if test="${!msg.isRead}">
                                        <span class="badge-unread me-2">
                                            <i class="fas fa-clock me-1"></i> 等待对方阅读
                                        </span>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>