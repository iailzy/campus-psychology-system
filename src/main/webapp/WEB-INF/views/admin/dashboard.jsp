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
                <h2>今天的服务运行状态</h2>
                <p><c:out value="${todayLabel}"/> · 心理健康中心</p>
            </div>
            <div class="cluster">
                <span class="soft-badge"><i data-lucide="activity"></i> 服务运行正常</span>
                <a class="button button-secondary button-sm" href="${pageContext.request.contextPath}/admin/treehole">
                    <i data-lucide="shield-check"></i> 处理待审核
                </a>
            </div>
        </div>

        <section class="admin-stat-grid" aria-label="平台核心数据">
            <article class="admin-stat-card">
                <div class="admin-stat-top">
                    <span><i data-lucide="graduation-cap"></i></span>
                    <span class="trend">学生用户</span>
                </div>
                <strong><c:out value="${stats.totalStudents}"/></strong>
                <p>当前注册学生账号</p>
            </article>
            <article class="admin-stat-card">
                <div class="admin-stat-top">
                    <span><i data-lucide="calendar-days"></i></span>
                    <span class="trend">全部预约</span>
                </div>
                <strong><c:out value="${stats.totalAppointments}"/></strong>
                <p>累计预约记录</p>
            </article>
            <article class="admin-stat-card">
                <div class="admin-stat-top">
                    <span><i data-lucide="clock-alert"></i></span>
                    <span class="trend">待处理</span>
                </div>
                <strong><c:out value="${stats.pendingAppointments + stats.pendingTreeHoles}"/></strong>
                <p>预约与树洞待审核</p>
            </article>
            <article class="admin-stat-card">
                <div class="admin-stat-top">
                    <span><i data-lucide="trees"></i></span>
                    <span class="trend">公开树洞</span>
                </div>
                <strong><c:out value="${stats.postedTreeHoles}"/></strong>
                <p>已发布匿名心事</p>
            </article>
        </section>

        <div class="admin-main-grid" style="margin-top: 22px;">
            <div class="dashboard-main">
                <section class="panel metric-panel">
                    <div class="section-heading">
                        <div>
                            <h2>预约服务构成</h2>
                            <p>从预约状态观察服务流转情况。</p>
                        </div>
                        <span class="soft-badge"><c:out value="${stats.totalCounselors}"/> 位在岗咨询师</span>
                    </div>
                    <div class="metric-list">
                        <div class="metric-row">
                            <span>待审核</span>
                            <div class="progress-track">
                                <div class="progress-fill apricot" style="width: ${stats.totalAppointments > 0 ? stats.pendingAppointments * 100 / stats.totalAppointments : 0}%"></div>
                            </div>
                            <strong><c:out value="${stats.pendingAppointments}"/></strong>
                        </div>
                        <div class="metric-row">
                            <span>已完成</span>
                            <div class="progress-track">
                                <div class="progress-fill" style="width: ${stats.totalAppointments > 0 ? stats.completedAppointments * 100 / stats.totalAppointments : 0}%"></div>
                            </div>
                            <strong><c:out value="${stats.completedAppointments}"/></strong>
                        </div>
                        <div class="metric-row">
                            <span>今日到访</span>
                            <div class="progress-track">
                                <div class="progress-fill sky" style="width: ${stats.totalAppointments > 0 ? stats.activeToday * 100 / stats.totalAppointments : 0}%"></div>
                            </div>
                            <strong><c:out value="${stats.activeToday}"/></strong>
                        </div>
                        <div class="metric-row">
                            <span>树洞公开率</span>
                            <div class="progress-track">
                                <div class="progress-fill sage-light" style="width: ${stats.postedTreeHoles + stats.pendingTreeHoles > 0 ? stats.postedTreeHoles * 100 / (stats.postedTreeHoles + stats.pendingTreeHoles) : 0}%"></div>
                            </div>
                            <strong><c:out value="${stats.postedTreeHoles}"/></strong>
                        </div>
                        <div class="metric-row">
                            <span>咨询满意度</span>
                            <div class="progress-track">
                                <div class="progress-fill apricot" style="width: ${stats.averageRating * 20}%"></div>
                            </div>
                            <strong><c:out value="${stats.averageRatingText}"/></strong>
                        </div>
                        <div class="metric-row">
                            <span>高风险测评</span>
                            <div class="progress-track">
                                <div class="progress-fill" style="width: ${stats.highRiskAssessments >= 10 ? 100 : stats.highRiskAssessments * 10}%"></div>
                            </div>
                            <strong><c:out value="${stats.highRiskAssessments}"/></strong>
                        </div>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2>最近预约</h2>
                            <p>最新提交的咨询预约记录</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/admin/appointments">
                            查看全部 <i data-lucide="arrow-up-right"></i>
                        </a>
                    </div>
                    <div class="panel-body">
                        <c:choose>
                            <c:when test="${empty recentAppointments}">
                                <div class="muted-box">暂无预约记录</div>
                            </c:when>
                            <c:otherwise>
                                <div class="activity-list">
                                    <c:forEach items="${recentAppointments}" var="appointment">
                                        <div class="activity-item">
                                            <span class="activity-dot ${appointment.status == 'PENDING' ? 'apricot' : ''}"></span>
                                            <div class="activity-copy">
                                                <strong><c:out value="${appointment.studentName}"/> 预约 <c:out value="${appointment.counselorName}"/></strong>
                                                <span><c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/> · <c:out value="${appointment.statusLabel}"/></span>
                                            </div>
                                            <span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>

            <aside class="dashboard-rail">
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>树洞待审核</h3>
                            <p><c:out value="${stats.pendingTreeHoles}"/> 条内容等待安全审核</p>
                        </div>
                        <a class="section-link" href="${pageContext.request.contextPath}/admin/treehole">去处理</a>
                    </div>
                    <div class="panel-body">
                        <c:choose>
                            <c:when test="${empty pendingPosts}">
                                <div class="muted-box">所有树洞内容均已处理</div>
                            </c:when>
                            <c:otherwise>
                                <div class="stack">
                                    <c:forEach items="${pendingPosts}" var="post" end="2">
                                        <div class="tree-preview">
                                            <p><c:out value="${post.content}"/></p>
                                            <div class="tree-preview-meta">
                                                <span class="mood-badge"><c:out value="${post.mood}"/></span>
                                                <span><c:out value="${post.createdAt}"/></span>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>系统状态</h3>
                            <p>核心服务运行情况</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <div class="activity-list">
                            <div class="activity-item">
                                <span class="activity-dot"></span>
                                <div class="activity-copy"><strong>数据库连接</strong><span>MySQL 8.0 · 运行正常</span></div>
                            </div>
                            <div class="activity-item">
                                <span class="activity-dot"></span>
                                <div class="activity-copy"><strong>咨询预约</strong><span>预约、审核与记录服务可用</span></div>
                            </div>
                            <div class="activity-item">
                                <span class="activity-dot"></span>
                                <div class="activity-copy"><strong>匿名树洞</strong><span>发布与内容审核服务可用</span></div>
                            </div>
                        </div>
                        <div class="muted-box" style="margin-top: 12px;">
                            咨询服务平均评分：<strong><c:out value="${stats.averageRatingText}"/></strong>
                        </div>
                    </div>
                </section>

                <div class="quote-block">
                    <p>“好的支持系统，<br>让每一次求助都被稳稳接住。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
