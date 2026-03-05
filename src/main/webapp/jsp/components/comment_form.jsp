<%-- 位置: webapp/jsp/components/comment_form.jsp --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="card mb-4">
    <div class="card-header">
        <h5 class="mb-0"><i class="fas fa-comment"></i> 发表评论</h5>
    </div>
    <div class="card-body">
        <c:if test="${empty sessionScope.user}">
            <div class="alert alert-info">
                请先<a href="${pageContext.request.contextPath}/login">登录</a>后发表评论
            </div>
        </c:if>
        <c:if test="${not empty sessionScope.user}">
            <form action="${pageContext.request.contextPath}/comment/add" method="post">
                <input type="hidden" name="item_id" value="${item.id}">
                <div class="mb-3">
                    <textarea class="form-control" name="content" rows="3"
                              placeholder="请输入评论内容..." required maxlength="500"></textarea>
                    <div class="form-text">最多500个字符</div>
                </div>
                <div class="d-flex justify-content-between">
                    <div class="user-info">
                        <i class="fas fa-user"></i> ${sessionScope.user.username}
                    </div>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-paper-plane"></i> 发表评论
                    </button>
                </div>
            </form>
        </c:if>
    </div>
</div>