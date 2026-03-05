<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="card mb-4">
    <div class="card-header">
        <h5 class="mb-0"><i class="fas fa-exchange-alt"></i> 状态管理</h5>
    </div>
    <div class="card-body">
        <!-- 当前状态显示 -->
        <div class="mb-3">
            <div class="d-flex align-items-center mb-2">
                <div class="me-3">
                    <span class="badge ${item.status == 'pending' ? 'badge-pending' :
                          item.status == 'claimed' ? 'badge-claimed' :
                          item.status == 'lost' ? 'badge-lost' :
                          item.status == 'searching' ? 'badge-searching' : 'badge-secondary'} fs-6">
                        ${item.status == 'pending' ? '待认领' :
                                item.status == 'claimed' ? '已认领' :
                                        item.status == 'lost' ? '未找回' :
                                                item.status == 'searching' ? '寻找中' : '未知状态'}
                    </span>
                </div>
            </div>

            <!-- 状态说明 -->
            <div class="form-text mt-2">
                <i class="fas fa-info-circle"></i>
                <c:choose>
                    <c:when test="${item.status == 'pending'}">物品正在等待认领</c:when>
                    <c:when test="${item.status == 'claimed'}">物品已被认领，等待确认</c:when>
                    <c:when test="${item.status == 'lost'}">物品尚未找回</c:when>
                    <c:when test="${item.status == 'searching'}">物品正在寻找中</c:when>
                </c:choose>
            </div>
        </div>

        <!-- 状态更新按钮（仅发布者和管理员可见） -->
        <c:if test="${(sessionScope.user.id == item.userId or sessionScope.user.role == 'admin')}">
            <div class="btn-group w-100" role="group">
                <form action="${pageContext.request.contextPath}/item/update-status" method="post" class="d-inline">
                    <input type="hidden" name="item_id" value="${item.id}">

                    <!-- 显示可切换的状态按钮 -->
                    <c:choose>
                        <c:when test="${item.status == 'pending'}">
                            <button type="submit" name="status" value="claimed" class="btn btn-outline-info">
                                <i class="fas fa-check-circle"></i> 标记为已认领
                            </button>
                            <button type="submit" name="status" value="lost" class="btn btn-outline-danger">
                                <i class="fas fa-times-circle"></i> 标记为未找回
                            </button>
                            <button type="submit" name="status" value="searching" class="btn btn-outline-warning">
                                <i class="fas fa-search"></i> 标记为寻找中
                            </button>
                        </c:when>
                        <c:when test="${item.status == 'claimed'}">
                            <button type="submit" name="status" value="pending" class="btn btn-outline-warning">
                                <i class="fas fa-undo"></i> 退回待认领
                            </button>
                            <button type="submit" name="status" value="lost" class="btn btn-outline-danger">
                                <i class="fas fa-times-circle"></i> 标记为未找回
                            </button>
                        </c:when>
                        <c:when test="${item.status == 'lost'}">
                            <button type="submit" name="status" value="pending" class="btn btn-outline-warning">
                                <i class="fas fa-undo"></i> 重新发布
                            </button>
                            <button type="submit" name="status" value="searching" class="btn btn-outline-info">
                                <i class="fas fa-search"></i> 标记为寻找中
                            </button>
                        </c:when>
                        <c:when test="${item.status == 'searching'}">
                            <button type="submit" name="status" value="pending" class="btn btn-outline-warning">
                                <i class="fas fa-undo"></i> 退回待认领
                            </button>
                            <button type="submit" name="status" value="claimed" class="btn btn-outline-info">
                                <i class="fas fa-check-circle"></i> 标记为已认领
                            </button>
                        </c:when>
                    </c:choose>
                </form>
            </div>
        </c:if>
    </div>
</div>