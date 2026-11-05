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

        <section class="tree-hole-head">
            <div>
                <h2>用一句回应，让 TA 知道被看见</h2>
                <p>回应会显示你的姓名与“心理中心”身份。请避免诊断、评判和过度承诺。</p>
            </div>
            <span class="tree-hole-head-icon"><i data-lucide="message-circle-heart"></i></span>
        </section>

        <div class="tree-layout">
            <div class="tree-feed">
                <c:choose>
                    <c:when test="${empty posts}">
                        <div class="panel empty-state">
                            <span><i data-lucide="wind"></i></span>
                            <h3>树洞里暂时没有已发布内容</h3>
                            <p>管理员审核通过后，匿名心事会出现在这里。</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:forEach items="${posts}" var="post">
                            <article class="tree-post" id="post-${post.id}">
                                <div class="tree-post-head">
                                    <span class="avatar avatar-sm tone-sage"><i data-lucide="leaf"></i></span>
                                    <div class="tree-alias">
                                        <strong><c:out value="${post.alias}"/></strong>
                                        <span><c:out value="${post.createdAt}"/> · 匿名发布</span>
                                    </div>
                                    <span class="mood-badge"><c:out value="${post.mood}"/></span>
                                </div>
                                <div class="tree-post-content"><c:out value="${post.content}"/></div>
                                <div class="tree-post-actions">
                                    <span class="support-button"><i data-lucide="heart"></i> <c:out value="${post.supportCount}"/></span>
                                    <span class="reply-count"><i data-lucide="message-circle"></i> <c:out value="${post.replyCount}"/> 条回应</span>
                                </div>

                                <c:if test="${not empty post.replies}">
                                    <div class="counselor-replies">
                                        <c:forEach items="${post.replies}" var="reply">
                                            <div class="counselor-reply">
                                                <span class="avatar avatar-xs tone-apricot"><c:out value="${reply.counselorInitial}"/></span>
                                                <div class="counselor-reply-copy">
                                                    <strong><c:out value="${reply.counselorName}"/> · 心理中心回应</strong>
                                                    <p><c:out value="${reply.content}"/></p>
                                                    <span><c:out value="${reply.createdAt}"/></span>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>

                                <form class="reply-form" action="${pageContext.request.contextPath}/counselor/treehole" method="post" style="margin-top: 15px;">
                                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                    <input type="hidden" name="postId" value="${post.id}">
                                    <label class="field">
                                        <textarea name="content" maxlength="1000" data-character-count="replyCount${post.id}"
                                                  placeholder="写下一条具体、温和且有边界的回应。" required></textarea>
                                    </label>
                                    <div class="cluster" style="justify-content: space-between; margin-top: 8px;">
                                        <span id="replyCount${post.id}" class="character-count">0 / 1000</span>
                                        <button class="button button-secondary button-sm" type="submit">
                                            <i data-lucide="send"></i> 发布回应
                                        </button>
                                    </div>
                                </form>
                            </article>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>

            <aside class="dashboard-rail">
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>回应原则</h3>
                            <p>让支持保持专业与安全</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <ul class="tree-rules">
                            <li><i data-lucide="eye"></i><span>先看见感受，再提供信息，不急于给建议。</span></li>
                            <li><i data-lucide="message-circle"></i><span>使用“听起来”“也许”等留有余地的表达。</span></li>
                            <li><i data-lucide="shield-alert"></i><span>避免诊断、保证结果或替代线下专业服务。</span></li>
                            <li><i data-lucide="life-buoy"></i><span>发现明确自伤或伤人风险时，立即进入危机干预流程。</span></li>
                        </ul>
                    </div>
                </section>

                <div class="quote-block">
                    <p>“回应不需要完美。<br>准确、克制和真诚，本身就很有力量。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
