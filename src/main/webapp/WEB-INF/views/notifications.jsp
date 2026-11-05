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

        <section class="notification-summary">
            <div>
                <span class="notification-summary-icon"><i data-lucide="bell-ring"></i></span>
                <div>
                    <h2><c:out value="${unreadCount > 0 ? '你有新的消息' : '消息都已读' }"/></h2>
                    <p>
                        <c:choose>
                            <c:when test="${unreadCount > 0}">还有 <strong><c:out value="${unreadCount}"/></strong> 条未读提醒。</c:when>
                            <c:otherwise>重要进展会继续在这里通知你。</c:otherwise>
                        </c:choose>
                    </p>
                </div>
            </div>
            <c:if test="${unreadCount > 0}">
                <form action="${pageContext.request.contextPath}/notifications" method="post">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                    <button class="button button-secondary button-sm" type="submit">
                        <i data-lucide="check-check"></i> 全部已读
                    </button>
                </form>
            </c:if>
        </section>

        <c:choose>
            <c:when test="${empty notifications}">
                <div class="panel empty-state">
                    <span><i data-lucide="bell-off"></i></span>
                    <h3>暂时没有消息</h3>
                    <p>预约审核、咨询记录和树洞审核进展会在这里提醒你。</p>
                </div>
            </c:when>
            <c:otherwise>
                <section class="notification-list">
                    <c:forEach items="${notifications}" var="notification">
                        <a class="notification-item ${notification.read ? 'read' : 'unread'}"
                           href="${pageContext.request.contextPath}/notifications?read=${notification.id}">
                            <span class="notification-icon type-${notification.type}">
                                <i data-lucide="${notification.icon}"></i>
                            </span>
                            <span class="notification-copy">
                                <span class="notification-title-line">
                                    <strong><c:out value="${notification.title}"/></strong>
                                    <span class="soft-badge"><c:out value="${notification.typeLabel}"/></span>
                                </span>
                                <span class="notification-content"><c:out value="${notification.content}"/></span>
                                <span class="notification-time"><c:out value="${notification.createdAt}"/></span>
                            </span>
                            <c:if test="${!notification.read}">
                                <span class="unread-dot" aria-label="未读"></span>
                            </c:if>
                            <i class="notification-arrow" data-lucide="chevron-right"></i>
                        </a>
                    </c:forEach>
                </section>
            </c:otherwise>
        </c:choose>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
