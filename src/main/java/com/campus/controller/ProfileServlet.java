package com.campus.controller;

import com.campus.dao.AppointmentDAO;
import com.campus.dao.CounselorDAO;
import com.campus.dao.DashboardDAO;
import com.campus.dao.UserDAO;
import com.campus.model.Counselor;
import com.campus.model.User;
import com.campus.util.WebUtil;
import com.campus.util.GenderUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/profile")
public class ProfileServlet extends BaseServlet {
    private final UserDAO userDAO = new UserDAO();
    private final DashboardDAO dashboardDAO = new DashboardDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final CounselorDAO counselorDAO = new CounselorDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User sessionUser = currentUser(request);
        try {
            User user = userDAO.findById(sessionUser.getId());
            if (user == null || !"ACTIVE".equals(user.getStatus())) {
                request.getSession().invalidate();
                redirect(request, response, "/login");
                return;
            }
            request.getSession().setAttribute("currentUser", user);
            request.setAttribute("profile", user);
            request.setAttribute("profileStats", statsFor(user));
            request.setAttribute("profileCompletion", completionFor(user));

            if (user.isCounselor()) {
                Counselor counselor = counselorDAO.findActiveById(user.getId());
                request.setAttribute("counselorProfile", counselor);
            }
            if (user.isStudent()) {
                request.setAttribute("recentAppointments", appointmentDAO.findForStudent(user.getId()));
            } else if (user.isCounselor()) {
                request.setAttribute("recentAppointments", appointmentDAO.findForCounselor(user.getId()));
            }

            request.setAttribute("pageTitle", "个人中心");
            request.setAttribute("pageKicker", "资料与账号安全");
            request.setAttribute("activeNav", "profile");
            view(request, response, "profile");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        String action = WebUtil.trim(request.getParameter("action"));
        if ("password".equals(action)) {
            changePassword(request, response, user);
            return;
        }
        if ("profile".equals(action)) {
            updateProfile(request, response, user);
            return;
        }
        flash(request, "Error", "无效的个人中心操作");
        redirect(request, response, "/profile");
    }

    private void updateProfile(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException, ServletException {
        String realName = WebUtil.trim(request.getParameter("realName"));
        String college = WebUtil.trim(request.getParameter("college"));
        String phone = WebUtil.trim(request.getParameter("phone"));
        String gender = GenderUtil.normalize(WebUtil.trim(request.getParameter("gender")));
        String bio = WebUtil.trim(request.getParameter("bio"));

        if (realName.length() < 2 || realName.length() > 20) {
            flash(request, "Error", "姓名长度需为 2-20 个字");
        } else if (college.length() > 100) {
            flash(request, "Error", "学院或单位名称不能超过 100 个字");
        } else if (phone.length() > 30 || !phone.matches("[0-9+\\-\\s]*")) {
            flash(request, "Error", "联系电话格式不正确");
        } else if (bio.length() > 500) {
            flash(request, "Error", "个人简介不能超过 500 个字");
        } else {
            try {
                boolean updated = userDAO.updateProfile(
                        user.getId(), realName, college, phone, gender, bio);
                if (updated) {
                    request.getSession().setAttribute("currentUser", userDAO.findById(user.getId()));
                    flash(request, "Success", "个人资料已更新");
                } else {
                    flash(request, "Error", "资料更新失败，请稍后重试");
                }
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/profile");
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException, ServletException {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (currentPassword == null || currentPassword.isBlank()) {
            flash(request, "Error", "请输入当前密码");
        } else if (newPassword == null || newPassword.length() < 8 || newPassword.length() > 40) {
            flash(request, "Error", "新密码长度需为 8-40 位");
        } else if (!newPassword.equals(confirmPassword)) {
            flash(request, "Error", "两次输入的新密码不一致");
        } else if (newPassword.equals(currentPassword)) {
            flash(request, "Error", "新密码不能与当前密码相同");
        } else {
            try {
                boolean changed = userDAO.changePassword(user.getId(), currentPassword, newPassword);
                if (changed) {
                    request.changeSessionId();
                    User refreshedUser = userDAO.findById(user.getId());
                    request.getSession().setAttribute("currentUser", refreshedUser);
                    request.getSession().setAttribute("userSessionVersion", refreshedUser.getSessionVersion());
                    request.getSession().setAttribute("lastUserValidation", System.currentTimeMillis());
                    flash(request, "Success", "密码已更新，请妥善保管新密码");
                } else {
                    flash(request, "Error", "当前密码不正确");
                }
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/profile#security");
    }

    private int completionFor(User user) {
        int completed = 0;
        completed += user.getRealName() == null || user.getRealName().isBlank() ? 0 : 1;
        completed += user.getCollege() == null || user.getCollege().isBlank() ? 0 : 1;
        completed += user.getPhone() == null || user.getPhone().isBlank() ? 0 : 1;
        completed += user.getBio() == null || user.getBio().isBlank() ? 0 : 1;
        return completed * 25;
    }

    private Object statsFor(User user) throws SQLException {
        return switch (user.getRole()) {
            case "COUNSELOR" -> dashboardDAO.counselorStats(user.getId());
            case "ADMIN" -> dashboardDAO.adminStats();
            default -> dashboardDAO.studentStats(user.getId());
        };
    }
}
