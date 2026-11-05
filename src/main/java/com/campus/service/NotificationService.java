package com.campus.service;

import com.campus.dao.NotificationDAO;

import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class NotificationService {
    private static final Logger LOGGER = Logger.getLogger(NotificationService.class.getName());
    private final NotificationDAO notificationDAO = new NotificationDAO();

    public void notifyUser(long userId, String type, String title, String content, String link) {
        try {
            notificationDAO.create(userId, type, title, content, link);
        } catch (SQLException exception) {
            LOGGER.log(Level.WARNING, "Unable to create user notification", exception);
        }
    }

    public void notifyRole(String role, String type, String title, String content, String link) {
        try {
            notificationDAO.createForRole(role, type, title, content, link);
        } catch (SQLException exception) {
            LOGGER.log(Level.WARNING, "Unable to create role notification", exception);
        }
    }
}
