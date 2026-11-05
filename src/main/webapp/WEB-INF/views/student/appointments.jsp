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

        <div class="section-heading">
            <div>
                <h2>我的预约</h2>
                <p>查看咨询师确认状态，也可以提前调整安排。</p>
            </div>
            <a class="button button-primary button-sm" href="${pageContext.request.contextPath}/student/appointment">
                <i data-lucide="calendar-plus"></i> 新建预约
            </a>
        </div>

        <div class="filter-tabs" data-filter-target=".appointment-list .appointment-item"
             data-filter-empty="#studentAppointmentFilterEmpty">
            <button type="button" class="filter-tab active" data-filter="ALL">全部</button>
            <button type="button" class="filter-tab" data-filter="PENDING">待审核</button>
            <button type="button" class="filter-tab" data-filter="APPROVED">已确认</button>
            <button type="button" class="filter-tab" data-filter="COMPLETED">已完成</button>
            <button type="button" class="filter-tab" data-filter="CANCELLED">已取消</button>
        </div>

        <c:choose>
            <c:when test="${empty appointments}">
                <div class="panel empty-state">
                    <span><i data-lucide="calendar-heart"></i></span>
                    <h3>还没有预约记录</h3>
                    <p>当你需要时，可以从一次安静的对话开始。</p>
                    <a class="button button-primary button-sm" href="${pageContext.request.contextPath}/student/appointment">预约咨询</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="appointment-list">
                    <c:forEach items="${appointments}" var="appointment">
                        <article class="appointment-item" data-status="${appointment.status}">
                            <div class="appointment-date-block">
                                <strong><c:out value="${fn:substring(appointment.appointmentDate, 8, 10)}"/></strong>
                                <span><c:out value="${fn:substring(appointment.appointmentDate, 5, 7)}"/>月</span>
                            </div>
                            <div class="appointment-item-copy">
                                <div class="cluster">
                                    <h3><c:out value="${appointment.counselorName}"/> 咨询师</h3>
                                    <span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span>
                                </div>
                                <p><c:out value="${appointment.reason}"/></p>
                                <div class="appointment-meta">
                                    <span><i data-lucide="clock-3"></i> <c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/></span>
                                    <span><i data-lucide="map-pin"></i> 心理健康中心</span>
                                    <span><i data-lucide="calendar-clock"></i> 提交于 <c:out value="${appointment.createdAt}"/></span>
                                </div>
                                <c:if test="${not empty appointment.reviewNote}">
                                    <div class="appointment-note">
                                        <strong>咨询师说明：</strong> <c:out value="${appointment.reviewNote}"/>
                                    </div>
                                </c:if>
                            </div>
                            <div class="appointment-actions">
                                <c:if test="${appointment.active}">
                                    <form action="${pageContext.request.contextPath}/student/appointment/cancel" method="post">
                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="appointmentId" value="${appointment.id}">
                                        <button class="button button-ghost button-sm" type="submit"
                                                data-confirm="确定取消这次预约吗？取消后如需继续咨询，需要重新预约。">
                                            取消预约
                                        </button>
                                    </form>
                                </c:if>
                                <c:if test="${appointment.completed and not empty appointment.recordId}">
                                    <a class="button button-secondary button-sm" href="${pageContext.request.contextPath}/student/records#record-${appointment.recordId}">
                                        查看记录 <i data-lucide="arrow-right"></i>
                                    </a>
                                </c:if>
                                <c:if test="${appointment.completed}">
                                    <a class="button button-ghost button-sm"
                                       href="${pageContext.request.contextPath}/student/feedback?appointmentId=${appointment.id}">
                                        <i data-lucide="star"></i>
                                        <c:out value="${appointment.hasFeedback ? '查看评价' : '评价咨询'}"/>
                                    </a>
                                </c:if>
                            </div>
                        </article>
                    </c:forEach>
                </div>
                <div id="studentAppointmentFilterEmpty" class="panel empty-state filter-empty" hidden>
                    <span><i data-lucide="calendar-search"></i></span>
                    <h3>这个状态下没有预约</h3>
                    <p>切换其他状态，查看对应的预约记录。</p>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
