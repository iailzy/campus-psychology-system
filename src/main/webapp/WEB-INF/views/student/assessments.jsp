<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <%@ include file="/WEB-INF/views/common/head.jspf" %>
</head>
<body class="app-shell">
<%@ include file="/WEB-INF/views/common/app-sidebar.jspf" %>
<div class="app-main">
    <%@ include file="/WEB-INF/views/common/app-topbar.jspf" %>
    <main class="page-content">
        <%@ include file="/WEB-INF/views/common/flash.jspf" %>

        <div class="info-banner warm">
            <i data-lucide="shield-check"></i>
            <span>心理测评用于自我了解和风险筛查，不构成医学诊断。若你正面临立即危险，请优先联系身边可信任的人、拨打 120 或心理援助热线 12356。</span>
        </div>

        <section class="section-heading">
            <div>
                <h2>选择一份筛查量表</h2>
                <p>请根据过去两周的真实感受作答，不需要反复斟酌。</p>
            </div>
        </section>

        <div class="assessment-grid">
            <c:forEach items="${definitions}" var="definition" varStatus="status">
                <article class="assessment-card">
                    <span class="assessment-icon ${status.first ? 'sage' : 'apricot'}">
                        <i data-lucide="${status.first ? 'heart-pulse' : 'waves'}"></i>
                    </span>
                    <div class="assessment-card-copy">
                        <span class="soft-badge"><c:out value="${fn:length(definition.questions)}"/> 道题 · 约 3 分钟</span>
                        <h3><c:out value="${definition.title}"/></h3>
                        <p><c:out value="${definition.description}"/></p>
                        <div class="assessment-card-footer">
                            <span>最高分 <c:out value="${definition.maxScore}"/></span>
                            <a class="button button-primary button-sm"
                               href="${pageContext.request.contextPath}/student/assessment?type=${definition.type}">
                                开始测评 <i data-lucide="arrow-right"></i>
                            </a>
                        </div>
                    </div>
                </article>
            </c:forEach>
        </div>

        <section style="margin-top: 28px;">
            <div class="section-heading">
                <div>
                    <h2>我的测评记录</h2>
                    <p>记录仅用于自我回顾和专业支持，不会公开展示。</p>
                </div>
            </div>
            <c:choose>
                <c:when test="${empty assessments}">
                    <div class="panel empty-state">
                        <span><i data-lucide="heart-pulse"></i></span>
                        <h3>还没有测评记录</h3>
                        <p>选择一份量表开始，只需几分钟。</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="assessment-history">
                        <c:forEach items="${assessments}" var="assessment">
                            <a class="assessment-history-item"
                               href="${pageContext.request.contextPath}/student/assessment/result?id=${assessment.id}">
                                <span class="assessment-score">
                                    <strong><c:out value="${assessment.score}"/></strong>
                                    <small>/ <c:out value="${assessment.maxScore}"/></small>
                                </span>
                                <span class="assessment-history-copy">
                                    <strong><c:out value="${assessment.typeLabel}"/></strong>
                                    <span><c:out value="${assessment.createdAt}"/></span>
                                </span>
                                <span class="status-badge ${assessment.riskCss}"><c:out value="${assessment.riskLabel}"/></span>
                                <i data-lucide="chevron-right"></i>
                            </a>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
