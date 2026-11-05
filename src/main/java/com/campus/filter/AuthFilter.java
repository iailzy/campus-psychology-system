package com.campus.filter;

import com.campus.dao.UserDAO;
import com.campus.model.User;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebFilter("/*")
public class AuthFilter implements Filter {
    private static final Logger LOGGER = Logger.getLogger(AuthFilter.class.getName());
    private static final long USER_REVALIDATION_INTERVAL_MILLIS = 30_000;
    private static final Set<String> PUBLIC_PREFIXES = Set.of(
            "/login", "/register", "/help", "/assets/", "/index.jsp", "/favicon.ico"
    );
    private final UserDAO userDAO = new UserDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = httpRequest.getServletPath();

        if (isPublic(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("currentUser");
        if (user == null) {
            String target = httpRequest.getRequestURI();
            if (httpRequest.getQueryString() != null) {
                target += "?" + httpRequest.getQueryString();
            }
            session = httpRequest.getSession(true);
            session.setAttribute("loginRedirect", target);
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
            return;
        }

        Long lastValidation = (Long) session.getAttribute("lastUserValidation");
        Integer sessionVersion = (Integer) session.getAttribute("userSessionVersion");
        long now = System.currentTimeMillis();
        if (lastValidation == null || now - lastValidation > USER_REVALIDATION_INTERVAL_MILLIS) {
            try {
                User refreshedUser = userDAO.findById(user.getId());
                if (refreshedUser == null || !"ACTIVE".equals(refreshedUser.getStatus())) {
                    session.invalidate();
                    httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
                    return;
                }
                if (sessionVersion != null && refreshedUser.getSessionVersion() != sessionVersion) {
                    session.invalidate();
                    httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
                    return;
                }
                user = refreshedUser;
                session.setAttribute("currentUser", user);
                session.setAttribute("userSessionVersion", refreshedUser.getSessionVersion());
                session.setAttribute("lastUserValidation", now);
            } catch (SQLException exception) {
                // Keep the existing authenticated session during a transient database failure.
                LOGGER.log(Level.WARNING, "Unable to revalidate user session", exception);
            }
        }

        if (path.startsWith("/admin/") && !user.isAdmin()
                || path.startsWith("/counselor/") && !user.isCounselor()
                || path.startsWith("/student/") && !user.isStudent()) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean isPublic(String path) {
        if (path == null || path.isBlank() || "/".equals(path)) {
            return true;
        }
        return PUBLIC_PREFIXES.stream().anyMatch(prefix ->
                prefix.endsWith("/") ? path.startsWith(prefix) : path.equals(prefix));
    }
}
