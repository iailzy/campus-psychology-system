package com.campus.dao;

import com.campus.model.Appointment;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class AppointmentDAO {
    private static final String SELECT_JOIN = """
            SELECT a.id, a.student_id, s.real_name AS student_name, s.student_no,
                   a.counselor_id, c.real_name AS counselor_name, a.appointment_date,
                   a.time_slot, a.reason, a.status, a.review_note, a.created_at,
                   r.id AS record_id, f.id AS feedback_id, f.rating AS feedback_rating
            FROM appointments a
            JOIN users s ON s.id = a.student_id
            JOIN users c ON c.id = a.counselor_id
            LEFT JOIN counseling_records r ON r.appointment_id = a.id
            LEFT JOIN appointment_feedback f ON f.appointment_id = a.id
            """;

    private static final String ORDER_BY = """
             ORDER BY CASE a.status
                        WHEN 'PENDING' THEN 1
                        WHEN 'APPROVED' THEN 2
                        WHEN 'COMPLETED' THEN 3
                        WHEN 'CANCELLED' THEN 4
                        ELSE 5
                      END,
                      CASE WHEN a.status IN ('PENDING', 'APPROVED') THEN a.appointment_date END ASC,
                      a.appointment_date DESC, a.time_slot ASC
            """;

    public boolean create(long studentId, long counselorId, LocalDate date,
                          String timeSlot, String reason) throws SQLException {
        String lockSql = "SELECT user_id FROM counselor_profiles WHERE user_id = ? FOR UPDATE";
        String duplicateSql = """
                SELECT COUNT(*) FROM appointments
                WHERE counselor_id = ? AND appointment_date = ? AND time_slot = ?
                  AND status IN ('PENDING', 'APPROVED')
                """;
        String insertSql = """
                INSERT INTO appointments (student_id, counselor_id, appointment_date, time_slot, reason, status)
                VALUES (?, ?, ?, ?, ?, 'PENDING')
                """;
        try (Connection connection = DBUtil.getConnection()) {
            connection.setAutoCommit(false);
            try {
                try (PreparedStatement lock = connection.prepareStatement(lockSql)) {
                    lock.setLong(1, counselorId);
                    try (ResultSet resultSet = lock.executeQuery()) {
                        if (!resultSet.next()) {
                            connection.rollback();
                            return false;
                        }
                    }
                }
                try (PreparedStatement duplicate = connection.prepareStatement(duplicateSql)) {
                    duplicate.setLong(1, counselorId);
                    duplicate.setDate(2, Date.valueOf(date));
                    duplicate.setString(3, timeSlot);
                    try (ResultSet resultSet = duplicate.executeQuery()) {
                        if (resultSet.next() && resultSet.getInt(1) > 0) {
                            connection.rollback();
                            return false;
                        }
                    }
                }
                try (PreparedStatement insert = connection.prepareStatement(insertSql)) {
                    insert.setLong(1, studentId);
                    insert.setLong(2, counselorId);
                    insert.setDate(3, Date.valueOf(date));
                    insert.setString(4, timeSlot);
                    insert.setString(5, reason);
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

    public List<Appointment> findForStudent(long studentId) throws SQLException {
        return queryList(SELECT_JOIN + " WHERE a.student_id = ?" + ORDER_BY, studentId);
    }

    public List<Appointment> findForCounselor(long counselorId) throws SQLException {
        return queryList(SELECT_JOIN + " WHERE a.counselor_id = ?" + ORDER_BY, counselorId);
    }

    public List<Appointment> findPendingForCounselor(long counselorId) throws SQLException {
        return queryList(SELECT_JOIN + """
                 WHERE a.counselor_id = ? AND a.status = 'PENDING'
                 ORDER BY a.appointment_date ASC, a.time_slot ASC
                """, counselorId);
    }

    public Appointment findUpcomingForStudent(long studentId) throws SQLException {
        String sql = SELECT_JOIN + """
                 WHERE a.student_id = ? AND a.status IN ('PENDING', 'APPROVED')
                   AND a.appointment_date >= CURDATE()
                 ORDER BY a.appointment_date ASC, a.time_slot ASC
                 LIMIT 1
                """;
        return queryOne(sql, studentId);
    }

    public Appointment findUpcomingForCounselor(long counselorId) throws SQLException {
        String sql = SELECT_JOIN + """
                 WHERE a.counselor_id = ? AND a.status = 'APPROVED'
                   AND a.appointment_date >= CURDATE()
                 ORDER BY a.appointment_date ASC, a.time_slot ASC
                 LIMIT 1
                """;
        return queryOne(sql, counselorId);
    }

    public Appointment findDetailsById(long appointmentId) throws SQLException {
        return queryOne(SELECT_JOIN + " WHERE a.id = ?", appointmentId);
    }

    public Appointment findForStudent(long appointmentId, long studentId) throws SQLException {
        String sql = SELECT_JOIN + " WHERE a.id = ? AND a.student_id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, appointmentId);
            statement.setLong(2, studentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    public List<String> findTakenSlots(long counselorId, LocalDate date) throws SQLException {
        String sql = """
                SELECT time_slot FROM appointments
                WHERE counselor_id = ? AND appointment_date = ?
                  AND status IN ('PENDING', 'APPROVED', 'COMPLETED')
                ORDER BY time_slot
                """;
        List<String> slots = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, counselorId);
            statement.setDate(2, Date.valueOf(date));
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    slots.add(resultSet.getString("time_slot"));
                }
            }
        }
        return slots;
    }

    public Appointment findForRecord(long appointmentId, long counselorId) throws SQLException {
        String sql = SELECT_JOIN + """
                 WHERE a.id = ? AND a.counselor_id = ? AND a.status IN ('APPROVED', 'COMPLETED')
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, appointmentId);
            statement.setLong(2, counselorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    public boolean review(long appointmentId, long counselorId, String status, String note) throws SQLException {
        if (!"APPROVED".equals(status) && !"REJECTED".equals(status)) {
            return false;
        }
        String sql = """
                UPDATE appointments
                SET status = ?, review_note = ?, reviewed_at = NOW()
                WHERE id = ? AND counselor_id = ? AND status = 'PENDING'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, status);
            statement.setString(2, note);
            statement.setLong(3, appointmentId);
            statement.setLong(4, counselorId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean cancel(long appointmentId, long studentId) throws SQLException {
        String sql = """
                UPDATE appointments
                SET status = 'CANCELLED'
                WHERE id = ? AND student_id = ? AND status IN ('PENDING', 'APPROVED')
                  AND appointment_date >= CURDATE()
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, appointmentId);
            statement.setLong(2, studentId);
            return statement.executeUpdate() == 1;
        }
    }

    public List<Appointment> findAll() throws SQLException {
        return queryList(SELECT_JOIN + ORDER_BY);
    }

    public List<Appointment> findRecent(int limit) throws SQLException {
        String sql = SELECT_JOIN + " ORDER BY a.created_at DESC LIMIT ?";
        List<Appointment> appointments = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    appointments.add(map(resultSet));
                }
            }
        }
        return appointments;
    }

    private List<Appointment> queryList(String sql, long parameter) throws SQLException {
        List<Appointment> appointments = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    appointments.add(map(resultSet));
                }
            }
        }
        return appointments;
    }

    private List<Appointment> queryList(String sql) throws SQLException {
        List<Appointment> appointments = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                appointments.add(map(resultSet));
            }
        }
        return appointments;
    }

    private Appointment queryOne(String sql, long parameter) throws SQLException {
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    private Appointment map(ResultSet resultSet) throws SQLException {
        Appointment appointment = new Appointment();
        appointment.setId(resultSet.getLong("id"));
        appointment.setStudentId(resultSet.getLong("student_id"));
        appointment.setStudentName(resultSet.getString("student_name"));
        appointment.setStudentNo(resultSet.getString("student_no"));
        appointment.setCounselorId(resultSet.getLong("counselor_id"));
        appointment.setCounselorName(resultSet.getString("counselor_name"));
        appointment.setAppointmentDate(TimeUtil.date(resultSet, "appointment_date"));
        appointment.setTimeSlot(resultSet.getString("time_slot"));
        appointment.setReason(resultSet.getString("reason"));
        appointment.setStatus(resultSet.getString("status"));
        appointment.setReviewNote(resultSet.getString("review_note"));
        appointment.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        long recordId = resultSet.getLong("record_id");
        appointment.setRecordId(resultSet.wasNull() ? null : recordId);
        long feedbackId = resultSet.getLong("feedback_id");
        appointment.setFeedbackId(resultSet.wasNull() ? null : feedbackId);
        int feedbackRating = resultSet.getInt("feedback_rating");
        appointment.setFeedbackRating(resultSet.wasNull() ? null : feedbackRating);
        return appointment;
    }
}
