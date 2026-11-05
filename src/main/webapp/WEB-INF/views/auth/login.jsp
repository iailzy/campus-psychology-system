<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <%@ include file="/WEB-INF/views/common/head.jspf" %>
</head>
<body class="auth-page">
<main class="auth-shell">
    <section class="auth-visual" aria-label="校园心理支持">
        <div class="auth-visual-overlay"></div>
        <div class="auth-visual-content">
            <a class="brand brand-light" href="${pageContext.request.contextPath}/login">
                <span class="brand-mark"><i data-lucide="sprout"></i></span>
                <span class="brand-copy">
                    <strong>心屿</strong>
                    <small>Campus Care</small>
                </span>
            </a>
            <div class="auth-quote">
                <span class="eyebrow-light"><i data-lucide="sun-medium"></i> 校园心理支持空间</span>
                <h1>每一份心事，<br>都值得被温柔接住。</h1>
                <p>预约专业咨询，或在匿名树洞里轻轻放下。这里不评判，只倾听。</p>
            </div>
            <div class="auth-metrics">
                <div><strong>保密</strong><span>专业咨询边界</span></div>
                <div><strong>匿名</strong><span>树洞不记录身份</span></div>
                <div><strong>陪伴</strong><span>工作日及时回应</span></div>
            </div>
        </div>
    </section>

    <section class="auth-panel">
        <div class="auth-panel-inner">
            <div class="auth-heading">
                <span class="auth-icon"><i data-lucide="key-round"></i></span>
                <div>
                    <p class="page-kicker">Welcome back</p>
                    <h2>回到你的心屿</h2>
                    <p>使用校园账号登录，继续今天的对话。</p>
                </div>
            </div>

            <%@ include file="/WEB-INF/views/common/flash.jspf" %>

            <c:if test="${not empty error}">
                <div class="form-alert" role="alert">
                    <i data-lucide="circle-alert"></i>
                    <span><c:out value="${error}"/></span>
                </div>
            </c:if>

            <form class="auth-form" action="${pageContext.request.contextPath}/login" method="post" autocomplete="on">
                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                <label class="field">
                    <span>用户名</span>
                    <span class="input-wrap">
                        <i data-lucide="user-round"></i>
                        <input type="text" name="username" value="<c:out value='${username}'/>"
                               placeholder="请输入用户名" autocomplete="username" required autofocus>
                    </span>
                </label>
                <label class="field">
                    <span>密码</span>
                    <span class="input-wrap">
                        <i data-lucide="lock-keyhole"></i>
                        <input id="loginPassword" type="password" name="password"
                               placeholder="请输入密码" autocomplete="current-password" required>
                        <button class="input-action password-toggle" type="button" aria-label="显示密码">
                            <i data-lucide="eye"></i>
                        </button>
                    </span>
                </label>
                <button class="button button-primary button-block" type="submit">
                    进入心屿 <i data-lucide="arrow-right"></i>
                </button>
            </form>

            <div class="demo-access">
                <div class="section-divider"><span>体验不同角色</span></div>
                <div class="demo-buttons">
                    <button type="button" class="demo-account" data-username="student" data-password="student123">
                        <span class="avatar avatar-xs tone-sage">李</span>
                        <span><strong>学生端</strong><small>预约与树洞</small></span>
                    </button>
                    <button type="button" class="demo-account" data-username="counselor" data-password="counselor123">
                        <span class="avatar avatar-xs tone-apricot">林</span>
                        <span><strong>咨询师端</strong><small>审核与记录</small></span>
                    </button>
                    <button type="button" class="demo-account" data-username="admin" data-password="admin123">
                        <span class="avatar avatar-xs tone-sky">管</span>
                        <span><strong>管理端</strong><small>审核与总览</small></span>
                    </button>
                </div>
            </div>

            <p class="auth-footer">还没有账号？<a href="${pageContext.request.contextPath}/register">学生账号注册</a></p>
            <p class="auth-footer" style="margin-top: 8px;"><a href="${pageContext.request.contextPath}/help">帮助与危机支持</a></p>
            <p class="privacy-note"><i data-lucide="shield"></i> 你的咨询信息仅对预约咨询师开放</p>
        </div>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/lucide.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
