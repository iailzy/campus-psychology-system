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

        <div class="info-banner">
            <i data-lucide="lock-keyhole"></i>
            <span>这里展示咨询师明确开放给你的记录摘要。更完整的内部记录由心理中心按专业规范保管。</span>
        </div>

        <c:choose>
            <c:when test="${empty records}">
                <div class="panel empty-state">
                    <span><i data-lucide="notebook-pen"></i></span>
                    <h3>还没有可查看的咨询记录</h3>
                    <p>完成咨询后，如果咨询师选择向你开放记录，这里会出现一份属于你的回顾。</p>
                    <a class="button button-secondary button-sm" href="${pageContext.request.contextPath}/student/appointments">查看我的预约</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="records-layout">
                    <aside class="panel">
                        <div class="panel-header">
                            <div>
                                <h3>咨询时间线</h3>
                                <p>共 <c:out value="${records.size()}"/> 份记录</p>
                            </div>
                        </div>
                        <div class="panel-body record-list">
                            <c:forEach items="${records}" var="record" varStatus="status">
                                <button type="button"
                                        class="record-list-item ${status.first ? 'active' : ''}"
                                        data-record-target="record-${record.id}">
                                    <span class="appointment-date-block">
                                        <strong><c:out value="${fn:substring(record.appointmentDate, 8, 10)}"/></strong>
                                        <span><c:out value="${fn:substring(record.appointmentDate, 5, 7)}"/>月</span>
                                    </span>
                                    <span class="record-list-copy">
                                        <strong><c:out value="${record.counselorName}"/> 咨询师</strong>
                                        <span>完成于 <c:out value="${record.createdAt}"/></span>
                                    </span>
                                </button>
                            </c:forEach>
                        </div>
                    </aside>

                    <div>
                        <c:forEach items="${records}" var="record" varStatus="status">
                            <article id="record-${record.id}" class="panel record-detail" <c:if test="${!status.first}">hidden</c:if>>
                                <div class="panel-body">
                                    <div class="record-detail-head">
                                        <span class="avatar avatar-lg tone-sage"><c:out value="${fn:substring(record.counselorName, 0, 1)}"/></span>
                                        <div>
                                            <h2><c:out value="${record.counselorName}"/> 咨询师</h2>
                                            <p><c:out value="${record.appointmentDate}"/> · 咨询记录摘要</p>
                                        </div>
                                        <span class="soft-badge" style="margin-left: auto;"><i data-lucide="shield-check"></i> 仅你可见</span>
                                    </div>
                                    <div class="record-section-grid">
                                        <section class="record-section full">
                                            <h3><i data-lucide="message-square-text"></i> 咨询摘要</h3>
                                            <p><c:out value="${record.summary}"/></p>
                                        </section>
                                        <c:if test="${not empty record.assessment}">
                                            <section class="record-section">
                                                <h3><i data-lucide="scan-heart"></i> 状态评估</h3>
                                                <p><c:out value="${record.assessment}"/></p>
                                            </section>
                                        </c:if>
                                        <c:if test="${not empty record.suggestion}">
                                            <section class="record-section">
                                                <h3><i data-lucide="lightbulb"></i> 练习与建议</h3>
                                                <p><c:out value="${record.suggestion}"/></p>
                                            </section>
                                        </c:if>
                                        <c:if test="${not empty record.followUp}">
                                            <section class="record-section full">
                                                <h3><i data-lucide="calendar-check-2"></i> 后续关注</h3>
                                                <p><c:out value="${record.followUp}"/></p>
                                            </section>
                                        </c:if>
                                    </div>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
