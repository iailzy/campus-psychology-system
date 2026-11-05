package com.campus.dao;

import com.campus.model.DashboardStats;
import com.campus.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DashboardDAO {
    public DashboardStats adminStats() throws SQLException {
        DashboardStats stats = new DashboardStats();
        try (Connection connection = DBUtil.getConnection()) {
            stats.setTotalStudents(count(connection, "SELECT COUNT(*) FROM users WHERE role = 'STUDENT'"));
            stats.setTotalCounselors(count(connection, "SELECT COUNT(*) FROM users WHERE role = 'COUNSELOR' AND status = 'ACTIVE'"));
            stats.setTotalAppointments(count(connection, "SELECT COUNT(*) FROM appointments"));
            stats.setPendingAppointments(count(connection, "SELECT COUNT(*) FROM appointments WHERE status = 'PENDING'"));
            stats.setCompletedAppointments(count(connection, "SELECT COUNT(*) FROM appointments WHERE status = 'COMPLETED'"));
            stats.setPostedTreeHoles(count(connection, "SELECT COUNT(*) FROM tree_hole_posts WHERE status = 'APPROVED'"));
            stats.setPendingTreeHoles(count(connection, "SELECT COUNT(*) FROM tree_hole_posts WHERE status = 'PENDING'"));
            stats.setActiveToday(count(connection, """
                    SELECT COUNT(DISTINCT student_id) FROM appointments
                    WHERE appointment_date = CURDATE() AND status IN ('APPROVED', 'COMPLETED')
                    """));
            stats.setAverageRating(average(connection, "SELECT AVG(rating) FROM appointment_feedback"));
            stats.setHighRiskAssessments(count(connection, """
                    SELECT COUNT(*) FROM assessments
                    WHERE (risk_level IN ('HIGH', 'SEVERE') OR needs_follow_up = 1)
                      AND follow_up_status <> 'CLOSED'
                    """));
        }
        return stats;
    }

    public DashboardStats studentStats(long studentId) throws SQLException {
        DashboardStats stats = new DashboardStats();
        try (Connection connection = DBUtil.getConnection()) {
            stats.setUpcomingAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments
                    WHERE student_id = ? AND status IN ('PENDING', 'APPROVED') AND appointment_date >= CURDATE()
                    """, studentId));
            stats.setCompletedAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments WHERE student_id = ? AND status = 'COMPLETED'
                    """, studentId));
            stats.setTotalAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments WHERE student_id = ?
                    """, studentId));
            stats.setPostedTreeHoles(count(connection, """
                    SELECT COUNT(*) FROM tree_hole_posts WHERE status = 'APPROVED'
                    """));
            stats.setTotalCounselors(count(connection, """
                    SELECT COUNT(*) FROM users WHERE role = 'COUNSELOR' AND status = 'ACTIVE'
                    """));
        }
        return stats;
    }

    public DashboardStats counselorStats(long counselorId) throws SQLException {
        DashboardStats stats = new DashboardStats();
        try (Connection connection = DBUtil.getConnection()) {
            stats.setPendingAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments WHERE counselor_id = ? AND status = 'PENDING'
                    """, counselorId));
            stats.setTodayAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments
                    WHERE counselor_id = ? AND appointment_date = CURDATE() AND status = 'APPROVED'
                    """, counselorId));
            stats.setCompletedAppointments(count(connection, """
                    SELECT COUNT(*) FROM appointments WHERE counselor_id = ? AND status = 'COMPLETED'
                    """, counselorId));
            stats.setTreeHoleReplies(count(connection, """
                    SELECT COUNT(*) FROM tree_hole_replies WHERE counselor_id = ?
                    """, counselorId));
            stats.setPendingTreeHoles(count(connection, """
                    SELECT COUNT(*) FROM tree_hole_posts WHERE status = 'PENDING'
                    """));
            stats.setAverageRating(average(connection,
                    "SELECT AVG(rating) FROM appointment_feedback WHERE counselor_id = ?", counselorId));
            stats.setHighRiskAssessments(count(connection, """
                    SELECT COUNT(*) FROM assessments
                    WHERE (risk_level IN ('HIGH', 'SEVERE') OR needs_follow_up = 1)
                      AND follow_up_status <> 'CLOSED'
                    """));
        }
        return stats;
    }

    private int count(Connection connection, String sql) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            return resultSet.next() ? resultSet.getInt(1) : 0;
        }
    }

    private int count(Connection connection, String sql, long parameter) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getInt(1) : 0;
            }
        }
    }

    private double average(Connection connection, String sql) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            return resultSet.next() ? resultSet.getDouble(1) : 0;
        }
    }

    private double average(Connection connection, String sql, long parameter) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getDouble(1) : 0;
            }
        }
    }
}
