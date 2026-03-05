<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>使用帮助 - 校园失物招领平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <%-- 引入公共样式 --%>
    <%@ include file="/jsp/common/common-styles.jsp" %>

    <style>
        body {
            padding-top: 70px; /* 为固定导航栏留出空间 */
        }

        .help-section {
            margin-bottom: 30px;
        }

        .help-section h4 {
            color: #2c3e50;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #f0f0f0;
        }

        .faq-item {
            background: #f8f9fa;
            border-left: 4px solid #007bff;
            padding: 15px;
            margin-bottom: 15px;
            border-radius: 0 5px 5px 0;
        }

        .faq-item h5 {
            color: #2c3e50;
            margin-bottom: 8px;
        }

        /* 返回按钮放在内容下方 */
        .return-bar {
            background-color: transparent;
            padding: 20px 0 0 0;
            margin-top: 30px;
        }

        @media (max-width: 768px) {
            .content-container {
                margin: 30px 20px;
                padding: 30px;
            }
        }
    </style>
</head>
<body>
<%
    // 设置导航活跃项
    request.setAttribute("navActive", "");
    // 不显示滚动效果
    request.setAttribute("showScrollEffect", false);
%>

<%-- 引入公共页头 --%>
<%@ include file="/jsp/common/common-header.jsp" %>

<!-- 主要内容 -->
<div class="container mt-4">
    <div class="content-container">
        <div class="card-header-custom">
            <h2 class="mb-0"><i class="fas fa-question-circle"></i> 使用帮助</h2>
        </div>

        <div class="p-4">
            <div class="help-section">
                <h4><i class="fas fa-search text-primary"></i> 如何查找失物？</h4>
                <div class="faq-item">
                    <h5>1. 浏览物品列表</h5>
                    <p>点击导航栏的"浏览物品"，可以查看所有已发布的物品信息。</p>
                </div>
                <div class="faq-item">
                    <h5>2. 使用筛选功能</h5>
                    <p>可以根据物品类型（丢失/捡到）、分类、地点等条件进行筛选。</p>
                </div>
                <div class="faq-item">
                    <h5>3. 搜索功能</h5>
                    <p>在搜索框输入关键词，如"黑色钱包"、"身份证"等。</p>
                </div>
            </div>

            <div class="help-section">
                <h4><i class="fas fa-plus-circle text-success"></i> 如何发布物品信息？</h4>
                <div class="faq-item">
                    <h5>1. 登录账户</h5>
                    <p>首先需要注册并登录平台账户。</p>
                </div>
                <div class="faq-item">
                    <h5>2. 点击发布按钮</h5>
                    <p>登录后点击"发布物品"按钮。</p>
                </div>
                <div class="faq-item">
                    <h5>3. 填写信息</h5>
                    <p>详细填写物品信息，包括标题、类型、分类、地点、时间、描述等。</p>
                </div>
                <div class="faq-item">
                    <h5>4. 上传图片</h5>
                    <p>建议上传物品照片，有助于识别。</p>
                </div>
                <div class="faq-item">
                    <h5>5. 完成上传</h5>
                    <p>管理员会审核，不要上传违法违纪信息。</p>
                </div>
            </div>

            <div class="help-section">
                <h4><i class="fas fa-hands-helping text-warning"></i> 如何联系失主/拾主？</h4>
                <div class="faq-item">
                    <h5>1. 在物品详情页联系</h5>
                    <p>查看物品详情，点击"联系发布者"按钮。</p>
                </div>
                <div class="faq-item">
                    <h5>2. 发送消息</h5>
                    <p>通过平台的消息系统与对方沟通。</p>
                </div>
                <div class="faq-item">
                    <h5>3. 保护隐私</h5>
                    <p>平台会保护双方联系方式，初期待通过平台沟通。</p>
                </div>
            </div>

            <div class="help-section">
                <h4><i class="fas fa-check-circle text-info"></i> 物品认领流程</h4>
                <div class="faq-item">
                    <h5>1. 确认物品信息</h5>
                    <p>确认物品特征与丢失物品相符。</p>
                </div>
                <div class="faq-item">
                    <h5>2. 联系对方</h5>
                    <p>通过平台消息系统联系发布者。</p>
                </div>
                <div class="faq-item">
                    <h5>3. 提供证明</h5>
                    <p>可能需要提供物品的证明信息。</p>
                </div>
                <div class="faq-item">
                    <h5>4. 约定领取</h5>
                    <p>双方约定时间地点交接物品。</p>
                </div>
                <div class="faq-item">
                    <h5>5. 确认完成</h5>
                    <p>物品交接后，在平台确认完成。</p>
                </div>
            </div>

            <div class="help-section">
                <h4><i class="fas fa-clock text-secondary"></i> 常见问题</h4>
                <div class="faq-item">
                    <h5>信息审核需要多久？</h5>
                    <p>通常1-2小时内完成审核，工作日更快。</p>
                </div>
                <div class="faq-item">
                    <h5>如何修改已发布的信息？</h5>
                    <p>在个人中心找到已发布物品，点击编辑修改。</p>
                </div>
                <div class="faq-item">
                    <h5>物品已找到/已归还怎么办？</h5>
                    <p>在物品详情页点击"标记为已完成"。</p>
                </div>
                <div class="faq-item">
                    <h5>遇到虚假信息怎么办？</h5>
                    <p>点击举报按钮，管理员会及时处理。</p>
                </div>
            </div>

            <div class="alert alert-warning mt-4">
                <h5><i class="fas fa-exclamation-triangle"></i> 重要提示</h5>
                <ul class="mb-0">
                    <li>请勿在平台透露银行卡密码等敏感信息</li>
                    <li>贵重物品建议双方在校内公共场所交接</li>
                    <li>如遇可疑情况，及时联系平台管理员</li>
                    <li>保管好个人物品，定期备份重要证件</li>
                </ul>
            </div>

            <!-- 返回按钮放在内容下方 -->
            <div class="return-bar text-center">
                <a href="javascript:history.back()" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> 返回上一页
                </a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-outline-primary ms-2">
                    <i class="fas fa-home me-1"></i> 返回首页
                </a>
            </div>
        </div>
    </div>
</div>

<%-- 引入公共页脚 --%>
<%@ include file="/jsp/common/common-footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>