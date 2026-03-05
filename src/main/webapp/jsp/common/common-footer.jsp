<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- 页脚 -->
<footer class="footer">
    <div class="container">
        <div class="row">
            <div class="col-lg-4 col-md-6 mb-4">
                <h5><i class="fas fa-search-location me-2"></i> 校园失物招领平台</h5>
                <p class="mt-3">致力于为校园师生提供便捷的失物招领服务，<br>
                    通过技术连接人心，让遗失的物品尽快回到主人身边。</p>
            </div>
            <div class="col-lg-2 col-md-6 mb-4">
                <h5>快速链接</h5>
                <ul class="list-unstyled">
                    <li><a href="${pageContext.request.contextPath}/" class="text-light">首页</a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/item/list.jsp" class="text-light">失物浏览</a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/item/publish.jsp" class="text-light">发布信息</a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/user/login.jsp" class="text-light">用户登录</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6 mb-4">
                <h5>服务支持</h5>
                <ul class="list-unstyled">
                    <li><a href="${pageContext.request.contextPath}/jsp/service/help.jsp" class="text-light">使用帮助</a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/service/terms.jsp" class="text-light">服务条款</a></li>
                    <li><a href="${pageContext.request.contextPath}/jsp/service/privacy.jsp" class="text-light">隐私政策</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6 mb-4">
                <h5>联系我们</h5>
                <p class="mt-3">
                    <i class="fas fa-envelope me-2"></i> support@lostfound.edu<br>
                    <i class="fas fa-phone me-2"></i> 400-123-4567<br>
                    <i class="fas fa-map-marker-alt me-2"></i> 广东省广州市天河区中山大道西293号
                </p>
            </div>
        </div>
        <div class="copyright">
            <p>&copy; 2025 校园失物招领平台. 版权所有. 京ICP备12345678号</p>
        </div>
    </div>
</footer>