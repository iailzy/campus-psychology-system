package com.campus.dao;

import com.campus.model.CounselingRecord;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CounselingRecordDAO {
    private static final String SELECT_JOIN = """
            SELECT r.id, r.appointment_id, r.student_id, r.counselor_id,
                   s.real_name AS student_name, c.real_name AS counselor_name,
                   a.appointment_date, r.summary, r.assessment, r.suggestion,
                   r.follow_up, r.visible_to_student, r.created_at
            FROM counseling_records r
            JOIN appointments a ON a.id = r.appointment_id
            JOIN users s ON s.id = r.student_id
            JOIN users c ON c.id = r.counselor_id
            """;

    public boolean saveAndComplete(long appointmentId, long counselorId, String summary, String assessment,
                                   String suggestion, String followUp, boolean visibleToStudent) throws SQLException {
        String validateSql = """
                SELECT student_id FROM appointments
                WHERE id = ? AND counselor_id = ? AND status IN ('APPROVED', 'COMPLETED')
                FOR UPDATE
                """;
        String insertSql = """
                INSERT INTO counseling_records
                    (appointment_id, student_id, counselor_id, summary, assessment, suggestion, follow_up, visible_to_student)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE
                    summary = VALUES(summary),
                    assessment = VALUES(assessment),
                    suggestion = VALUES(suggestion),
                    follow_up = VALUES(follow_up),
                    visible_to_student = VALUES(visible_to_student)
                """;
        String updateSql = "UPDATE appointments SET status = 'COMPLETED' WHERE id = ? AND counselor_id = ?";

        try (Connection connection = DBUtil.getConnection()) {
            connection.setAutoCommit(false);
            try {
                long studentId;
                try (PreparedStatement validate = connection.prepareStatement(validateSql)) {
                    validate.setLong(1, appointmentId);
                    validate.setLong(2, counselorId);
                    try (ResultSet resultSet = validate.executeQuery()) {
                        if (!resultSet.next()) {
                            connection.rollback();
                            return false;
                        }
                        studentId = resultSet.getLong("student_id");
                    }
                }
                try (PreparedStatement insert = connection.prepareStatement(insertSql)) {
                    insert.setLong(1, appointmentId);
                    insert.setLong(2, studentId);
                    insert.setLong(3, counselorId);
                    insert.setString(4, summary);
                    insert.setString(5, assessment);
                    insert.setString(6, suggestion);
                    insert.setString(7, followUp);
                    insert.setBoolean(8, visibleToStudent);
                    insert.executeUpdate();
                }
                try (PreparedStatement update = connection.prepareStatement(updateSql)) {
                    update.setLong(1, appointmentId);
                    update.setLong(2, counselorId);
                    update.executeUpdate();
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

    public List<CounselingRecord> findVisibleForStudent(long studentId) throws SQLException {
        String sql = SELECT_JOIN + """
                 WHERE r.student_id = ? AND r.visible_to_student = 1
                 ORDER BY a.appointment_date DESC
                """;
        return queryList(sql, studentId);
    }

    public List<CounselingRecord> findForCounselor(long counselorId) throws SQLException {
        String sql = SELECT_JOIN + """
                 WHERE r.counselor_id = ?
                 ORDER BY a.appointment_date DESC
                """;
        return queryList(sql, counselorId);
    }

    public CounselingRecord findByAppointment(long appointmentId, long counselorId) throws SQLException {
        String sql = SELECT_JOIN + " WHERE r.appointment_id = ? AND r.counselor_id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, appointmentId);
            statement.setLong(2, counselorId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    private List<CounselingRecord> queryList(String sql, long parameter) throws SQLException {
        List<CounselingRecord> records = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    records.add(map(resultSet));
                }
            }
        }
        return records;
    }

    private CounselingRecord map(ResultSet resultSet) throws SQLException {
        CounselingRecord record = new CounselingRecord();
        record.setId(resultSet.getLong("id"));
        record.setAppointmentId(resultSet.getLong("appointment_id"));
        record.setStudentName(resultSet.getString("student_name"));
        record.setCounselorName(resultSet.getString("counselor_name"));
        record.setAppointmentDate(TimeUtil.date(resultSet, "appointment_date"));
        record.setSummary(resultSet.getString("summary"));
        record.setAssessment(resultSet.getString("assessment"));
        record.setSuggestion(resultSet.getString("suggestion"));
        record.setFollowUp(resultSet.getString("follow_up"));
        record.setVisibleToStudent(resultSet.getBoolean("visible_to_student"));
        record.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        return record;
    }
}
