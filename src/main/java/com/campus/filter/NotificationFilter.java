package com.campus.filter;

import com.campus.dao.NotificationDAO;
import com.campus.model.User;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebFilter("/*")
public class NotificationFilter implements Filter {
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        if (!httpRequest.getServletPath().startsWith("/assets/")) {
            HttpSession session = httpRequest.getSession(false);
            User user = session == null ? null : (User) session.getAttribute("currentUser");
            if (user != null) {
                try {
                    httpRequest.setAttribute(
                            "unreadNotifications", notificationDAO.countUnread(user.getId()));
                } catch (SQLException exception) {
                    httpRequest.setAttribute("unreadNotifications", 0);
                }
            }
        }
        chain.doFilter(request, response);
    }
}
