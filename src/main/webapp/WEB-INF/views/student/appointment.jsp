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
            <i data-lucide="shield-check"></i>
            <span>预约信息仅对你与所选咨询师可见。首次咨询前，咨询师会与你确认具体地点与注意事项。</span>
        </div>

        <div class="booking-layout">
            <section>
                <div class="section-heading">
                    <div>
                        <h2>选择一位咨询师</h2>
                        <p>不用确定该“怎么选”，先看看谁让你觉得安心。</p>
                    </div>
                    <span class="soft-badge"><i data-lucide="users-round"></i> <c:out value="${counselors.size()}"/> 位可预约</span>
                </div>
                <div class="counselor-grid">
                    <c:forEach items="${counselors}" var="counselor">
                        <article class="counselor-card">
                            <div class="counselor-card-head">
                                <span class="avatar avatar-lg tone-${counselor.avatarTone}"><c:out value="${counselor.displayInitial}"/></span>
                                <div>
                                    <h3><c:out value="${counselor.realName}"/></h3>
                                    <p><c:out value="${counselor.title}"/> · <c:out value="${counselor.experienceYears}"/> 年经验</p>
                                </div>
                            </div>
                            <p class="introduction"><c:out value="${counselor.introduction}"/></p>
                            <div class="tag-list">
                                <c:forEach items="${counselor.specialtyTags}" var="tag">
                                    <span class="tag"><c:out value="${tag}"/></span>
                                </c:forEach>
                            </div>
                            <div class="counselor-card-footer">
                                <span><i data-lucide="clock-3"></i> <c:out value="${counselor.availableWeekdays}"/></span>
                                <button class="button button-secondary button-sm counselor-select"
                                        type="button"
                                        data-counselor-id="${counselor.id}"
                                        data-counselor-name="${counselor.realName}"
                                        data-counselor-detail="${counselor.title} · ${counselor.office}"
                                        data-counselor-initial="${counselor.displayInitial}"
                                        data-counselor-tone="${counselor.avatarTone}">
                                    <span class="button-label">选择咨询师</span>
                                    <i data-lucide="arrow-up-right"></i>
                                </button>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </section>

            <aside class="booking-aside">
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2>填写预约信息</h2>
                            <p>提交后等待咨询师确认</p>
                        </div>
                        <span class="auth-icon"><i data-lucide="calendar-plus"></i></span>
                    </div>
                    <div class="panel-body">
                        <form id="bookingForm" class="booking-form"
                              action="${pageContext.request.contextPath}/student/appointment" method="post"
                              data-availability-url="${pageContext.request.contextPath}/student/appointment/availability">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <input id="selectedCounselorId" type="hidden" name="counselorId" value="" required>

                            <div class="selected-counselor">
                                <span id="selectedCounselorInitial" class="avatar avatar-sm tone-sage">心</span>
                                <div class="selected-counselor-copy">
                                    <strong id="selectedCounselorName">还没有选择咨询师</strong>
                                    <span id="selectedCounselorDetail">在左侧卡片中选择一位</span>
                                </div>
                            </div>

                            <label class="field">
                                <span>预约日期</span>
                                <span class="input-wrap">
                                    <i data-lucide="calendar-days"></i>
                                    <input type="date" name="appointmentDate" data-min-tomorrow required>
                                </span>
                            </label>

                            <div class="field">
                                <span>咨询时段</span>
                                <div class="time-grid">
                                    <label class="time-option"><input type="radio" name="timeSlot" value="09:00" required><span>09:00</span></label>
                                    <label class="time-option"><input type="radio" name="timeSlot" value="10:30"><span>10:30</span></label>
                                    <label class="time-option"><input type="radio" name="timeSlot" value="14:00"><span>14:00</span></label>
                                    <label class="time-option"><input type="radio" name="timeSlot" value="15:30"><span>15:30</span></label>
                                    <label class="time-option"><input type="radio" name="timeSlot" value="19:00"><span>19:00</span></label>
                                </div>
                                <p id="availabilityStatus" class="availability-status">
                                    选择咨询师和日期后，将显示已被占用的时段。
                                </p>
                            </div>

                            <label class="field">
                                <span>想聊些什么</span>
                                <textarea name="reason" maxlength="600" data-character-count="reasonCount"
                                          placeholder="可以只写一两句，比如最近最困扰你的感受或事情。" required></textarea>
                            </label>
                            <div id="reasonCount" class="character-count">0 / 600</div>

                            <p class="form-note">
                                <i data-lucide="lock-keyhole"></i>
                                <span>预约内容会严格保密。如遇紧急情况，请直接联系辅导员或拨打心理援助热线。</span>
                            </p>
                            <button class="button button-primary button-block" type="submit">
                                提交预约 <i data-lucide="send"></i>
                            </button>
                        </form>
                    </div>
                </section>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
