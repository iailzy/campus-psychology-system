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

        <section class="tree-hole-head">
            <div>
                <h2>这里，你可以只是你自己</h2>
                <p>树洞不记录姓名与学号。审核通过后，心事会以匿名身份被温柔看见。</p>
            </div>
            <span class="tree-hole-head-icon"><i data-lucide="trees"></i></span>
        </section>

        <div class="tree-layout">
            <div class="dashboard-main">
                <section class="panel tree-composer">
                    <div class="panel-header">
                        <div>
                            <h2>写下此刻想说的话</h2>
                            <p>短短几句也可以，不必组织得很好。</p>
                        </div>
                        <span class="soft-badge"><i data-lucide="eye-off"></i> 完全匿名</span>
                    </div>
                    <div class="panel-body">
                        <form action="${pageContext.request.contextPath}/student/treehole" method="post">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <label class="field">
                                <textarea name="content" maxlength="1500" data-character-count="treeContentCount"
                                          placeholder="把这里当作一个安静的角落。此刻发生了什么？你的感受是什么？" required></textarea>
                            </label>
                            <div id="treeContentCount" class="character-count">0 / 1500</div>
                            <div class="field" style="margin-top: 14px;">
                                <span>此刻的心情</span>
                                <div class="mood-selector">
                                    <label><input type="radio" name="mood" value="平静" ${selectedMood == '平静' ? 'data-preselected="true"' : ''}><span>平静</span></label>
                                    <label><input type="radio" name="mood" value="开心" ${selectedMood == '开心' ? 'data-preselected="true"' : ''}><span>开心</span></label>
                                    <label><input type="radio" name="mood" value="焦虑" ${selectedMood == '焦虑' ? 'data-preselected="true"' : ''}><span>焦虑</span></label>
                                    <label><input type="radio" name="mood" value="低落" ${selectedMood == '低落' ? 'data-preselected="true"' : ''}><span>低落</span></label>
                                    <label><input type="radio" name="mood" value="孤单" ${selectedMood == '孤单' ? 'data-preselected="true"' : ''}><span>孤单</span></label>
                                    <label><input type="radio" name="mood" value="疲惫" ${selectedMood == '疲惫' ? 'data-preselected="true"' : ''}><span>疲惫</span></label>
                                </div>
                            </div>
                            <div class="cluster" style="justify-content: space-between; margin-top: 18px;">
                                <p class="form-note"><i data-lucide="shield-check"></i><span>不记录账号、姓名与联系方式</span></p>
                                <button class="button button-primary" type="submit">
                                    匿名投递 <i data-lucide="send"></i>
                                </button>
                            </div>
                        </form>
                    </div>
                </section>

                <section>
                    <div class="section-heading">
                        <div>
                            <h2>听见彼此</h2>
                            <p><c:out value="${fn:length(posts)}"/> 条心事正在这里被温柔接住。</p>
                        </div>
                    </div>
                    <div class="tree-feed">
                        <c:choose>
                            <c:when test="${empty posts}">
                                <div class="panel empty-state">
                                    <span><i data-lucide="wind"></i></span>
                                    <h3>树洞还很安静</h3>
                                    <p>也许你可以成为第一个轻轻说话的人。</p>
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
                                            <form action="${pageContext.request.contextPath}/student/treehole/support" method="post">
                                                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                <input type="hidden" name="postId" value="${post.id}">
                                                <button class="support-button" type="submit" title="给这条心事一点支持">
                                                    <i data-lucide="heart"></i> 抱抱 <c:out value="${post.supportCount}"/>
                                                </button>
                                            </form>
                                            <span class="reply-count">
                                                <i data-lucide="message-circle"></i> <c:out value="${post.replyCount}"/> 条回应
                                            </span>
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
                                    </article>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>

            <aside class="dashboard-rail">
                <section class="safety-card">
                    <h3><i data-lucide="life-buoy"></i> 当你需要更及时的帮助</h3>
                    <p>如果你正经历强烈的痛苦，或担心自己或他人的安全，请不要独自承受。可以联系辅导员、心理健康中心或当地急救服务。</p>
                    <a href="tel:120"><i data-lucide="phone-call"></i> 紧急情况请拨打 120</a>
                </section>

                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>让树洞保持温柔</h3>
                            <p>每一条内容都会经过安全审核</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <ul class="tree-rules">
                            <li><i data-lucide="check"></i><span>表达感受，不公开他人的隐私和联系方式。</span></li>
                            <li><i data-lucide="check"></i><span>不发布攻击、歧视、自伤方式或违法内容。</span></li>
                            <li><i data-lucide="check"></i><span>树洞回应不能替代专业咨询或紧急救援。</span></li>
                            <li><i data-lucide="check"></i><span>允许自己慢慢说，也允许别人有不同的感受。</span></li>
                        </ul>
                    </div>
                </section>

                <div class="quote-block">
                    <p>“被看见并不意味着脆弱，<br>它常常是重新连接自己的开始。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
