package com.campus.dao;

import com.campus.model.Assessment;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class AssessmentDAO {
    private static final String SELECT_JOIN = """
            SELECT a.id, a.student_id, u.real_name AS student_name, a.type, a.score,
                   a.risk_level, a.needs_follow_up, a.follow_up_status, a.follow_up_note,
                   a.assigned_counselor_id, ac.real_name AS assigned_counselor_name, a.created_at
            FROM assessments a
            JOIN users u ON u.id = a.student_id
            LEFT JOIN users ac ON ac.id = a.assigned_counselor_id
            """;

    public long create(long studentId, String type, int score, String riskLevel,
                       boolean needsFollowUp, int[] answers) throws SQLException {
        String assessmentSql = """
                INSERT INTO assessments
                    (student_id, type, score, risk_level, needs_follow_up)
                VALUES (?, ?, ?, ?, ?)
                """;
        String answerSql = """
                INSERT INTO assessment_answers (assessment_id, question_no, score)
                VALUES (?, ?, ?)
                """;
        try (Connection connection = DBUtil.getConnection()) {
            connection.setAutoCommit(false);
            try {
                long assessmentId;
                try (PreparedStatement statement = connection.prepareStatement(
                        assessmentSql, Statement.RETURN_GENERATED_KEYS)) {
                    statement.setLong(1, studentId);
                    statement.setString(2, type);
                    statement.setInt(3, score);
                    statement.setString(4, riskLevel);
                    statement.setBoolean(5, needsFollowUp);
                    statement.executeUpdate();
                    try (ResultSet keys = statement.getGeneratedKeys()) {
                        if (!keys.next()) {
                            connection.rollback();
                            return -1;
                        }
                        assessmentId = keys.getLong(1);
                    }
                }
                try (PreparedStatement statement = connection.prepareStatement(answerSql)) {
                    for (int index = 0; index < answers.length; index++) {
                        statement.setLong(1, assessmentId);
                        statement.setInt(2, index + 1);
                        statement.setInt(3, answers[index]);
                        statement.addBatch();
                    }
                    statement.executeBatch();
                }
                connection.commit();
                return assessmentId;
            } catch (SQLException exception) {
                connection.rollback();
                throw exception;
            } finally {
                connection.setAutoCommit(true);
            }
        }
    }

    public List<Assessment> findByStudent(long studentId) throws SQLException {
        String sql = SELECT_JOIN + " WHERE a.student_id = ? ORDER BY a.created_at DESC";
        return queryList(sql, studentId);
    }

    public List<Assessment> findAllForCounselor() throws SQLException {
        String sql = SELECT_JOIN + """
                 ORDER BY CASE a.risk_level
                            WHEN 'SEVERE' THEN 1
                            WHEN 'HIGH' THEN 2
                            WHEN 'MODERATE' THEN 3
                            WHEN 'MILD' THEN 4
                            ELSE 5
                          END,
                          CASE WHEN a.follow_up_status = 'CLOSED' THEN 1 ELSE 0 END,
                          a.created_at DESC
                 LIMIT 100
                """;
        List<Assessment> assessments = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                assessments.add(map(resultSet));
            }
        }
        return assessments;
    }

    public Assessment findForStudent(long assessmentId, long studentId) throws SQLException {
        String sql = SELECT_JOIN + " WHERE a.id = ? AND a.student_id = ?";
        return queryOneWithAnswers(sql, assessmentId, studentId);
    }

    public Assessment findForCounselor(long assessmentId) throws SQLException {
        String sql = SELECT_JOIN + " WHERE a.id = ?";
        return queryOneWithAnswers(sql, assessmentId, null);
    }

    public int countHighRisk() throws SQLException {
        String sql = """
                SELECT COUNT(*) FROM assessments
                WHERE (risk_level IN ('HIGH', 'SEVERE') OR needs_follow_up = 1)
                  AND follow_up_status <> 'CLOSED'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            return resultSet.next() ? resultSet.getInt(1) : 0;
        }
    }

    public boolean updateFollowUp(long assessmentId, long counselorId,
                                  String followUpStatus, String followUpNote) throws SQLException {
        String sql = """
                UPDATE assessments
                SET follow_up_status = ?, follow_up_note = ?, assigned_counselor_id = ?
                WHERE id = ?
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, followUpStatus);
            statement.setString(2, followUpNote);
            statement.setLong(3, counselorId);
            statement.setLong(4, assessmentId);
            return statement.executeUpdate() == 1;
        }
    }

    private List<Assessment> queryList(String sql, long parameter) throws SQLException {
        List<Assessment> assessments = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, parameter);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    Assessment assessment = map(resultSet);
                    assessment.setAnswers(findAnswers(assessment.getId()));
                    assessments.add(assessment);
                }
            }
        }
        return assessments;
    }

    private Assessment queryOneWithAnswers(String sql, long assessmentId, Long studentId)
            throws SQLException {
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, assessmentId);
            if (studentId != null) {
                statement.setLong(2, studentId);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                Assessment assessment = map(resultSet);
                assessment.setAnswers(findAnswers(assessmentId));
                return assessment;
            }
        }
    }

    private List<Integer> findAnswers(long assessmentId) throws SQLException {
        String sql = """
                SELECT score FROM assessment_answers
                WHERE assessment_id = ? ORDER BY question_no
                """;
        List<Integer> answers = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, assessmentId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    answers.add(resultSet.getInt("score"));
                }
            }
        }
        return answers;
    }

    private Assessment map(ResultSet resultSet) throws SQLException {
        Assessment assessment = new Assessment();
        assessment.setId(resultSet.getLong("id"));
        assessment.setStudentId(resultSet.getLong("student_id"));
        assessment.setStudentName(resultSet.getString("student_name"));
        assessment.setType(resultSet.getString("type"));
        assessment.setScore(resultSet.getInt("score"));
        assessment.setRiskLevel(resultSet.getString("risk_level"));
        assessment.setNeedsFollowUp(resultSet.getBoolean("needs_follow_up"));
        assessment.setFollowUpStatus(resultSet.getString("follow_up_status"));
        assessment.setFollowUpNote(resultSet.getString("follow_up_note"));
        long assignedCounselorId = resultSet.getLong("assigned_counselor_id");
        assessment.setAssignedCounselorId(resultSet.wasNull() ? null : assignedCounselorId);
        assessment.setAssignedCounselorName(resultSet.getString("assigned_counselor_name"));
        assessment.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        return assessment;
    }
}
