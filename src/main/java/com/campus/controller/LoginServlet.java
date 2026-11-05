package com.campus.controller;

import com.campus.dao.UserDAO;
import com.campus.model.User;
import com.campus.service.LoginAttemptService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final LoginAttemptService loginAttemptService = new LoginAttemptService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = currentUser(request);
        if (currentUser != null) {
            response.sendRedirect(request.getContextPath() + dashboardFor(currentUser));
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = WebUtil.trim(request.getParameter("username"));
        String password = request.getParameter("password");
        if (username.isBlank() || password == null || password.isBlank()) {
            request.setAttribute("error", "请输入用户名和密码");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            return;
        }

        String attemptKey = username.toLowerCase() + "|" + request.getRemoteAddr();
        if (loginAttemptService.isBlocked(attemptKey)) {
            request.setAttribute("error", "登录尝试次数过多，请 10 分钟后再试");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            return;
        }

        try {
            User user = userDAO.authenticate(username, password);
            if (user == null) {
                loginAttemptService.recordFailure(attemptKey);
                request.setAttribute("error", "用户名、密码不正确，或账号已被停用");
                request.setAttribute("username", username);
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
                return;
            }

            loginAttemptService.reset(attemptKey);
            HttpSession existingSession = request.getSession(false);
            String redirect = existingSession == null
                    ? null
                    : (String) existingSession.getAttribute("loginRedirect");
            if (existingSession != null) {
                existingSession.invalidate();
            }
            HttpSession session = request.getSession(true);
            session.setAttribute("currentUser", user);
            session.setAttribute("userSessionVersion", user.getSessionVersion());
            session.setAttribute("lastUserValidation", System.currentTimeMillis());
            session.setMaxInactiveInterval(60 * 60 * 2);

            String target = redirect != null && redirect.startsWith(request.getContextPath() + "/")
                    ? redirect
                    : request.getContextPath() + dashboardFor(user);
            response.sendRedirect(target);
        } catch (SQLException exception) {
            throw new ServletException("登录服务暂时不可用", exception);
        }
    }

    static String dashboardFor(User user) {
        return switch (user.getRole()) {
            case "ADMIN" -> "/admin/dashboard";
            case "COUNSELOR" -> "/counselor/dashboard";
            default -> "/student/dashboard";
        };
    }

    private User currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session == null ? null : (User) session.getAttribute("currentUser");
    }
}
