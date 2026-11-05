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

        <div class="info-banner warm">
            <i data-lucide="shield-alert"></i>
            <span>审核重点：识别联系方式泄露、攻击性表达、自伤/伤人风险与不适宜公开的内容。遇到明确风险时，请同步联系心理中心负责人。</span>
        </div>

        <div class="section-heading">
            <div>
                <h2>匿名内容审核</h2>
                <p>审核通过后，内容才会出现在学生与咨询师树洞页面。</p>
            </div>
            <span class="soft-badge"><i data-lucide="clock-alert"></i> <c:out value="${pendingCount}"/> 条待处理</span>
        </div>

        <div class="filter-tabs">
            <a class="filter-tab ${status == 'PENDING' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/treehole?status=PENDING">
                待审核 <span class="count"><c:out value="${pendingCount}"/></span>
            </a>
            <a class="filter-tab ${status == 'APPROVED' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/treehole?status=APPROVED">
                已发布 <span class="count"><c:out value="${approvedCount}"/></span>
            </a>
            <a class="filter-tab ${status == 'REJECTED' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/treehole?status=REJECTED">
                未通过 <span class="count"><c:out value="${rejectedCount}"/></span>
            </a>
            <a class="filter-tab ${status == 'ALL' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/treehole?status=ALL">
                全部 <span class="count"><c:out value="${allCount}"/></span>
            </a>
        </div>

        <c:choose>
            <c:when test="${empty posts}">
                <div class="panel empty-state">
                    <span><i data-lucide="shield-check"></i></span>
                    <h3>这里已经处理完了</h3>
                    <p>当前筛选条件下没有树洞内容。</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="moderation-grid">
                    <c:forEach items="${posts}" var="post">
                        <article class="moderation-card">
                            <div class="moderation-card-head">
                                <span><c:out value="${post.alias}"/> · <c:out value="${post.createdAt}"/></span>
                                <span class="status-badge ${post.statusCss}"><c:out value="${post.statusLabel}"/></span>
                            </div>
                            <div class="moderation-content"><c:out value="${post.content}"/></div>
                            <div class="cluster" style="margin-bottom: 10px;">
                                <span class="mood-badge"><c:out value="${post.mood}"/></span>
                                <span class="muted text-small"><c:out value="${post.supportCount}"/> 次抱抱</span>
                                <span class="muted text-small"><c:out value="${post.replyCount}"/> 条回应</span>
                            </div>
                            <c:if test="${post.status == 'PENDING'}">
                                <div class="moderation-actions">
                                    <form action="${pageContext.request.contextPath}/admin/treehole" method="post">
                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="postId" value="${post.id}">
                                        <input type="hidden" name="action" value="approve">
                                        <button class="button button-primary button-sm" type="submit">
                                            <i data-lucide="check"></i> 审核通过
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/treehole" method="post">
                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="postId" value="${post.id}">
                                        <input type="hidden" name="action" value="reject">
                                        <button class="button button-ghost button-sm" type="submit"
                                                data-confirm="确定驳回这条树洞内容吗？">
                                            <i data-lucide="x"></i> 驳回
                                        </button>
                                    </form>
                                </div>
                            </c:if>
                        </article>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
