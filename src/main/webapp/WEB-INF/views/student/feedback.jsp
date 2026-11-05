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

        <div class="feedback-layout">
            <section class="panel">
                <div class="panel-header">
                    <div>
                        <h2><c:out value="${empty feedback ? '这次咨询，感觉怎么样？' : '你的咨询评价'}"/></h2>
                        <p>评价采用匿名汇总方式展示，不会影响后续预约。</p>
                    </div>
                    <span class="soft-badge"><i data-lucide="message-square-heart"></i> 服务反馈</span>
                </div>
                <div class="panel-body">
                    <form class="feedback-form" action="${pageContext.request.contextPath}/student/feedback" method="post">
                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="appointmentId" value="${appointment.id}">

                        <div class="feedback-intro">
                            <span class="avatar avatar-lg tone-apricot"><c:out value="${appointment.counselorName.substring(0, 1)}"/></span>
                            <div>
                                <h3><c:out value="${appointment.counselorName}"/> 咨询师</h3>
                                <p><c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/> · 已完成</p>
                            </div>
                        </div>

                        <div class="field">
                            <span>咨询满意度</span>
                            <div class="rating-options">
                                <label class="rating-option">
                                    <input type="radio" name="rating" value="1" ${feedback.rating == 1 ? 'checked' : ''} required>
                                    <i data-lucide="star"></i>
                                    <strong>1 星</strong>
                                    <small>需要改善</small>
                                </label>
                                <label class="rating-option">
                                    <input type="radio" name="rating" value="2" ${feedback.rating == 2 ? 'checked' : ''}>
                                    <i data-lucide="star"></i>
                                    <strong>2 星</strong>
                                    <small>一般</small>
                                </label>
                                <label class="rating-option">
                                    <input type="radio" name="rating" value="3" ${feedback.rating == 3 ? 'checked' : ''}>
                                    <i data-lucide="star"></i>
                                    <strong>3 星</strong>
                                    <small>还可以</small>
                                </label>
                                <label class="rating-option">
                                    <input type="radio" name="rating" value="4" ${feedback.rating == 4 ? 'checked' : ''}>
                                    <i data-lucide="star"></i>
                                    <strong>4 星</strong>
                                    <small>满意</small>
                                </label>
                                <label class="rating-option">
                                    <input type="radio" name="rating" value="5" ${feedback.rating == 5 ? 'checked' : ''}>
                                    <i data-lucide="star"></i>
                                    <strong>5 星</strong>
                                    <small>非常满意</small>
                                </label>
                            </div>
                        </div>

                        <label class="field">
                            <span>想补充的话</span>
                            <textarea name="comment" maxlength="1000" data-character-count="feedbackCount"
                                      placeholder="可以写下这次咨询中让你感到有帮助的部分，或希望改进的体验。"><c:out value="${feedback.comment}"/></textarea>
                            <div id="feedbackCount" class="character-count">0 / 1000</div>
                        </label>

                        <div class="form-note">
                            <i data-lucide="shield-check"></i>
                            <span>评价默认匿名汇总展示。若涉及安全或服务投诉，请联系心理健康中心进一步反馈。</span>
                        </div>

                        <div class="cluster" style="justify-content: flex-end;">
                            <a class="button button-ghost" href="${pageContext.request.contextPath}/student/appointments">返回预约</a>
                            <button class="button button-primary" type="submit">
                                <i data-lucide="send"></i> <c:out value="${empty feedback ? '提交评价' : '更新评价'}"/>
                            </button>
                        </div>
                    </form>
                </div>
            </section>

            <aside class="record-context-card">
                <h3>预约信息</h3>
                <p>仅可评价已经完成的咨询</p>
                <div class="context-row"><span>咨询师</span><strong><c:out value="${appointment.counselorName}"/></strong></div>
                <div class="context-row"><span>咨询日期</span><strong><c:out value="${appointment.appointmentDate}"/></strong></div>
                <div class="context-row"><span>咨询时段</span><strong><c:out value="${appointment.timeSlot}"/></strong></div>
                <div class="context-row"><span>预约状态</span><strong><c:out value="${appointment.statusLabel}"/></strong></div>
                <div class="context-reason">
                    <strong style="display: block; margin-bottom: 4px; color: var(--ink);">预约时写下的话</strong>
                    <c:out value="${appointment.reason}"/>
                </div>
                <c:if test="${not empty feedback}">
                    <p class="form-note" style="margin-top: 16px;">
                        <i data-lucide="clock-3"></i>
                        <span>上次评价于 <c:out value="${feedback.createdAt}"/>，本次提交将更新评价。</span>
                    </p>
                </c:if>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
