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
            <span>咨询记录属于专业服务档案。请只记录与咨询目标相关的必要信息，并谨慎选择是否向学生开放摘要。</span>
        </div>

        <div class="record-form-layout">
            <section class="panel">
                <div class="panel-header">
                    <div>
                        <h2>咨询过程记录</h2>
                        <p>保存后，本次预约将标记为“已完成”。</p>
                    </div>
                    <span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span>
                </div>
                <div class="panel-body">
                    <form class="booking-form" action="${pageContext.request.contextPath}/counselor/record" method="post">
                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                        <input type="hidden" name="appointmentId" value="${appointment.id}">

                        <label class="field">
                            <span>咨询摘要</span>
                            <textarea name="summary" maxlength="1200" data-character-count="summaryCount"
                                      placeholder="记录来访者带来的议题、主要叙述与咨询过程。" required><c:out value="${record.summary}"/></textarea>
                            <div id="summaryCount" class="character-count">0 / 1200</div>
                        </label>

                        <label class="field">
                            <span>状态评估</span>
                            <textarea name="assessment" maxlength="1200" data-character-count="assessmentCount"
                                      placeholder="记录当前情绪、认知与行为状态，避免使用标签化判断。"><c:out value="${record.assessment}"/></textarea>
                            <div id="assessmentCount" class="character-count">0 / 1200</div>
                        </label>

                        <label class="field">
                            <span>建议与练习</span>
                            <textarea name="suggestion" maxlength="1200" data-character-count="suggestionCount"
                                      placeholder="写下与来访者共同讨论的下一步、练习或资源。"><c:out value="${record.suggestion}"/></textarea>
                            <div id="suggestionCount" class="character-count">0 / 1200</div>
                        </label>

                        <label class="field">
                            <span>后续关注</span>
                            <textarea name="followUp" maxlength="600" data-character-count="followUpCount"
                                      placeholder="例如：两周后回访；若睡眠持续受影响，建议进一步评估。"><c:out value="${record.followUp}"/></textarea>
                            <div id="followUpCount" class="character-count">0 / 600</div>
                        </label>

                        <label class="toggle-field">
                            <input type="checkbox" name="visibleToStudent" value="true" ${record == null || record.visibleToStudent ? 'checked' : ''}>
                            <span>
                                <strong>向学生开放记录摘要</strong>
                                <small>学生只能看到本页摘要、评估、建议与后续关注，不会看到内部账号信息。</small>
                            </span>
                        </label>

                        <div class="cluster" style="justify-content: flex-end;">
                            <a class="button button-ghost" href="${pageContext.request.contextPath}/counselor/appointments">返回</a>
                            <button class="button button-primary" type="submit">
                                <i data-lucide="save"></i> 保存并完成咨询
                            </button>
                        </div>
                    </form>
                </div>
            </section>

            <aside class="record-context-card">
                <h3>本次咨询信息</h3>
                <p>请确认来访者与预约时间</p>
                <div class="context-row"><span>来访学生</span><strong><c:out value="${appointment.studentName}"/></strong></div>
                <div class="context-row"><span>学号</span><strong><c:out value="${appointment.studentNo}"/></strong></div>
                <div class="context-row"><span>咨询时间</span><strong><c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/></strong></div>
                <div class="context-row"><span>预约状态</span><strong><c:out value="${appointment.statusLabel}"/></strong></div>
                <div class="context-reason">
                    <strong style="display: block; margin-bottom: 4px; color: var(--ink);">预约时写下的话</strong>
                    <c:out value="${appointment.reason}"/>
                </div>
                <p class="form-note" style="margin-top: 16px;">
                    <i data-lucide="info"></i>
                    <span>如遇到危机风险，请同时按照学校心理危机干预流程完成线下报告。</span>
                </p>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
