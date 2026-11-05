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
                            <span class="eyebrow-light"><i data-lucide="sun-medium"></i> 今天的你，也值得被照顾</span>
                            <h2>给自己留一段<br>被认真倾听的时间。</h2>
                            <p>不必等到准备好一切才开始。无论是一件小事，还是缠绕很久的心事，都可以从一次预约开始。</p>
                        </div>
                        <a class="button" href="${pageContext.request.contextPath}/student/appointment">
                            <i data-lucide="calendar-plus"></i> 预约心理咨询
                        </a>
                    </div>
                </section>

                <section class="stat-grid" aria-label="我的心理支持数据">
                    <div class="stat-card">
                        <span class="stat-icon"><i data-lucide="calendar-clock"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.upcomingAppointments}"/></strong>
                            <span>待进行的预约</span>
                        </span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-icon apricot"><i data-lucide="notebook-pen"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.completedAppointments}"/></strong>
                            <span>已完成的咨询</span>
                        </span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-icon sky"><i data-lucide="trees"></i></span>
                        <span class="stat-copy">
                            <strong><c:out value="${stats.postedTreeHoles}"/></strong>
                            <span>树洞里的温暖回声</span>
                        </span>
                    </div>
                </section>

                <section>
                    <div class="section-heading">
                        <div>
                            <h2>下一次见面</h2>
                            <p>确认好时间，提前留一点从容给自己。</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/student/appointments">
                            全部预约 <i data-lucide="arrow-up-right"></i>
                        </a>
                    </div>

                    <c:choose>
                        <c:when test="${not empty upcoming}">
                            <article class="next-appointment">
                                <div class="appointment-summary">
                                    <div class="appointment-date-block">
                                        <strong><c:out value="${fn:substring(upcoming.appointmentDate, 8, 10)}"/></strong>
                                        <span><c:out value="${fn:substring(upcoming.appointmentDate, 5, 7)}"/>月</span>
                                    </div>
                                    <div class="appointment-summary-copy">
                                        <h3><c:out value="${upcoming.counselorName}"/> 咨询师</h3>
                                        <p><c:out value="${upcoming.timeSlot}"/> · 心理健康中心</p>
                                        <div class="cluster">
                                            <span class="status-badge ${upcoming.statusCss}"><c:out value="${upcoming.statusLabel}"/></span>
                                            <span class="mood-badge"><i data-lucide="map-pin"></i> 302 室</span>
                                        </div>
                                    </div>
                                    <a class="button button-secondary button-sm" href="${pageContext.request.contextPath}/student/appointments">
                                        查看详情 <i data-lucide="arrow-right"></i>
                                    </a>
                                </div>
                            </article>
                        </c:when>
                        <c:otherwise>
                            <div class="panel empty-state">
                                <span><i data-lucide="calendar-heart"></i></span>
                                <h3>近期没有待进行的预约</h3>
                                <p>当你想聊一聊时，心理中心一直在这里。</p>
                                <a class="button button-primary button-sm" href="${pageContext.request.contextPath}/student/appointment">看看咨询师</a>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>

                <section>
                    <div class="section-heading">
                        <div>
                            <h2>树洞里的片刻</h2>
                            <p>一些被看见、被回应的真实心情。</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/student/treehole">
                            走进树洞 <i data-lucide="arrow-up-right"></i>
                        </a>
                    </div>
                    <div class="stack">
                        <c:forEach items="${recentPosts}" var="post">
                            <a class="tree-preview" href="${pageContext.request.contextPath}/student/treehole#post-${post.id}">
                                <p><c:out value="${post.content}"/></p>
                                <div class="tree-preview-meta">
                                    <span class="mood-badge"><c:out value="${post.mood}"/></span>
                                    <span><c:out value="${post.alias}"/></span>
                                    <span>·</span>
                                    <span><c:out value="${post.createdAt}"/></span>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </section>
            </div>

            <aside class="dashboard-rail">
                <section class="mood-panel">
                    <h3>给此刻的心情一个名字</h3>
                    <p>不需要解释，选一个最接近的感受。</p>
                    <div class="mood-options">
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=平静">平静</a>
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=开心">开心</a>
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=焦虑">焦虑</a>
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=低落">低落</a>
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=孤单">孤单</a>
                        <a class="mood-option" href="${pageContext.request.contextPath}/student/treehole?mood=疲惫">疲惫</a>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>也许适合你的咨询师</h3>
                            <p>按你关心的方向认识他们</p>
                        </div>
                    </div>
                    <div class="panel-body counselor-mini-list">
                        <c:forEach items="${counselors}" var="counselor" varStatus="status" end="2">
                            <a class="counselor-mini" href="${pageContext.request.contextPath}/student/appointment">
                                <span class="avatar avatar-sm tone-${counselor.avatarTone}"><c:out value="${counselor.displayInitial}"/></span>
                                <span class="counselor-mini-copy">
                                    <strong><c:out value="${counselor.realName}"/></strong>
                                    <span><c:out value="${counselor.specialties}"/></span>
                                </span>
                                <i data-lucide="chevron-right"></i>
                            </a>
                        </c:forEach>
                    </div>
                </section>

                <section class="self-care-card">
                    <img src="${pageContext.request.contextPath}/assets/images/quiet-room.jpg" alt="安静明亮的心理咨询空间">
                    <div class="self-care-copy">
                        <span class="soft-badge">今日小练习</span>
                        <h3>把注意力带回身体</h3>
                        <p>用一分钟，慢慢感受脚落在地面的触感。</p>
                        <ul class="checklist">
                            <li><i data-lucide="check"></i><span>吸气 4 秒，停 2 秒</span></li>
                            <li><i data-lucide="check"></i><span>呼气 6 秒，重复 5 次</span></li>
                            <li><i data-lucide="check"></i><span>留意肩膀是否放松了一点</span></li>
                        </ul>
                    </div>
                </section>

                <div class="quote-block">
                    <p>“你不需要一直勇敢。<br>愿意求助，也是照顾自己的方式。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
