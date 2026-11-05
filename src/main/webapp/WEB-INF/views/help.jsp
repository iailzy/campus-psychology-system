<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <%@ include file="/WEB-INF/views/common/head.jspf" %>
</head>
<body class="help-page">
<header class="help-header">
    <a class="brand" href="${pageContext.request.contextPath}/">
        <span class="brand-mark"><i data-lucide="sprout"></i></span>
        <span class="brand-copy">
            <strong>心屿</strong>
            <small>Campus Care</small>
        </span>
    </a>
    <c:choose>
        <c:when test="${not empty sessionScope.currentUser}">
            <a class="button button-ghost button-sm" href="${pageContext.request.contextPath}${sessionScope.currentUser.role == 'ADMIN' ? '/admin/dashboard' : sessionScope.currentUser.role == 'COUNSELOR' ? '/counselor/dashboard' : '/student/dashboard'}">
                返回工作台
            </a>
        </c:when>
        <c:otherwise>
            <a class="button button-ghost button-sm" href="${pageContext.request.contextPath}/login">返回登录</a>
        </c:otherwise>
    </c:choose>
</header>

<main class="help-main">
    <section class="help-hero">
        <div>
            <span class="eyebrow-light"><i data-lucide="life-buoy"></i> 即时支持</span>
            <h1>如果你正在经历危险，<br>请先保护好自己的安全。</h1>
            <p>你不需要独自处理。联系身边可信任的人、校园心理中心或急救服务，比继续忍耐更重要。</p>
        </div>
        <div class="help-hotline-grid">
            <a class="hotline-card urgent" href="tel:120">
                <span><i data-lucide="phone-call"></i></span>
                <strong>120</strong>
                <small>急救服务</small>
            </a>
            <a class="hotline-card" href="tel:12356">
                <span><i data-lucide="headphones"></i></span>
                <strong>12356</strong>
                <small>全国心理援助热线</small>
            </a>
            <div class="hotline-card">
                <span><i data-lucide="map-pin"></i></span>
                <strong>心理健康中心</strong>
                <small>工作日 08:30 - 17:30</small>
            </div>
        </div>
    </section>

    <section class="help-content-grid">
        <div class="help-column">
            <article class="help-card">
                <span class="help-card-icon"><i data-lucide="list-checks"></i></span>
                <div>
                    <h2>当你不知道该做什么</h2>
                    <ol class="help-steps">
                        <li><strong>先离开危险环境。</strong> 如果可能，去一个有其他人、相对安全的地方。</li>
                        <li><strong>联系一个具体的人。</strong> 告诉对方“我现在需要你陪我”，比独自承受更有效。</li>
                        <li><strong>不要独自饮酒或使用药物。</strong> 避免让自己处在更难控制的状态。</li>
                        <li><strong>寻求专业帮助。</strong> 拨打 12356、120，或联系辅导员和心理健康中心。</li>
                    </ol>
                </div>
            </article>

            <article class="help-card">
                <span class="help-card-icon"><i data-lucide="message-circle-heart"></i></span>
                <div>
                    <h2>如何陪伴正在痛苦的同伴</h2>
                    <p>认真听，不急着评价或给建议。可以直接问：“你最近是不是很难受？我可以陪你一起找人帮忙吗？”</p>
                    <p>如果对方表达出明确的自伤或伤人风险，不要承诺替 TA 保密，应尽快联系辅导员、心理中心或急救服务。</p>
                </div>
            </article>
        </div>

        <aside class="help-column">
            <article class="help-card compact">
                <span class="help-card-icon apricot"><i data-lucide="shield-check"></i></span>
                <div>
                    <h2>保密与例外</h2>
                    <p>心理咨询内容原则上保密。但涉及本人或他人的明确安全风险、法律法规要求时，专业人员需要在必要范围内采取保护措施。</p>
                </div>
            </article>
            <article class="help-card compact">
                <span class="help-card-icon sky"><i data-lucide="clock-3"></i></span>
                <div>
                    <h2>预约咨询</h2>
                    <p>如果你希望持续讨论近期困扰，可以登录后预约心理咨询。紧急情况请优先使用电话支持。</p>
                    <a class="section-link" href="${pageContext.request.contextPath}/login">进入系统 <i data-lucide="arrow-right"></i></a>
                </div>
            </article>
            <div class="quote-block">
                <p>“向别人求助，<br>不会让你成为负担。”</p>
            </div>
        </aside>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/lucide.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
