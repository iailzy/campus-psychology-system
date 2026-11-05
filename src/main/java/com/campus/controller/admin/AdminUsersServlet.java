package com.campus.controller.admin;

import com.campus.controller.BaseServlet;
import com.campus.dao.UserDAO;
import com.campus.model.User;
import com.campus.service.NotificationService;
import com.campus.util.GenderUtil;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/users")
public class AdminUsersServlet extends BaseServlet {
    private final UserDAO userDAO = new UserDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("users", userDAO.findAll());
            request.setAttribute("pageTitle", "用户与权限");
            request.setAttribute("pageKicker", "账号管理");
            request.setAttribute("activeNav", "users");
            view(request, response, "admin/users");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        long userId = WebUtil.longParam(request, "userId");
        String action = WebUtil.trim(request.getParameter("action"));
        if ("createCounselor".equals(action)) {
            createCounselor(request, response);
            return;
        }
        if ("resetPassword".equals(action)) {
            resetPassword(request, response, userId);
            return;
        }
        String nextStatus = WebUtil.trim(request.getParameter("status"));
        if (!"ACTIVE".equals(nextStatus) && !"DISABLED".equals(nextStatus)) {
            flash(request, "Error", "无效的账号状态");
        } else {
            try {
                boolean updated = userDAO.updateStatus(userId, nextStatus);
                flash(request, updated ? "Success" : "Error",
                        updated ? ("ACTIVE".equals(nextStatus) ? "账号已启用" : "账号已停用")
                                : "该账号无法修改");
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/admin/users");
    }

    private void createCounselor(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String username = WebUtil.trim(request.getParameter("username"));
        String password = request.getParameter("password");
        String realName = WebUtil.trim(request.getParameter("realName"));
        String gender = GenderUtil.normalize(WebUtil.trim(request.getParameter("gender")));
        String title = WebUtil.trim(request.getParameter("title"));
        String specialties = WebUtil.trim(request.getParameter("specialties"));
        String introduction = WebUtil.trim(request.getParameter("introduction"));
        String office = WebUtil.trim(request.getParameter("office"));
        String phone = WebUtil.trim(request.getParameter("phone"));
        String availableWeekdays = WebUtil.trim(request.getParameter("availableWeekdays"));
        int experienceYears;
        try {
            experienceYears = Integer.parseInt(WebUtil.trim(request.getParameter("experienceYears")));
        } catch (NumberFormatException exception) {
            experienceYears = -1;
        }

        String error = validateCounselor(username, password, realName, title, specialties,
                introduction, office, phone, availableWeekdays, experienceYears);
        if (error != null) {
            flash(request, "Error", error);
            redirect(request, response, "/admin/users");
            return;
        }

        try {
            if (userDAO.usernameExists(username)) {
                flash(request, "Error", "该用户名已被使用");
            } else {
                long userId = userDAO.createCounselor(username, password, realName, gender, title,
                        specialties, introduction, office, experienceYears, availableWeekdays, phone);
                if (userId > 0) {
                    notificationService.notifyUser(
                            userId,
                            "WELCOME",
                            "咨询师账号已创建",
                            "管理员已为你创建心屿咨询师账号，请使用初始密码登录并尽快修改。",
                            "/profile#security");
                    flash(request, "Success", "咨询师账号已创建");
                } else {
                    flash(request, "Error", "咨询师账号创建失败");
                }
            }
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
        redirect(request, response, "/admin/users");
    }

    private String validateCounselor(String username, String password, String realName,
                                     String title, String specialties, String introduction,
                                     String office, String phone, String availableWeekdays,
                                     int experienceYears) {
        if (!username.matches("[A-Za-z0-9_]{4,24}")) {
            return "用户名需为 4-24 位字母、数字或下划线";
        }
        if (password == null || password.length() < 8 || password.length() > 40) {
            return "初始密码长度需为 8-40 位";
        }
        if (realName.length() < 2 || realName.length() > 20) {
            return "咨询师姓名长度需为 2-20 个字";
        }
        if (title.isEmpty() || title.length() > 80) {
            return "请填写 80 字以内的专业职称";
        }
        if (specialties.isEmpty() || specialties.length() > 255) {
            return "请填写 255 字以内的擅长方向";
        }
        if (introduction.isEmpty() || introduction.length() > 600) {
            return "请填写 600 字以内的咨询师介绍";
        }
        if (office.isEmpty() || office.length() > 120) {
            return "请填写 120 字以内的办公地点";
        }
        if (availableWeekdays.isEmpty() || availableWeekdays.length() > 50) {
            return "请填写 50 字以内的可预约时间";
        }
        if (phone.length() > 30 || !phone.matches("[0-9+\\-\\s]*")) {
            return "联系电话格式不正确";
        }
        if (experienceYears < 0 || experienceYears > 60) {
            return "从业年限需在 0-60 年之间";
        }
        return null;
    }

    private void resetPassword(HttpServletRequest request, HttpServletResponse response, long userId)
            throws IOException, ServletException {
        String newPassword = request.getParameter("newPassword");
        if (newPassword == null || newPassword.length() < 8 || newPassword.length() > 40) {
            flash(request, "Error", "临时密码长度需为 8-40 位");
        } else {
            try {
                User target = userDAO.findById(userId);
                boolean updated = userDAO.resetPassword(userId, newPassword);
                if (updated && target != null) {
                    notificationService.notifyUser(
                            userId,
                            "SYSTEM",
                            "登录密码已重置",
                            "管理员已为你重置登录密码。请使用新密码登录，并及时在个人中心修改密码。",
                            "/profile#security");
                    flash(request, "Success", "临时密码已更新，原登录会话将在短时间内失效");
                } else {
                    flash(request, "Error", "该账号无法重置密码");
                }
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/admin/users");
    }
}
