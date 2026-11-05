package com.campus.controller;

import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

public abstract class BaseServlet extends HttpServlet {
    protected User currentUser(HttpServletRequest request) {
        return (User) request.getSession().getAttribute("currentUser");
    }

    protected void view(HttpServletRequest request, HttpServletResponse response, String path)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/" + path + ".jsp").forward(request, response);
    }

    protected void flash(HttpServletRequest request, String type, String message) {
        request.getSession().setAttribute("flash" + type, message);
    }

    protected void redirect(HttpServletRequest request, HttpServletResponse response, String path)
            throws IOException {
        response.sendRedirect(request.getContextPath() + path);
    }

    protected ServletException databaseError(SQLException exception) {
        return new ServletException("数据库操作失败", exception);
    }
}
