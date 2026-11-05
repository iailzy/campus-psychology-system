package com.campus.dao;

import com.campus.model.Notification;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class NotificationDAO {
    public void create(long userId, String type, String title, String content, String link)
            throws SQLException {
        String sql = """
                INSERT INTO notifications (user_id, type, title, content, link)
                VALUES (?, ?, ?, ?, ?)
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            statement.setString(2, type);
            statement.setString(3, title);
            statement.setString(4, content);
            statement.setString(5, link);
            statement.executeUpdate();
        }
    }

    public void createForRole(String role, String type, String title, String content, String link)
            throws SQLException {
        String sql = """
                INSERT INTO notifications (user_id, type, title, content, link)
                SELECT id, ?, ?, ?, ? FROM users
                WHERE role = ? AND status = 'ACTIVE'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, type);
            statement.setString(2, title);
            statement.setString(3, content);
            statement.setString(4, link);
            statement.setString(5, role);
            statement.executeUpdate();
        }
    }

    public int countUnread(long userId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM notifications WHERE user_id = ? AND read_at IS NULL";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getInt(1) : 0;
            }
        }
    }

    public List<Notification> findForUser(long userId) throws SQLException {
        String sql = """
                SELECT id, type, title, content, link, read_at, created_at
                FROM notifications
                WHERE user_id = ?
                ORDER BY read_at IS NOT NULL, created_at DESC
                LIMIT 100
                """;
        List<Notification> notifications = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    notifications.add(map(resultSet));
                }
            }
        }
        return notifications;
    }

    public String findLink(long notificationId, long userId) throws SQLException {
        String sql = "SELECT link FROM notifications WHERE id = ? AND user_id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, notificationId);
            statement.setLong(2, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getString("link") : null;
            }
        }
    }

    public boolean markRead(long notificationId, long userId) throws SQLException {
        String sql = """
                UPDATE notifications SET read_at = NOW()
                WHERE id = ? AND user_id = ? AND read_at IS NULL
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, notificationId);
            statement.setLong(2, userId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean markAllRead(long userId) throws SQLException {
        String sql = "UPDATE notifications SET read_at = NOW() WHERE user_id = ? AND read_at IS NULL";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            return statement.executeUpdate() > 0;
        }
    }

    private Notification map(ResultSet resultSet) throws SQLException {
        Notification notification = new Notification();
        notification.setId(resultSet.getLong("id"));
        notification.setType(resultSet.getString("type"));
        notification.setTitle(resultSet.getString("title"));
        notification.setContent(resultSet.getString("content"));
        notification.setLink(resultSet.getString("link"));
        notification.setRead(resultSet.getTimestamp("read_at") != null);
        notification.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        return notification;
    }
}
