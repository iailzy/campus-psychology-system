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

        <div class="dashboard-layout">
            <div class="dashboard-main">
                <section class="care-hero">
                    <div class="care-hero-content">
                        <div>
                            <span class="eyebrow-light"><i data-lucide="coffee"></i> 咨询师工作台</span>
                            <h2>在倾听别人之前，<br>也给自己留一点呼吸。</h2>
                            <p>今天有 <c:out value="${stats.todayAppointments}"/> 次已确认咨询、<c:out value="${stats.pendingAppointments}"/> 条待审核预约在等待你。</p>
                        </div>
                        <a class="button" href="${pageContext.request.contextPath}/counselor/appointments">
                            <i data-lucide="calendar-range"></i> 查看今日日程
                        </a>
                    </div>
                </section>

                <section class="stat-grid">
                    <div class="stat-card">
                        <span class="stat-icon"><i data-lucide="calendar-clock"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.pendingAppointments}"/></strong>
                            <span>待审核预约</span>
                        </span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-icon apricot"><i data-lucide="sun-medium"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.todayAppointments}"/></strong>
                            <span>今日咨询</span>
                        </span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-icon sky"><i data-lucide="message-circle-heart"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.treeHoleReplies}"/></strong>
                            <span>树洞回应</span>
                        </span>
                    </div>
                </section>

                <section>
                    <div class="section-heading">
                        <div>
                            <h2>等待你的回应</h2>
                            <p>请关注来访者的预约时间和表达内容。</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/counselor/appointments">
                            全部预约 <i data-lucide="arrow-up-right"></i>
                        </a>
                    </div>
                    <div class="panel">
                        <div class="panel-body">
                            <c:choose>
                                <c:when test="${empty pendingAppointments}">
                                    <div class="empty-state" style="padding: 20px;">
                                        <span><i data-lucide="check-check"></i></span>
                                        <h3>待审核预约已经处理完了</h3>
                                        <p>新的预约会在这里出现。</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="worklist">
                                        <c:forEach items="${pendingAppointments}" var="appointment" end="3">
                                            <article class="worklist-item">
                                                <span class="appointment-date-block">
                                                    <strong><c:out value="${fn:substring(appointment.appointmentDate, 8, 10)}"/></strong>
                                                    <span><c:out value="${fn:substring(appointment.appointmentDate, 5, 7)}"/>月</span>
                                                </span>
                                                <div class="worklist-copy">
                                                    <strong><c:out value="${appointment.studentName}"/> · <c:out value="${appointment.timeSlot}"/></strong>
                                                    <p><c:out value="${appointment.reason}"/></p>
                                                    <span class="mood-badge"><c:out value="${appointment.studentNo}"/></span>
                                                    <div class="quick-review">
                                                        <form action="${pageContext.request.contextPath}/counselor/appointment/review" method="post">
                                                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="appointmentId" value="${appointment.id}">
                                                            <input type="hidden" name="action" value="approve">
                                                            <button class="button button-secondary" type="submit">确认</button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/counselor/appointment/review" method="post">
                                                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                            <input type="hidden" name="appointmentId" value="${appointment.id}">
                                                            <input type="hidden" name="action" value="reject">
                                                            <input type="hidden" name="reviewNote" value="当前时段暂不可用，请选择其他时间。">
                                                            <button class="button button-ghost" type="submit">退回</button>
                                                        </form>
                                                    </div>
                                                </div>
                                            </article>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </section>

                <section>
                    <div class="section-heading">
                        <div>
                            <h2>树洞里的声音</h2>
                            <p>一句稳妥而温暖的回应，也许就是一次支持。</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/counselor/treehole">
                            前往回应 <i data-lucide="arrow-up-right"></i>
                        </a>
                    </div>
                    <div class="stack">
                        <c:forEach items="${recentPosts}" var="post">
                            <a class="tree-preview" href="${pageContext.request.contextPath}/counselor/treehole#post-${post.id}">
                                <p><c:out value="${post.content}"/></p>
                                <div class="tree-preview-meta">
                                    <span class="mood-badge"><c:out value="${post.mood}"/></span>
                                    <span><c:out value="${post.alias}"/></span>
                                    <span>·</span>
                                    <span><c:out value="${post.replyCount}"/> 条回应</span>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </section>
            </div>

            <aside class="dashboard-rail">
                <section class="panel">
                    <div class="panel-body">
                        <div class="today-date">
                            <div class="today-date-copy">
                                <span class="today-label">今天</span>
                                <strong><c:out value="${todayLabel}"/></strong>
                            </div>
                            <span><c:out value="${todayWeekday}"/><br>保持自己的节奏</span>
                        </div>
                        <c:choose>
                            <c:when test="${not empty upcoming}">
                                <div class="rail-section-label">
                                    <i data-lucide="calendar-clock"></i>
                                    下一次咨询
                                </div>
                                <div class="appointment-summary">
                                    <span class="avatar avatar-sm tone-apricot"><c:out value="${upcoming.studentName.substring(0, 1)}"/></span>
                                    <div class="appointment-summary-copy">
                                        <div class="cluster">
                                            <h3><c:out value="${upcoming.studentName}"/></h3>
                                            <span class="status-badge ${upcoming.statusCss}"><c:out value="${upcoming.statusLabel}"/></span>
                                        </div>
                                        <p>
                                            <span class="appointment-date-chip"><c:out value="${upcoming.dateLabel}"/></span>
                                            <c:out value="${upcoming.timeSlot}"/>
                                        </p>
                                    </div>
                                </div>
                                <div class="appointment-note" style="margin-top: 14px;">
                                    <c:out value="${upcoming.reason}"/>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="muted-box">近期没有已确认的咨询安排</div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>今日提醒</h3>
                            <p>让每次咨询都有清晰的边界</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <ul class="tree-rules">
                            <li><i data-lucide="clock-3"></i><span>提前 10 分钟查看预约信息，留出状态切换时间。</span></li>
                            <li><i data-lucide="shield-check"></i><span>咨询记录仅用于专业服务，不公开来访者身份。</span></li>
                            <li><i data-lucide="message-circle-heart"></i><span>树洞回应聚焦感受与支持，不进行远程诊断。</span></li>
                            <li><i data-lucide="life-buoy"></i><span>遇到高风险表达时，及时联系中心负责人协同处理。</span></li>
                        </ul>
                    </div>
                </section>

                <a class="safety-card" href="${pageContext.request.contextPath}/counselor/assessments"
                   style="display: block; text-decoration: none;">
                    <h3><i data-lucide="heart-pulse"></i> 测评风险关注</h3>
                    <p>当前有 <strong><c:out value="${stats.highRiskAssessments}"/></strong> 条偏高或严重风险测评，请结合预约与线下流程持续关注。</p>
                    <span class="section-link">查看测评记录 <i data-lucide="arrow-up-right"></i></span>
                </a>

                <div class="quote-block">
                    <p>“稳定的陪伴，不是替对方解决一切，<br>而是让 TA 知道不必独自面对。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
