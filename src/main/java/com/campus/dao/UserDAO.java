package com.campus.dao;

import com.campus.model.User;
import com.campus.util.DBUtil;
import com.campus.util.PasswordUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {
    private static final String BASE_COLUMNS =
            "id, username, real_name, role, student_no, college, phone, gender, bio, status, session_version, created_at";

    public User findByUsername(String username) throws SQLException {
        String sql = "SELECT " + BASE_COLUMNS + " FROM users WHERE username = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, username);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    public User findById(long id) throws SQLException {
        String sql = "SELECT " + BASE_COLUMNS + " FROM users WHERE id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    public User authenticate(String username, String password) throws SQLException {
        User user = findByUsername(username);
        if (user == null || !"ACTIVE".equals(user.getStatus())) {
            return null;
        }
        String sql = "SELECT password_hash FROM users WHERE id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, user.getId());
            try (ResultSet resultSet = statement.executeQuery()) {
                if (resultSet.next() && PasswordUtil.matches(password, resultSet.getString("password_hash"))) {
                    return user;
                }
            }
        }
        return null;
    }

    public long createStudent(String username, String password, String realName, String studentNo,
                              String college, String phone, String gender) throws SQLException {
        String sql = """
                INSERT INTO users
                    (username, password_hash, real_name, role, student_no, college, phone, gender, status)
                VALUES (?, ?, ?, 'STUDENT', ?, ?, ?, ?, 'ACTIVE')
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, username);
            statement.setString(2, PasswordUtil.hash(password));
            statement.setString(3, realName);
            statement.setString(4, studentNo);
            statement.setString(5, college);
            statement.setString(6, phone);
            statement.setString(7, gender);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                return keys.next() ? keys.getLong(1) : -1;
            }
        }
    }

    public long createCounselor(String username, String password, String realName, String gender, String title,
                                String specialties, String introduction, String office,
                                int experienceYears, String availableWeekdays, String phone)
            throws SQLException {
        String userSql = """
                INSERT INTO users
                    (username, password_hash, real_name, role, college, phone, gender, status)
                VALUES (?, ?, ?, 'COUNSELOR', '学生心理健康中心', ?, ?, 'ACTIVE')
                """;
        String profileSql = """
                INSERT INTO counselor_profiles
                    (user_id, title, specialties, introduction, office, experience_years,
                     avatar_tone, available_weekdays)
                VALUES (?, ?, ?, ?, ?, ?, 'sage', ?)
                """;
        try (Connection connection = DBUtil.getConnection()) {
            connection.setAutoCommit(false);
            try {
                long userId;
                try (PreparedStatement userStatement = connection.prepareStatement(
                        userSql, Statement.RETURN_GENERATED_KEYS)) {
                    userStatement.setString(1, username);
                    userStatement.setString(2, PasswordUtil.hash(password));
                    userStatement.setString(3, realName);
                    userStatement.setString(4, phone);
                    userStatement.setString(5, gender);
                    userStatement.executeUpdate();
                    try (ResultSet keys = userStatement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            connection.rollback();
                            return -1;
                        }
                        userId = keys.getLong(1);
                    }
                }
                try (PreparedStatement profileStatement = connection.prepareStatement(profileSql)) {
                    profileStatement.setLong(1, userId);
                    profileStatement.setString(2, title);
                    profileStatement.setString(3, specialties);
                    profileStatement.setString(4, introduction);
                    profileStatement.setString(5, office);
                    profileStatement.setInt(6, experienceYears);
                    profileStatement.setString(7, availableWeekdays);
                    profileStatement.executeUpdate();
                }
                connection.commit();
                return userId;
            } catch (SQLException exception) {
                connection.rollback();
                throw exception;
            } finally {
                connection.setAutoCommit(true);
            }
        }
    }

    public boolean usernameExists(String username) throws SQLException {
        return exists("SELECT 1 FROM users WHERE username = ?", username);
    }

    public boolean studentNoExists(String studentNo) throws SQLException {
        return exists("SELECT 1 FROM users WHERE student_no = ?", studentNo);
    }

    public List<User> findAll() throws SQLException {
        List<User> users = new ArrayList<>();
        String sql = "SELECT " + BASE_COLUMNS + " FROM users ORDER BY FIELD(role, 'ADMIN', 'COUNSELOR', 'STUDENT'), created_at DESC";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                users.add(map(resultSet));
            }
        }
        return users;
    }

    public boolean updateStatus(long userId, String status) throws SQLException {
        String sql = "UPDATE users SET status = ? WHERE id = ? AND role <> 'ADMIN'";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, status);
            statement.setLong(2, userId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean updateProfile(long userId, String realName, String college,
                                 String phone, String gender, String bio) throws SQLException {
        String sql = """
                UPDATE users
                SET real_name = ?, college = ?, phone = ?, gender = ?, bio = ?
                WHERE id = ? AND status = 'ACTIVE'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, realName);
            statement.setString(2, college);
            statement.setString(3, phone);
            statement.setString(4, gender);
            statement.setString(5, bio);
            statement.setLong(6, userId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean changePassword(long userId, String currentPassword, String newPassword)
            throws SQLException {
        String selectSql = "SELECT password_hash FROM users WHERE id = ? AND status = 'ACTIVE'";
        String updateSql = """
                UPDATE users
                SET password_hash = ?, session_version = session_version + 1
                WHERE id = ?
                """;
        try (Connection connection = DBUtil.getConnection()) {
            try (PreparedStatement select = connection.prepareStatement(selectSql)) {
                select.setLong(1, userId);
                try (ResultSet resultSet = select.executeQuery()) {
                    if (!resultSet.next()
                            || !PasswordUtil.matches(currentPassword, resultSet.getString("password_hash"))) {
                        return false;
                    }
                }
            }
            try (PreparedStatement update = connection.prepareStatement(updateSql)) {
                update.setString(1, PasswordUtil.hash(newPassword));
                update.setLong(2, userId);
                return update.executeUpdate() == 1;
            }
        }
    }

    public boolean resetPassword(long userId, String newPassword) throws SQLException {
        String sql = """
                UPDATE users
                SET password_hash = ?, session_version = session_version + 1
                WHERE id = ? AND role <> 'ADMIN'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, PasswordUtil.hash(newPassword));
            statement.setLong(2, userId);
            return statement.executeUpdate() == 1;
        }
    }

    private boolean exists(String sql, String value) throws SQLException {
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, value);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next();
            }
        }
    }

    private User map(ResultSet resultSet) throws SQLException {
        User user = new User();
        user.setId(resultSet.getLong("id"));
        user.setUsername(resultSet.getString("username"));
        user.setRealName(resultSet.getString("real_name"));
        user.setRole(resultSet.getString("role"));
        user.setStudentNo(resultSet.getString("student_no"));
        user.setCollege(resultSet.getString("college"));
        user.setPhone(resultSet.getString("phone"));
        user.setGender(resultSet.getString("gender"));
        user.setBio(resultSet.getString("bio"));
        user.setStatus(resultSet.getString("status"));
        user.setSessionVersion(resultSet.getInt("session_version"));
        user.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        return user;
    }
}
