package com.campus.controller;

import com.campus.dao.NotificationDAO;
import com.campus.model.Notification;
import com.campus.model.User;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/notifications")
public class NotificationServlet extends BaseServlet {
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long readId = WebUtil.longParam(request, "read");
        try {
            if (readId > 0) {
                String link = notificationDAO.findLink(readId, user.getId());
                notificationDAO.markRead(readId, user.getId());
                redirect(request, response, WebUtil.safeRedirect(link, "/notifications"));
                return;
            }
            List<Notification> notifications = notificationDAO.findForUser(user.getId());
            request.setAttribute("notifications", notifications);
            request.setAttribute("unreadCount", notificationDAO.countUnread(user.getId()));
            request.setAttribute("pageTitle", "消息中心");
            request.setAttribute("pageKicker", "预约与系统提醒");
            request.setAttribute("activeNav", "notifications");
            view(request, response, "notifications");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            boolean changed = notificationDAO.markAllRead(user.getId());
            flash(request, changed ? "Success" : "Error",
                    changed ? "所有消息已标记为已读" : "没有未读消息");
            redirect(request, response, "/notifications");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
