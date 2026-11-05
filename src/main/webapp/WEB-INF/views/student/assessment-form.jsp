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
        <div class="assessment-form-layout">
            <section>
                <div class="assessment-intro">
                    <span class="assessment-icon sage"><i data-lucide="heart-pulse"></i></span>
                    <div>
                        <span class="page-kicker"><c:out value="${definition.subtitle}"/></span>
                        <h2><c:out value="${definition.title}"/></h2>
                        <p><c:out value="${definition.description}"/></p>
                    </div>
                </div>

                <c:if test="${not empty error}">
                    <div class="form-alert" role="alert">
                        <i data-lucide="circle-alert"></i>
                        <span><c:out value="${error}"/></span>
                    </div>
                </c:if>

                <form class="assessment-form" action="${pageContext.request.contextPath}/student/assessment" method="post">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="type" value="${definition.type}">

                    <c:forEach items="${definition.questions}" var="question" varStatus="questionStatus">
                        <fieldset class="assessment-question">
                            <legend>
                                <span><c:out value="${questionStatus.index + 1}"/></span>
                                <c:out value="${question}"/>
                            </legend>
                            <div class="assessment-options">
                                <c:forEach items="${options}" var="option" varStatus="optionStatus">
                                    <label class="assessment-option">
                                        <input type="radio"
                                               name="q${questionStatus.index + 1}"
                                               value="${optionStatus.index}"
                                               ${not empty selectedAnswers and selectedAnswers[questionStatus.index] == optionStatus.index ? 'checked' : ''}
                                               required>
                                        <span><c:out value="${option}"/></span>
                                    </label>
                                </c:forEach>
                            </div>
                        </fieldset>
                    </c:forEach>

                    <label class="toggle-field">
                        <input type="checkbox" name="consent" value="true" required>
                        <span>
                            <strong>我已阅读并理解测评说明</strong>
                            <small>我理解结果只用于风险筛查，不替代专业诊断；如出现紧急风险，我会优先寻求线下帮助。</small>
                        </span>
                    </label>

                    <div class="assessment-submit">
                        <a class="button button-ghost" href="${pageContext.request.contextPath}/student/assessments">暂不测评</a>
                        <button class="button button-primary" type="submit">
                            提交并查看结果 <i data-lucide="arrow-right"></i>
                        </button>
                    </div>
                </form>
            </section>

            <aside class="assessment-aside">
                <div class="safety-card">
                    <h3><i data-lucide="life-buoy"></i> 需要立即帮助？</h3>
                    <p>如果你有伤害自己或他人的想法，请立即联系辅导员、身边可信任的人或急救服务。</p>
                    <a href="tel:120"><i data-lucide="phone-call"></i> 急救电话 120</a>
                    <a href="tel:12356" style="margin-top: 7px;"><i data-lucide="headphones"></i> 心理援助热线 12356</a>
                </div>
                <div class="panel">
                    <div class="panel-body">
                        <ul class="tree-rules">
                            <li><i data-lucide="clock-3"></i><span>回顾过去两周，而不是只考虑今天。</span></li>
                            <li><i data-lucide="check"></i><span>选择最接近真实情况的选项，没有“正确答案”。</span></li>
                            <li><i data-lucide="lock-keyhole"></i><span>结果仅你与心理中心专业人员可见。</span></li>
                        </ul>
                    </div>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
