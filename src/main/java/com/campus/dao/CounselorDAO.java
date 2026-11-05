package com.campus.dao;

import com.campus.model.Counselor;
import com.campus.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CounselorDAO {
    private static final String SELECT_JOIN = """
            SELECT u.id, u.real_name, p.title, p.specialties, p.introduction, p.office,
                   p.experience_years, p.avatar_tone, p.available_weekdays
            FROM users u
            JOIN counselor_profiles p ON p.user_id = u.id
            WHERE u.role = 'COUNSELOR' AND u.status = 'ACTIVE'
            """;

    public List<Counselor> findActive() throws SQLException {
        List<Counselor> counselors = new ArrayList<>();
        String sql = SELECT_JOIN + " ORDER BY u.id";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                counselors.add(map(resultSet));
            }
        }
        return counselors;
    }

    public Counselor findActiveById(long id) throws SQLException {
        String sql = SELECT_JOIN + " AND u.id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, id);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? map(resultSet) : null;
            }
        }
    }

    private Counselor map(ResultSet resultSet) throws SQLException {
        Counselor counselor = new Counselor();
        counselor.setId(resultSet.getLong("id"));
        counselor.setRealName(resultSet.getString("real_name"));
        counselor.setTitle(resultSet.getString("title"));
        counselor.setSpecialties(resultSet.getString("specialties"));
        counselor.setIntroduction(resultSet.getString("introduction"));
        counselor.setOffice(resultSet.getString("office"));
        counselor.setExperienceYears(resultSet.getInt("experience_years"));
        counselor.setAvatarTone(resultSet.getString("avatar_tone"));
        counselor.setAvailableWeekdays(resultSet.getString("available_weekdays"));
        return counselor;
    }
}
