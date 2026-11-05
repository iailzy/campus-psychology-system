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

        <div class="info-banner">
            <i data-lucide="eye"></i>
            <span>管理员可查看预约流转状态用于服务管理与统计，不展示咨询记录正文。请遵守最小必要原则使用数据。</span>
        </div>

        <div class="section-heading">
            <div>
                <h2>全部预约记录</h2>
                <p>共 <c:out value="${appointments.size()}"/> 条预约，按待处理优先排序。</p>
            </div>
        </div>

        <div class="filter-tabs" data-filter-target=".data-table tbody tr"
             data-filter-empty="#adminAppointmentFilterEmpty">
            <button type="button" class="filter-tab active" data-filter="ALL">全部</button>
            <button type="button" class="filter-tab" data-filter="PENDING">待审核</button>
            <button type="button" class="filter-tab" data-filter="APPROVED">已确认</button>
            <button type="button" class="filter-tab" data-filter="COMPLETED">已完成</button>
            <button type="button" class="filter-tab" data-filter="REJECTED">未通过</button>
            <button type="button" class="filter-tab" data-filter="CANCELLED">已取消</button>
        </div>

        <c:choose>
            <c:when test="${empty appointments}">
                <div class="panel empty-state">
                    <span><i data-lucide="calendar-days"></i></span>
                    <h3>暂无预约记录</h3>
                    <p>学生提交预约后，记录会出现在这里。</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-shell">
                    <table class="data-table">
                        <thead>
                        <tr>
                            <th>学生</th>
                            <th>咨询师</th>
                            <th>预约时间</th>
                            <th>预约内容</th>
                            <th>状态</th>
                            <th>提交时间</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${appointments}" var="appointment">
                            <tr data-status="${appointment.status}">
                                <td>
                                    <div class="table-person">
                                        <span class="avatar avatar-xs tone-sage"><c:out value="${appointment.studentName.substring(0, 1)}"/></span>
                                        <span class="table-person-copy">
                                            <strong><c:out value="${appointment.studentName}"/></strong>
                                            <span><c:out value="${appointment.studentNo}"/></span>
                                        </span>
                                    </div>
                                </td>
                                <td><c:out value="${appointment.counselorName}"/></td>
                                <td><c:out value="${appointment.appointmentDate}"/><br><span class="muted"><c:out value="${appointment.timeSlot}"/></span></td>
                                <td><span class="table-reason"><c:out value="${appointment.reason}"/></span></td>
                                <td><span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span></td>
                                <td><c:out value="${appointment.createdAt}"/></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
                <div id="adminAppointmentFilterEmpty" class="panel empty-state filter-empty" hidden>
                    <span><i data-lucide="calendar-search"></i></span>
                    <h3>这个状态下没有预约</h3>
                    <p>切换其他状态，查看平台不同阶段的预约记录。</p>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
