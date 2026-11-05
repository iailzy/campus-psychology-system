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
                <h2>预约审核与日程</h2>
                <p>确认前请留意时段冲突；完成咨询后填写记录。</p>
            </div>
            <span class="soft-badge"><i data-lucide="calendar-range"></i> 共 <c:out value="${appointments.size()}"/> 条预约</span>
        </div>

        <div class="filter-tabs" data-filter-target=".appointment-list .appointment-item"
             data-filter-empty="#counselorAppointmentFilterEmpty">
            <button type="button" class="filter-tab active" data-filter="ALL">全部</button>
            <button type="button" class="filter-tab" data-filter="PENDING">待审核</button>
            <button type="button" class="filter-tab" data-filter="APPROVED">已确认</button>
            <button type="button" class="filter-tab" data-filter="COMPLETED">已完成</button>
            <button type="button" class="filter-tab" data-filter="REJECTED">未通过</button>
        </div>

        <c:choose>
            <c:when test="${empty appointments}">
                <div class="panel empty-state">
                    <span><i data-lucide="calendar-heart"></i></span>
                    <h3>暂时没有预约</h3>
                    <p>学生提交预约后，会在这里等待你的审核。</p>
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
                                    <h3><c:out value="${appointment.studentName}"/></h3>
                                    <span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span>
                                </div>
                                <p><c:out value="${appointment.reason}"/></p>
                                <div class="appointment-meta">
                                    <span><i data-lucide="badge-check"></i> <c:out value="${appointment.studentNo}"/></span>
                                    <span><i data-lucide="clock-3"></i> <c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/></span>
                                    <span><i data-lucide="calendar-clock"></i> <c:out value="${appointment.createdAt}"/></span>
                                </div>
                                <c:if test="${not empty appointment.reviewNote}">
                                    <div class="appointment-note"><strong>审核说明：</strong> <c:out value="${appointment.reviewNote}"/></div>
                                </c:if>
                            </div>
                            <div class="appointment-actions">
                                <c:choose>
                                    <c:when test="${appointment.status == 'PENDING'}">
                                        <form class="review-form" action="${pageContext.request.contextPath}/counselor/appointment/review" method="post">
                                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="appointmentId" value="${appointment.id}">
                                            <input type="text" name="reviewNote" maxlength="500" placeholder="审核说明（可选）">
                                            <div class="cluster">
                                                <button class="button button-primary button-sm" type="submit" name="action" value="approve">确认预约</button>
                                                <button class="button button-ghost button-sm" type="submit" name="action" value="reject">退回</button>
                                            </div>
                                        </form>
                                    </c:when>
                                    <c:when test="${appointment.status == 'APPROVED'}">
                                        <a class="button button-secondary button-sm" href="${pageContext.request.contextPath}/counselor/record?appointmentId=${appointment.id}">
                                            <i data-lucide="notebook-pen"></i> 填写记录
                                        </a>
                                    </c:when>
                                    <c:when test="${appointment.status == 'COMPLETED'}">
                                        <a class="button button-ghost button-sm" href="${pageContext.request.contextPath}/counselor/record?appointmentId=${appointment.id}">
                                            <i data-lucide="file-pen-line"></i> <c:out value="${empty appointment.recordId ? '补填记录' : '查看记录'}"/>
                                        </a>
                                        <c:if test="${appointment.hasFeedback}">
                                            <span class="mood-badge">
                                                <i data-lucide="star"></i>
                                                <c:out value="${appointment.feedbackRating}"/>.0
                                            </span>
                                        </c:if>
                                    </c:when>
                                </c:choose>
                            </div>
                        </article>
                    </c:forEach>
                </div>
                <div id="counselorAppointmentFilterEmpty" class="panel empty-state filter-empty" hidden>
                    <span><i data-lucide="calendar-search"></i></span>
                    <h3>这个状态下没有预约</h3>
                    <p>切换其他状态，查看不同阶段的咨询安排。</p>
                </div>
            </c:otherwise>
        </c:choose>

        <c:if test="${not empty records}">
            <section style="margin-top: 28px;">
                <div class="section-heading">
                    <div>
                        <h2>最近咨询记录</h2>
                        <p>仅你和心理中心内部可查看完整记录。</p>
                    </div>
                </div>
                <div class="table-shell">
                    <table class="data-table">
                        <thead>
                        <tr>
                            <th>来访学生</th>
                            <th>咨询日期</th>
                            <th>记录摘要</th>
                            <th>开放给学生</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${records}" var="record">
                            <tr>
                                <td>
                                    <div class="table-person">
                                        <span class="avatar avatar-xs tone-sage"><c:out value="${fn:substring(record.studentName, 0, 1)}"/></span>
                                        <span class="table-person-copy">
                                            <strong><c:out value="${record.studentName}"/></strong>
                                            <span><c:out value="${record.createdAt}"/></span>
                                        </span>
                                    </div>
                                </td>
                                <td><c:out value="${record.appointmentDate}"/></td>
                                <td><span class="table-reason"><c:out value="${record.summary}"/></span></td>
                                <td>
                                    <span class="status-dot ${record.visibleToStudent ? '' : 'disabled'}">
                                        <c:out value="${record.visibleToStudent ? '已开放' : '仅内部'}"/>
                                    </span>
                                </td>
                                <td>
                                    <a class="button button-ghost button-sm" href="${pageContext.request.contextPath}/counselor/record?appointmentId=${record.appointmentId}">编辑</a>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </section>
        </c:if>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
