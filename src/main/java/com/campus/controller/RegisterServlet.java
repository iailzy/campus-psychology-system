package com.campus.controller;

import com.campus.dao.UserDAO;
import com.campus.service.NotificationService;
import com.campus.util.GenderUtil;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (isLoggedIn(request)) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (isLoggedIn(request)) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        String username = WebUtil.trim(request.getParameter("username"));
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String realName = WebUtil.trim(request.getParameter("realName"));
        String studentNo = WebUtil.trim(request.getParameter("studentNo"));
        String college = WebUtil.trim(request.getParameter("college"));
        String phone = WebUtil.trim(request.getParameter("phone"));
        String gender = GenderUtil.normalize(WebUtil.trim(request.getParameter("gender")));

        String error = validate(username, password, confirmPassword, realName, studentNo);
        if (error == null) {
            try {
                if (userDAO.usernameExists(username)) {
                    error = "这个用户名已经被使用";
                } else if (userDAO.studentNoExists(studentNo)) {
                    error = "这个学号已经注册过账号";
                } else {
                    long userId = userDAO.createStudent(
                            username, password, realName, studentNo, college, phone, gender);
                    notificationService.notifyUser(
                            userId,
                            "WELCOME",
                            "欢迎来到心屿",
                            "账号已经创建完成。你可以预约咨询，也可以匿名走进树洞。",
                            "/student/dashboard");
                    HttpSession session = request.getSession(false);
                    if (session != null) {
                        session.invalidate();
                    }
                    request.getSession(true).setAttribute(
                            "flashSuccess", "注册成功，请使用新账号登录");
                    response.sendRedirect(request.getContextPath() + "/login");
                    return;
                }
            } catch (SQLException exception) {
                throw new ServletException("注册服务暂时不可用", exception);
            }
        }

        request.setAttribute("error", error);
        request.setAttribute("username", username);
        request.setAttribute("realName", realName);
        request.setAttribute("studentNo", studentNo);
        request.setAttribute("college", college);
        request.setAttribute("phone", phone);
        request.setAttribute("gender", gender);
        request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
    }

    private String validate(String username, String password, String confirmPassword,
                            String realName, String studentNo) {
        if (!username.matches("[A-Za-z0-9_]{4,24}")) {
            return "用户名需为 4-24 位字母、数字或下划线";
        }
        if (password == null || password.length() < 8 || password.length() > 40) {
            return "密码长度需为 8-40 位";
        }
        if (!password.equals(confirmPassword)) {
            return "两次输入的密码不一致";
        }
        if (realName.length() < 2 || realName.length() > 20) {
            return "请填写真实姓名";
        }
        if (!studentNo.matches("\\d{6,20}")) {
            return "学号应为 6-20 位数字";
        }
        return null;
    }

    private boolean isLoggedIn(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute("currentUser") != null;
    }
}
