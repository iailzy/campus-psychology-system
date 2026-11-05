<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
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
        <div class="assessment-result-layout">
            <section class="assessment-result-main">
                <div class="assessment-result-hero ${assessment.highRisk ? 'high-risk' : ''}">
                    <span class="assessment-result-icon"><i data-lucide="${assessment.highRisk ? 'shield-alert' : 'sun-medium'}"></i></span>
                    <div>
                        <span class="page-kicker"><c:out value="${assessment.typeLabel}"/></span>
                        <h2><c:out value="${assessment.riskLabel}"/></h2>
                        <p>你的得分为 <strong><c:out value="${assessment.score}"/> / <c:out value="${assessment.maxScore}"/></strong>。请把结果当作了解自己的线索，而不是给自己贴标签。</p>
                    </div>
                    <span class="assessment-score-large"><c:out value="${assessment.score}"/></span>
                </div>

                <div class="panel">
                    <div class="panel-body">
                        <div class="progress-track" style="height: 9px;">
                            <div class="progress-fill ${assessment.highRisk ? 'rose' : 'sage-light'}"
                                 style="width: ${assessment.score * 100 / assessment.maxScore}%"></div>
                        </div>
                        <div class="cluster" style="justify-content: space-between; margin-top: 10px;">
                            <span class="muted text-small">0 分</span>
                            <span class="muted text-small">满分 <c:out value="${assessment.maxScore}"/></span>
                        </div>
                    </div>
                </div>

                <c:choose>
                    <c:when test="${assessment.highRisk}">
                        <div class="crisis-panel">
                            <span class="crisis-icon"><i data-lucide="life-buoy"></i></span>
                            <div>
                                <h3>现在的安全比完成任何事情都重要</h3>
                                <p>测评显示你正在经历较明显的困扰。请不要独自承受，优先联系辅导员、心理健康中心或身边可信任的人。</p>
                                <div class="crisis-actions">
                                    <a class="button button-danger" href="tel:120"><i data-lucide="phone-call"></i> 急救 120</a>
                                    <a class="button button-secondary" href="tel:12356"><i data-lucide="headphones"></i> 心理援助 12356</a>
                                    <a class="button button-primary" href="${pageContext.request.contextPath}/student/appointment">预约咨询</a>
                                </div>
                            </div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="info-banner">
                            <i data-lucide="heart-handshake"></i>
                            <span>你愿意停下来了解自己，这本身很重要。可以继续观察近期睡眠、饮食、学习和社交状态，需要时预约咨询。</span>
                        </div>
                    </c:otherwise>
                </c:choose>

                <c:if test="${assessment.followUpStatus == 'CONTACTED' or assessment.followUpStatus == 'BOOKED' or assessment.followUpStatus == 'CLOSED'}">
                    <div class="info-banner">
                        <i data-lucide="heart-handshake"></i>
                        <span>
                            心理中心已将本次测评跟进状态更新为“<c:out value="${assessment.followUpLabel}"/>”。
                            <c:if test="${not empty assessment.assignedCounselorName}">
                                跟进咨询师：<c:out value="${assessment.assignedCounselorName}"/>。
                            </c:if>
                        </span>
                    </div>
                </c:if>

                <div class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>接下来可以做什么</h3>
                            <p>从一件足够小、今天能够完成的行动开始。</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <div class="result-actions-grid">
                            <a class="result-action" href="${pageContext.request.contextPath}/student/appointment">
                                <i data-lucide="calendar-plus"></i>
                                <strong>预约一次咨询</strong>
                                <span>和专业咨询师一起梳理当前困扰</span>
                            </a>
                            <a class="result-action" href="${pageContext.request.contextPath}/student/treehole">
                                <i data-lucide="trees"></i>
                                <strong>匿名写下感受</strong>
                                <span>不必组织好语言，从一句话开始</span>
                            </a>
                            <a class="result-action" href="${pageContext.request.contextPath}/help">
                                <i data-lucide="life-buoy"></i>
                                <strong>查看支持资源</strong>
                                <span>危机热线、求助步骤和自我照护建议</span>
                            </a>
                        </div>
                    </div>
                </div>

                <details class="panel answer-details">
                    <summary>查看本次作答明细 <i data-lucide="chevron-down"></i></summary>
                    <div class="panel-body">
                        <c:forEach items="${definition.questions}" var="question" varStatus="status">
                            <div class="answer-row">
                                <span><c:out value="${status.index + 1}"/>. <c:out value="${question}"/></span>
                                <strong><c:out value="${options[assessment.answers[status.index]]}"/></strong>
                            </div>
                        </c:forEach>
                    </div>
                </details>
            </section>

            <aside class="assessment-aside">
                <div class="panel">
                    <div class="panel-body">
                        <span class="soft-badge">重要说明</span>
                        <h3 style="margin-top: 12px;">这不是诊断</h3>
                        <p class="muted text-small">量表结果会受近期事件、睡眠和作答环境影响，不能替代医生或咨询师的专业评估。</p>
                        <p class="muted text-small">测评结果已记录在你的个人档案中。高风险结果会提醒心理中心关注，但不会公开给其他学生。</p>
                    </div>
                </div>
                <div class="quote-block">
                    <p>“寻求帮助不是软弱，<br>而是在认真对待自己的需要。”</p>
                </div>
                <a class="button button-ghost button-block" href="${pageContext.request.contextPath}/student/assessments">返回测评记录</a>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
