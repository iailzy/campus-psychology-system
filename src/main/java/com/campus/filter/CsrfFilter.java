package com.campus.filter;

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
import java.security.SecureRandom;
import java.util.HexFormat;

@WebFilter("/*")
public class CsrfFilter implements Filter {
    private static final SecureRandom RANDOM = new SecureRandom();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        if (httpRequest.getServletPath().startsWith("/assets/")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(true);
        if (session.getAttribute("csrfToken") == null) {
            byte[] randomBytes = new byte[24];
            RANDOM.nextBytes(randomBytes);
            session.setAttribute("csrfToken", HexFormat.of().formatHex(randomBytes));
        }

        if ("POST".equalsIgnoreCase(httpRequest.getMethod())) {
            String submittedToken = httpRequest.getParameter("_csrf");
            String sessionToken = String.valueOf(session.getAttribute("csrfToken"));
            if (submittedToken == null || !sessionToken.equals(submittedToken)) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "请求已过期，请刷新页面后重试");
                return;
            }
        }
        chain.doFilter(request, response);
    }
}
