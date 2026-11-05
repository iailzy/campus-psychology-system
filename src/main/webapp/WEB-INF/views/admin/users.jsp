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

        <div class="section-heading">
            <div>
                <h2>平台用户</h2>
                <p>共 <c:out value="${users.size()}"/> 个账号。停用账号后将无法登录。</p>
            </div>
            <button class="button button-primary button-sm" type="button" data-dialog-open="createCounselorDialog">
                <i data-lucide="user-plus"></i> 新增咨询师
            </button>
        </div>

        <div class="info-banner">
            <i data-lucide="shield-check"></i>
            <span>管理员账号不可在此页面停用。账号状态变更会立即影响下一次登录，但不会删除历史预约与咨询记录。</span>
        </div>

        <div class="directory-toolbar">
            <label class="directory-search">
                <i data-lucide="search"></i>
                <input type="search" data-directory-search placeholder="搜索姓名、用户名、学号或单位">
            </label>
            <select class="directory-select" data-directory-role aria-label="按角色筛选">
                <option value="ALL">全部角色</option>
                <option value="STUDENT">学生</option>
                <option value="COUNSELOR">咨询师</option>
                <option value="ADMIN">管理员</option>
            </select>
            <span class="directory-count" data-directory-count aria-live="polite"></span>
        </div>

        <div class="table-shell">
            <table class="data-table" data-directory-table>
                <thead>
                <tr>
                    <th>用户</th>
                    <th>角色</th>
                    <th>学号 / 单位</th>
                    <th>联系方式</th>
                    <th>创建时间</th>
                    <th>状态</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${users}" var="user">
                    <tr data-role="${user.role}" data-status="${user.status}">
                        <td>
                            <div class="table-person">
                                <span class="avatar avatar-xs tone-${user.role == 'COUNSELOR' ? 'apricot' : user.role == 'ADMIN' ? 'sky' : 'sage'}">
                                    <c:out value="${user.displayInitial}"/>
                                </span>
                                <span class="table-person-copy">
                                    <strong><c:out value="${user.realName}"/></strong>
                                    <span>@<c:out value="${user.username}"/></span>
                                </span>
                            </div>
                        </td>
                        <td>
                            <span class="user-role ${user.role == 'STUDENT' ? 'student' : user.role == 'COUNSELOR' ? 'counselor' : 'admin'}">
                                <c:out value="${user.roleLabel}"/>
                            </span>
                        </td>
                        <td>
                            <c:out value="${empty user.studentNo ? user.college : user.studentNo}"/>
                            <c:if test="${not empty user.studentNo}">
                                <br><span class="muted"><c:out value="${user.college}"/></span>
                            </c:if>
                        </td>
                        <td>
                            <c:out value="${empty user.phone ? '未填写' : user.phone}"/>
                            <br><span class="muted"><c:out value="${user.genderLabel}"/></span>
                        </td>
                        <td><c:out value="${user.createdAt}"/></td>
                        <td>
                            <span class="status-dot ${user.status == 'DISABLED' ? 'disabled' : ''}">
                                <c:out value="${user.status == 'ACTIVE' ? '正常' : '已停用'}"/>
                            </span>
                        </td>
                        <td>
                            <c:if test="${user.role != 'ADMIN'}">
                                <div class="table-actions">
                                <form action="${pageContext.request.contextPath}/admin/users" method="post">
                                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                    <input type="hidden" name="userId" value="${user.id}">
                                    <input type="hidden" name="action" value="status">
                                    <input type="hidden" name="status" value="${user.status == 'ACTIVE' ? 'DISABLED' : 'ACTIVE'}">
                                    <button class="button ${user.status == 'ACTIVE' ? 'button-ghost' : 'button-secondary'} button-sm"
                                            type="submit"
                                            data-confirm="${user.status == 'ACTIVE' ? '停用后该账号将无法登录，确定继续吗？' : '确定重新启用这个账号吗？'}">
                                        <c:out value="${user.status == 'ACTIVE' ? '停用' : '启用'}"/>
                                    </button>
                                </form>
                                <details class="row-menu">
                                    <summary title="更多账号操作"><i data-lucide="ellipsis"></i></summary>
                                    <div class="row-menu-panel">
                                        <strong>重置登录密码</strong>
                                        <form action="${pageContext.request.contextPath}/admin/users" method="post">
                                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="userId" value="${user.id}">
                                            <input type="hidden" name="action" value="resetPassword">
                                            <input type="password" name="newPassword" minlength="8" maxlength="40"
                                                   placeholder="临时密码，至少 8 位" required>
                                            <button class="button button-secondary button-sm" type="submit"
                                                    data-confirm="确定重置该账号密码吗？原登录会话将失效。">
                                                确认重置
                                            </button>
                                        </form>
                                    </div>
                                </details>
                                </div>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <tr data-directory-empty hidden>
                    <td colspan="7">
                        <div class="empty-state" style="padding: 24px;">
                            <span><i data-lucide="user-round-x"></i></span>
                            <h3>没有匹配的用户</h3>
                            <p>尝试更换关键词或角色筛选条件。</p>
                        </div>
                    </td>
                </tr>
                </tbody>
            </table>
        </div>

        <dialog id="createCounselorDialog" class="app-dialog">
            <div class="dialog-header">
                <div>
                    <p class="page-kicker">Counselor account</p>
                    <h2>新增咨询师</h2>
                    <p>创建登录账号并完善专业资料，初始密码请线下告知本人。</p>
                </div>
                <button class="icon-button" type="button" data-dialog-close aria-label="关闭">
                    <i data-lucide="x"></i>
                </button>
            </div>
            <form class="dialog-form" action="${pageContext.request.contextPath}/admin/users" method="post">
                <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                <input type="hidden" name="action" value="createCounselor">

                <div class="form-grid form-grid-3">
                    <label class="field">
                        <span>咨询师姓名</span>
                        <span class="input-wrap">
                            <i data-lucide="user-round"></i>
                            <input type="text" name="realName" maxlength="20" placeholder="真实姓名" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>登录用户名</span>
                        <span class="input-wrap">
                            <i data-lucide="at-sign"></i>
                            <input type="text" name="username" maxlength="24" placeholder="字母、数字或下划线" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>性别</span>
                        <span class="input-wrap">
                            <i data-lucide="users-round"></i>
                            <select name="gender">
                                <option value="PREFER_NOT_TO_SAY">不愿透露</option>
                                <option value="FEMALE">女</option>
                                <option value="MALE">男</option>
                                <option value="NON_BINARY">非二元</option>
                            </select>
                        </span>
                    </label>
                </div>

                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>初始密码</span>
                        <span class="input-wrap">
                            <i data-lucide="lock-keyhole"></i>
                            <input type="password" name="password" minlength="8" maxlength="40" placeholder="至少 8 位" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>联系电话</span>
                        <span class="input-wrap">
                            <i data-lucide="phone"></i>
                            <input type="text" name="phone" maxlength="30" placeholder="办公联系电话">
                        </span>
                    </label>
                </div>

                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>专业职称</span>
                        <span class="input-wrap">
                            <i data-lucide="badge-check"></i>
                            <input type="text" name="title" maxlength="80" placeholder="例如：国家二级心理咨询师" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>从业年限</span>
                        <input type="number" name="experienceYears" min="0" max="60" value="1" required>
                    </label>
                </div>

                <label class="field">
                    <span>擅长方向</span>
                    <span class="input-wrap">
                        <i data-lucide="sparkles"></i>
                        <input type="text" name="specialties" maxlength="255" placeholder="例如：情绪压力 · 人际关系 · 自我成长" required>
                    </span>
                </label>

                <div class="form-grid form-grid-2">
                    <label class="field">
                        <span>办公地点</span>
                        <span class="input-wrap">
                            <i data-lucide="map-pin"></i>
                            <input type="text" name="office" maxlength="120" placeholder="例如：心理健康中心 310" required>
                        </span>
                    </label>
                    <label class="field">
                        <span>可预约时间</span>
                        <span class="input-wrap">
                            <i data-lucide="clock-3"></i>
                            <input type="text" name="availableWeekdays" maxlength="50" placeholder="例如：周一 / 周三 / 周五" required>
                        </span>
                    </label>
                </div>

                <label class="field">
                    <span>咨询师介绍</span>
                    <textarea name="introduction" maxlength="600" data-character-count="counselorIntroCount"
                              placeholder="介绍咨询风格、关注方向和工作方式。" required></textarea>
                    <div id="counselorIntroCount" class="character-count">0 / 600</div>
                </label>

                <div class="dialog-actions">
                    <button class="button button-ghost" type="button" data-dialog-close>取消</button>
                    <button class="button button-primary" type="submit">
                        <i data-lucide="user-plus"></i> 创建咨询师账号
                    </button>
                </div>
            </form>
        </dialog>
    </main>
</div>
<%@ include file="/WEB-INF/views/common/app-bottom-nav.jspf" %>
<%@ include file="/WEB-INF/views/common/app-scripts.jspf" %>
</body>
</html>
