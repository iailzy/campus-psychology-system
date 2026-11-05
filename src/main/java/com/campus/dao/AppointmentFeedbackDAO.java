package com.campus.dao;

import com.campus.model.AppointmentFeedback;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AppointmentFeedbackDAO {
    public AppointmentFeedback findByAppointment(long appointmentId, long studentId) throws SQLException {
        String sql = """
                SELECT id, appointment_id, rating, comment, created_at
                FROM appointment_feedback
                WHERE appointment_id = ? AND student_id = ?
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, appointmentId);
            statement.setLong(2, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                AppointmentFeedback feedback = new AppointmentFeedback();
                feedback.setId(resultSet.getLong("id"));
                feedback.setAppointmentId(resultSet.getLong("appointment_id"));
                feedback.setRating(resultSet.getInt("rating"));
                feedback.setComment(resultSet.getString("comment"));
                feedback.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
                return feedback;
            }
        }
    }

    public boolean saveOrUpdate(long appointmentId, long studentId, int rating, String comment)
            throws SQLException {
        String validateSql = """
                SELECT counselor_id FROM appointments
                WHERE id = ? AND student_id = ? AND status = 'COMPLETED'
                """;
        String updateSql = """
                UPDATE appointment_feedback
                SET rating = ?, comment = ?, created_at = CURRENT_TIMESTAMP
                WHERE appointment_id = ? AND student_id = ?
                """;
        String insertSql = """
                INSERT INTO appointment_feedback (appointment_id, student_id, counselor_id, rating, comment)
                VALUES (?, ?, ?, ?, ?)
                """;

        try (Connection connection = DBUtil.getConnection()) {
            connection.setAutoCommit(false);
            try {
                long counselorId;
                try (PreparedStatement validate = connection.prepareStatement(validateSql)) {
                    validate.setLong(1, appointmentId);
                    validate.setLong(2, studentId);
                    try (ResultSet resultSet = validate.executeQuery()) {
                        if (!resultSet.next()) {
                            connection.rollback();
                            return false;
                        }
                        counselorId = resultSet.getLong("counselor_id");
                    }
                }
                try (PreparedStatement update = connection.prepareStatement(updateSql)) {
                    update.setInt(1, rating);
                    update.setString(2, comment);
                    update.setLong(3, appointmentId);
                    update.setLong(4, studentId);
                    if (update.executeUpdate() > 0) {
                        connection.commit();
                        return true;
                    }
                }
                try (PreparedStatement insert = connection.prepareStatement(insertSql)) {
                    insert.setLong(1, appointmentId);
                    insert.setLong(2, studentId);
                    insert.setLong(3, counselorId);
                    insert.setInt(4, rating);
                    insert.setString(5, comment);
                    insert.executeUpdate();
                }
                connection.commit();
                return true;
            } catch (SQLException exception) {
                connection.rollback();
                throw exception;
            } finally {
                connection.setAutoCommit(true);
            }
        }
    }
}
