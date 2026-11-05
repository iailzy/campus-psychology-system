<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <%@ include file="/WEB-INF/views/common/head.jspf" %>
</head>
<body class="auth-page register-page">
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
                <span class="eyebrow-light"><i data-lucide="feather"></i> 从这里开始</span>
                <h1>给情绪一个<br>被安放的位置。</h1>
                <p>创建学生账号，预约咨询师，也可以随时走进匿名树洞。</p>
            </div>
            <div class="register-visual-note">
                <i data-lucide="quote"></i>
                <p>“照顾自己不是一件需要完成的任务，而是每天多理解自己一点。”</p>
            </div>
        </div>
    </section>

    <section class="auth-panel">
        <div class="auth-panel-inner auth-panel-wide">
            <div class="auth-heading">
                <span class="auth-icon"><i data-lucide="user-plus"></i></span>
                <div>
                    <p class="page-kicker">Student account</p>
                    <h2>创建学生账号</h2>
                    <p>仅需填写校园身份信息，用于预约联系。</p>
                </div>
            </div>

            <c:if test="${not empty error}">
                <div class="form-alert" role="alert">
                    <i data-lucide="circle-alert"></i>
                    <span><c:out value="${error}"/></span>
                </div>
            </c:if>

            <form class="auth-form" action="${pageContext.request.contextPath}/register" method="post">
                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>姓名</span>
                        <span class="input-wrap">
                            <i data-lucide="user-round"></i>
                            <input type="text" name="realName" value="<c:out value='${realName}'/>" placeholder="你的真实姓名" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>学号</span>
                        <span class="input-wrap">
                            <i data-lucide="badge-check"></i>
                            <input type="text" name="studentNo" value="<c:out value='${studentNo}'/>" placeholder="6-20 位数字" inputmode="numeric" required>
                        </span>
                    </label>
                </div>
                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>用户名</span>
                        <span class="input-wrap">
                            <i data-lucide="at-sign"></i>
                            <input type="text" name="username" value="<c:out value='${username}'/>" placeholder="字母、数字或下划线" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>学院</span>
                        <span class="input-wrap">
                            <i data-lucide="building-2"></i>
                            <input type="text" name="college" value="<c:out value='${college}'/>" placeholder="例如：信息工程学院">
                        </span>
                    </label>
                </div>
                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>性别</span>
                        <span class="input-wrap">
                            <i data-lucide="users-round"></i>
                            <select name="gender">
                                <option value="PREFER_NOT_TO_SAY" ${empty gender or gender == 'PREFER_NOT_TO_SAY' ? 'selected' : ''}>不愿透露</option>
                                <option value="FEMALE" ${gender == 'FEMALE' ? 'selected' : ''}>女</option>
                                <option value="MALE" ${gender == 'MALE' ? 'selected' : ''}>男</option>
                                <option value="NON_BINARY" ${gender == 'NON_BINARY' ? 'selected' : ''}>非二元</option>
                            </select>
                        </span>
                    </label>
                    <label class="field">
                        <span>联系电话</span>
                        <span class="input-wrap">
                            <i data-lucide="phone"></i>
                            <input type="tel" name="phone" value="<c:out value='${phone}'/>" placeholder="便于咨询时间调整时联系">
                        </span>
                    </label>
                </div>
                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>密码</span>
                        <span class="input-wrap">
                            <i data-lucide="lock-keyhole"></i>
                            <input id="registerPassword" type="password" name="password" placeholder="至少 8 位" required>
                            <button class="input-action password-toggle" type="button" aria-label="显示密码">
                                <i data-lucide="eye"></i>
                            </button>
                        </span>
                    </label>
                    <label class="field">
                        <span>确认密码</span>
                        <span class="input-wrap">
                            <i data-lucide="shield-check"></i>
                            <input type="password" name="confirmPassword" placeholder="再次输入密码" required>
                        </span>
                    </label>
                </div>
                <button class="button button-primary button-block" type="submit">
                    创建账号 <i data-lucide="arrow-right"></i>
                </button>
            </form>
            <p class="auth-footer">已经拥有账号？<a href="${pageContext.request.contextPath}/login">返回登录</a></p>
        </div>
    </section>
</main>
<script src="${pageContext.request.contextPath}/assets/js/lucide.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
</body>
</html>
