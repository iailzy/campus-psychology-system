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

        <section class="profile-hero">
            <div class="profile-identity">
                <span class="avatar tone-${profile.avatarTone}"><c:out value="${profile.displayInitial}"/></span>
                <div class="profile-identity-copy">
                    <h2>
                        <c:out value="${profile.realName}"/>
                        <span class="user-role ${profile.role == 'STUDENT' ? 'student' : profile.role == 'COUNSELOR' ? 'counselor' : 'admin'}">
                            <c:out value="${profile.roleLabel}"/>
                        </span>
                    </h2>
                    <p>
                        <c:choose>
                            <c:when test="${not empty profile.bio}"><c:out value="${profile.bio}"/></c:when>
                            <c:otherwise>写下一点关于自己的话，让与你合作的人更了解你。</c:otherwise>
                        </c:choose>
                    </p>
                    <div class="profile-meta">
                        <span><i data-lucide="at-sign"></i> @<c:out value="${profile.username}"/></span>
                        <span><i data-lucide="users-round"></i> <c:out value="${profile.genderLabel}"/></span>
                        <c:if test="${not empty profile.studentNo}">
                            <span><i data-lucide="badge-check"></i> <c:out value="${profile.studentNo}"/></span>
                        </c:if>
                        <span><i data-lucide="calendar-days"></i> 加入于 <c:out value="${profile.createdAt}"/></span>
                    </div>
                </div>
            </div>
            <div class="profile-completion">
                <div class="profile-completion-head">
                    <span>资料完整度</span>
                    <strong><c:out value="${profileCompletion}"/>%</strong>
                </div>
                <div class="progress-track">
                    <div class="progress-fill" style="width: ${profileCompletion}%"></div>
                </div>
                <p class="form-note" style="margin-top: 9px;">
                    <i data-lucide="sparkles"></i>
                    <span>完善联系方式和个人简介，让沟通更顺畅。</span>
                </p>
            </div>
        </section>

        <div class="profile-layout">
            <div class="profile-column">
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h2>个人资料</h2>
                            <p>姓名与联系方式仅用于校园心理服务沟通。</p>
                        </div>
                        <span class="status-dot ${profile.status == 'ACTIVE' ? '' : 'disabled'}">
                            <c:out value="${profile.status == 'ACTIVE' ? '账号正常' : '账号停用'}"/>
                        </span>
                    </div>
                    <div class="panel-body">
                        <form class="profile-form" action="${pageContext.request.contextPath}/profile" method="post">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="profile">

                            <div class="form-grid form-grid-3">
                                <label class="field">
                                    <span>姓名</span>
                                    <span class="input-wrap">
                                        <i data-lucide="user-round"></i>
                                        <input type="text" name="realName" maxlength="20"
                                               value="<c:out value='${profile.realName}'/>" required>
                                    </span>
                                </label>
                                <div class="field">
                                    <span>登录账号</span>
                                    <div class="readonly-field">
                                        <span>用户名</span>
                                        <strong>@<c:out value="${profile.username}"/></strong>
                                    </div>
                                </div>
                            </div>

                            <div class="readonly-grid">
                                <div class="readonly-field">
                                    <span>身份角色</span>
                                    <strong><c:out value="${profile.roleLabel}"/></strong>
                                </div>
                                <div class="readonly-field">
                                    <span>学号</span>
                                    <strong><c:out value="${empty profile.studentNo ? '不适用' : profile.studentNo}"/></strong>
                                </div>
                            </div>

                            <label class="field">
                                <span>${profile.role == 'STUDENT' ? '学院' : '所属单位'}</span>
                                <span class="input-wrap">
                                    <i data-lucide="building-2"></i>
                                    <input type="text" name="college" maxlength="100"
                                           value="<c:out value='${profile.college}'/>"
                                           placeholder="填写学院或所属单位">
                                </span>
                            </label>
                            <div class="form-grid form-grid-2">
                                <label class="field">
                                    <span>联系电话</span>
                                    <span class="input-wrap">
                                        <i data-lucide="phone"></i>
                                        <input type="text" name="phone" maxlength="30"
                                               value="<c:out value='${profile.phone}'/>"
                                               placeholder="用于预约调整时联系">
                                    </span>
                                </label>
                                <label class="field">
                                    <span>性别</span>
                                    <span class="input-wrap">
                                        <i data-lucide="users-round"></i>
                                        <select name="gender">
                                            <option value="PREFER_NOT_TO_SAY" ${profile.gender == 'PREFER_NOT_TO_SAY' ? 'selected' : ''}>不愿透露</option>
                                            <option value="FEMALE" ${profile.gender == 'FEMALE' ? 'selected' : ''}>女</option>
                                            <option value="MALE" ${profile.gender == 'MALE' ? 'selected' : ''}>男</option>
                                            <option value="NON_BINARY" ${profile.gender == 'NON_BINARY' ? 'selected' : ''}>非二元</option>
                                        </select>
                                    </span>
                                </label>
                            </div>

                            <label class="field">
                                <span>个人简介</span>
                                <textarea name="bio" maxlength="500" data-character-count="bioCount"
                                          placeholder="写下一点关于自己的话，可以是一种状态、兴趣或期待。"><c:out value="${profile.bio}"/></textarea>
                                <div id="bioCount" class="character-count">0 / 500</div>
                            </label>

                            <c:if test="${profile.role == 'COUNSELOR' and not empty counselorProfile}">
                                <div class="professional-card">
                                    <div class="cluster" style="justify-content: space-between;">
                                        <h3>专业资料</h3>
                                        <span class="soft-badge apricot">由心理中心维护</span>
                                    </div>
                                    <p><strong><c:out value="${counselorProfile.title}"/></strong> · <c:out value="${counselorProfile.experienceYears}"/> 年经验</p>
                                    <div class="tag-list" style="margin-bottom: 9px;">
                                        <c:forEach items="${counselorProfile.specialtyTags}" var="tag">
                                            <span class="tag"><c:out value="${tag}"/></span>
                                        </c:forEach>
                                    </div>
                                    <div class="profile-meta">
                                        <span><i data-lucide="map-pin"></i> <c:out value="${counselorProfile.office}"/></span>
                                        <span><i data-lucide="clock-3"></i> <c:out value="${counselorProfile.availableWeekdays}"/></span>
                                    </div>
                                </div>
                            </c:if>

                            <div class="cluster" style="justify-content: flex-end;">
                                <button class="button button-primary" type="submit">
                                    <i data-lucide="save"></i> 保存个人资料
                                </button>
                            </div>
                        </form>
                    </div>
                </section>

                <c:if test="${not empty recentAppointments}">
                    <section class="panel">
                        <div class="panel-header">
                            <div>
                                <h3>近期预约</h3>
                                <p>最近三条与你的心理支持服务记录。</p>
                            </div>
                            <a class="section-link" href="${pageContext.request.contextPath}${profile.role == 'STUDENT' ? '/student/appointments' : '/counselor/appointments'}">
                                查看全部 <i data-lucide="arrow-up-right"></i>
                            </a>
                        </div>
                        <div class="panel-body profile-recent-list">
                            <c:forEach items="${recentAppointments}" var="appointment" end="2">
                                <div class="profile-recent-item">
                                    <span class="appointment-date-block">
                                        <strong><c:out value="${appointment.appointmentDate.substring(8, 10)}"/></strong>
                                        <span><c:out value="${appointment.appointmentDate.substring(5, 7)}"/>月</span>
                                    </span>
                                    <div class="profile-recent-copy">
                                        <strong>
                                            <c:choose>
                                                <c:when test="${profile.role == 'STUDENT'}"><c:out value="${appointment.counselorName}"/> 咨询师</c:when>
                                                <c:otherwise><c:out value="${appointment.studentName}"/> 的预约</c:otherwise>
                                            </c:choose>
                                        </strong>
                                        <span><c:out value="${appointment.appointmentDate}"/> <c:out value="${appointment.timeSlot}"/></span>
                                    </div>
                                    <span class="status-badge ${appointment.statusCss}"><c:out value="${appointment.statusLabel}"/></span>
                                </div>
                            </c:forEach>
                        </div>
                    </section>
                </c:if>
            </div>

            <aside class="profile-column">
                <section class="panel">
                    <div class="panel-header">
                        <div>
                            <h3>我的数据</h3>
                            <p>与你当前角色相关的服务概览。</p>
                        </div>
                    </div>
                    <div class="panel-body">
                        <div class="profile-stat-grid">
                            <c:choose>
                                <c:when test="${profile.role == 'STUDENT'}">
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.upcomingAppointments}"/></strong>
                                        <span>待进行预约</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.completedAppointments}"/></strong>
                                        <span>完成咨询</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.totalCounselors}"/></strong>
                                        <span>可预约咨询师</span>
                                    </div>
                                </c:when>
                                <c:when test="${profile.role == 'COUNSELOR'}">
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.pendingAppointments}"/></strong>
                                        <span>待审核预约</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.completedAppointments}"/></strong>
                                        <span>完成咨询</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.treeHoleReplies}"/></strong>
                                        <span>树洞回应</span>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.totalStudents}"/></strong>
                                        <span>学生账号</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.totalAppointments}"/></strong>
                                        <span>平台预约</span>
                                    </div>
                                    <div class="profile-stat">
                                        <strong><c:out value="${profileStats.pendingTreeHoles}"/></strong>
                                        <span>待审树洞</span>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </section>

                <section id="security" class="panel security-anchor">
                    <div class="panel-header">
                        <div>
                            <h3>账号安全</h3>
                            <p>修改密码前需要验证当前密码。</p>
                        </div>
                        <span class="auth-icon"><i data-lucide="shield-check"></i></span>
                    </div>
                    <div class="panel-body">
                        <form class="profile-form" action="${pageContext.request.contextPath}/profile" method="post">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="password">
                            <label class="field">
                                <span>当前密码</span>
                                <span class="input-wrap">
                                    <i data-lucide="lock-keyhole"></i>
                                    <input type="password" name="currentPassword" autocomplete="current-password" required>
                                    <button class="input-action password-toggle" type="button" aria-label="显示密码">
                                        <i data-lucide="eye"></i>
                                    </button>
                                </span>
                            </label>
                            <label class="field">
                                <span>新密码</span>
                                <span class="input-wrap">
                                    <i data-lucide="key-round"></i>
                                    <input type="password" name="newPassword" minlength="8" maxlength="40"
                                           autocomplete="new-password" placeholder="至少 8 位" required>
                                </span>
                            </label>
                            <label class="field">
                                <span>确认新密码</span>
                                <span class="input-wrap">
                                    <i data-lucide="shield-check"></i>
                                    <input type="password" name="confirmPassword" minlength="8" maxlength="40"
                                           autocomplete="new-password" required>
                                </span>
                            </label>
                            <div class="security-note">
                                <i data-lucide="info"></i>
                                <span>修改密码后当前会话会安全轮换。请避免使用生日、学号或连续数字作为密码。</span>
                            </div>
                            <button class="button button-secondary button-block" type="submit">
                                <i data-lucide="refresh-cw"></i> 更新密码
                            </button>
                        </form>
                    </div>
                </section>

                <div class="quote-block">
                    <p>“了解自己的需要，<br>也是心理成长的一部分。”</p>
                </div>
            </aside>
        </div>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
