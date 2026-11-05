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
        <%@ include file="/WEB-INF/views/common/flash.jspf" %>

        <div class="info-banner warm">
            <i data-lucide="shield-alert"></i>
            <span>测评结果用于风险筛查和服务衔接，不构成医学诊断。查看和讨论测评信息时应遵循最小必要原则。</span>
        </div>

        <div class="assessment-counselor-layout">
            <section class="panel">
                <div class="panel-header">
                    <div>
                        <h2>学生测评记录</h2>
                        <p>按风险等级优先排序，最多展示最近 100 条。</p>
                    </div>
                    <span class="soft-badge"><i data-lucide="heart-pulse"></i> 专业视图</span>
                </div>
                <div class="panel-body">
                    <c:choose>
                        <c:when test="${empty assessments}">
                            <div class="empty-state">
                                <span><i data-lucide="clipboard-x"></i></span>
                                <h3>暂无测评记录</h3>
                                <p>学生完成 PHQ-9 或 GAD-7 后会显示在这里。</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="assessment-counselor-list">
                                <c:forEach items="${assessments}" var="assessment">
                                    <a class="assessment-counselor-item ${selected.id == assessment.id ? 'active' : ''} ${assessment.highRisk ? 'high-risk' : ''}"
                                       href="${pageContext.request.contextPath}/counselor/assessments?id=${assessment.id}">
                                        <span class="assessment-score">
                                            <strong><c:out value="${assessment.score}"/></strong>
                                            <small>/ <c:out value="${assessment.maxScore}"/></small>
                                        </span>
                                        <span class="assessment-history-copy">
                                            <strong><c:out value="${assessment.studentName}"/></strong>
                                            <span><c:out value="${assessment.typeLabel}"/> · <c:out value="${assessment.createdAt}"/></span>
                                        </span>
                                        <span class="status-badge ${assessment.riskCss}"><c:out value="${assessment.riskLabel}"/></span>
                                        <span class="status-badge ${assessment.followUpCss}"><c:out value="${assessment.followUpLabel}"/></span>
                                        <i data-lucide="chevron-right"></i>
                                    </a>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </section>

            <aside class="assessment-counselor-detail">
                <c:choose>
                    <c:when test="${not empty selected}">
                        <section class="panel">
                            <div class="panel-body">
                                <div class="record-detail-head">
                                    <span class="avatar avatar-lg tone-sage"><c:out value="${selected.studentName.substring(0, 1)}"/></span>
                                    <div>
                                        <h2><c:out value="${selected.studentName}"/></h2>
                                        <p><c:out value="${selected.typeLabel}"/> · <c:out value="${selected.createdAt}"/></p>
                                    </div>
                                </div>
                                <div class="assessment-summary-block ${selected.highRisk ? 'high-risk' : ''}">
                                    <strong><c:out value="${selected.score}"/> / <c:out value="${selected.maxScore}"/></strong>
                                    <span><c:out value="${selected.riskLabel}"/></span>
                                </div>
                                <c:if test="${selected.needsFollowUp}">
                                    <div class="form-alert" style="margin-top: 14px;">
                                        <i data-lucide="siren"></i>
                                        <span>PHQ-9 自伤相关条目不为零，请优先确认当前安全状态并启动必要的危机支持流程。</span>
                                    </div>
                                </c:if>
                                <div class="counselor-followup-card">
                                    <div class="cluster" style="justify-content: space-between;">
                                        <h3>跟进记录</h3>
                                        <span class="status-badge ${selected.followUpCss}">
                                            <c:out value="${selected.followUpLabel}"/>
                                        </span>
                                    </div>
                                    <c:if test="${not empty selected.assignedCounselorName}">
                                        <p class="muted text-small">当前负责人：<c:out value="${selected.assignedCounselorName}"/></p>
                                    </c:if>
                                    <form action="${pageContext.request.contextPath}/counselor/assessments" method="post">
                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="assessmentId" value="${selected.id}">
                                        <label class="field">
                                            <span>跟进状态</span>
                                            <select name="followUpStatus">
                                                <option value="PENDING" ${selected.followUpStatus == 'PENDING' ? 'selected' : ''}>待跟进</option>
                                                <option value="CONTACTED" ${selected.followUpStatus == 'CONTACTED' ? 'selected' : ''}>已联系</option>
                                                <option value="BOOKED" ${selected.followUpStatus == 'BOOKED' ? 'selected' : ''}>已预约</option>
                                                <option value="CLOSED" ${selected.followUpStatus == 'CLOSED' ? 'selected' : ''}>已结案</option>
                                            </select>
                                        </label>
                                        <label class="field">
                                            <span>跟进备注</span>
                                            <textarea name="followUpNote" maxlength="600"
                                                      placeholder="记录联系情况、安全确认和后续安排。"><c:out value="${selected.followUpNote}"/></textarea>
                                        </label>
                                        <button class="button button-primary button-sm" type="submit">
                                            <i data-lucide="save"></i> 保存跟进状态
                                        </button>
                                    </form>
                                </div>
                                <h3 style="margin-top: 18px;">作答明细</h3>
                                <div class="counselor-answer-list">
                                    <c:forEach items="${definition.questions}" var="question" varStatus="status">
                                        <div class="answer-row">
                                            <span><c:out value="${status.index + 1}"/>. <c:out value="${question}"/></span>
                                            <strong><c:out value="${options[selected.answers[status.index]]}"/></strong>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </section>
                    </c:when>
                    <c:otherwise>
                        <div class="panel empty-state">
                            <span><i data-lucide="mouse-pointer-click"></i></span>
                            <h3>选择一条测评记录</h3>
                            <p>查看具体得分、风险等级和逐题作答情况。</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
