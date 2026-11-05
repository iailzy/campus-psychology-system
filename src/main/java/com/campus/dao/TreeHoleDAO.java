package com.campus.dao;

import com.campus.model.TreeHolePost;
import com.campus.model.TreeHoleReply;
import com.campus.util.DBUtil;
import com.campus.util.TimeUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class TreeHoleDAO {
    private static final String SELECT_POSTS = """
            SELECT p.id, p.content, p.mood, p.status, p.support_count, p.created_at,
                   (SELECT COUNT(*) FROM tree_hole_replies r WHERE r.post_id = p.id) AS reply_count
            FROM tree_hole_posts p
            """;

    public void createPost(String content, String mood) throws SQLException {
        String sql = "INSERT INTO tree_hole_posts (content, mood, status) VALUES (?, ?, 'PENDING')";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, content);
            statement.setString(2, mood);
            statement.executeUpdate();
        }
    }

    public List<TreeHolePost> findApprovedWithReplies() throws SQLException {
        return findPosts(TreeHoleStatus.APPROVED, true);
    }

    public List<TreeHolePost> findRecentApproved(int limit) throws SQLException {
        String sql = SELECT_POSTS + """
                 WHERE p.status = 'APPROVED'
                 ORDER BY p.created_at DESC
                 LIMIT ?
                """;
        List<TreeHolePost> posts = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    posts.add(mapPost(resultSet));
                }
            }
        }
        return posts;
    }

    public List<TreeHolePost> findByStatus(String status) throws SQLException {
        return "ALL".equals(status) ? findPosts(null, false) : findPosts(status, false);
    }

    public List<TreeHolePost> findForModeration() throws SQLException {
        String sql = SELECT_POSTS + """
                 ORDER BY CASE p.status WHEN 'PENDING' THEN 1 WHEN 'APPROVED' THEN 2 ELSE 3 END,
                          p.created_at DESC
                """;
        return runPostQuery(sql);
    }

    public List<TreeHolePost> findForCounselor() throws SQLException {
        return findPosts(TreeHoleStatus.APPROVED, true);
    }

    public boolean moderate(long postId, String status, long moderatorId) throws SQLException {
        if (!"APPROVED".equals(status) && !"REJECTED".equals(status)) {
            return false;
        }
        String sql = """
                UPDATE tree_hole_posts
                SET status = ?, moderated_by = ?, moderated_at = NOW()
                WHERE id = ? AND status = 'PENDING'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, status);
            statement.setLong(2, moderatorId);
            statement.setLong(3, postId);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean addReply(long postId, long counselorId, String content) throws SQLException {
        String validateSql = "SELECT 1 FROM tree_hole_posts WHERE id = ? AND status = 'APPROVED'";
        String insertSql = """
                INSERT INTO tree_hole_replies (post_id, counselor_id, content)
                VALUES (?, ?, ?)
                """;
        try (Connection connection = DBUtil.getConnection()) {
            try (PreparedStatement validate = connection.prepareStatement(validateSql)) {
                validate.setLong(1, postId);
                try (ResultSet resultSet = validate.executeQuery()) {
                    if (!resultSet.next()) {
                        return false;
                    }
                }
            }
            try (PreparedStatement insert = connection.prepareStatement(insertSql)) {
                insert.setLong(1, postId);
                insert.setLong(2, counselorId);
                insert.setString(3, content);
                return insert.executeUpdate() == 1;
            }
        }
    }

    public int support(long postId) throws SQLException {
        String sql = """
                UPDATE tree_hole_posts
                SET support_count = support_count + 1
                WHERE id = ? AND status = 'APPROVED'
                """;
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, postId);
            if (statement.executeUpdate() != 1) {
                return -1;
            }
        }
        return findSupportCount(postId);
    }

    public int countByStatus(String status) throws SQLException {
        String sql = "ALL".equals(status)
                ? "SELECT COUNT(*) FROM tree_hole_posts"
                : "SELECT COUNT(*) FROM tree_hole_posts WHERE status = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            if (!"ALL".equals(status)) {
                statement.setString(1, status);
            }
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getInt(1) : 0;
            }
        }
    }

    private int findSupportCount(long postId) throws SQLException {
        String sql = "SELECT support_count FROM tree_hole_posts WHERE id = ?";
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, postId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? resultSet.getInt(1) : 0;
            }
        }
    }

    private List<TreeHolePost> findPosts(String status, boolean withReplies) throws SQLException {
        String sql;
        List<TreeHolePost> posts;
        if (status == null) {
            sql = SELECT_POSTS + " ORDER BY p.created_at DESC";
            posts = runPostQuery(sql);
        } else {
            sql = SELECT_POSTS + " WHERE p.status = ? ORDER BY p.created_at DESC";
            posts = new ArrayList<>();
            try (Connection connection = DBUtil.getConnection();
                 PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setString(1, status);
                try (ResultSet resultSet = statement.executeQuery()) {
                    while (resultSet.next()) {
                        posts.add(mapPost(resultSet));
                    }
                }
            }
        }
        if (withReplies) {
            for (TreeHolePost post : posts) {
                post.setReplies(findReplies(post.getId()));
            }
        }
        return posts;
    }

    private List<TreeHolePost> runPostQuery(String sql) throws SQLException {
        List<TreeHolePost> posts = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet resultSet = statement.executeQuery()) {
            while (resultSet.next()) {
                posts.add(mapPost(resultSet));
            }
        }
        return posts;
    }

    private List<TreeHoleReply> findReplies(long postId) throws SQLException {
        String sql = """
                SELECT r.id, r.post_id, r.content, r.created_at,
                       u.real_name AS counselor_name
                FROM tree_hole_replies r
                JOIN users u ON u.id = r.counselor_id
                WHERE r.post_id = ?
                ORDER BY r.created_at ASC
                """;
        List<TreeHoleReply> replies = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, postId);
            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    TreeHoleReply reply = new TreeHoleReply();
                    reply.setId(resultSet.getLong("id"));
                    reply.setPostId(resultSet.getLong("post_id"));
                    reply.setContent(resultSet.getString("content"));
                    reply.setCounselorName(resultSet.getString("counselor_name"));
                    String name = resultSet.getString("counselor_name");
                    reply.setCounselorInitial(name == null || name.isBlank() ? "心" : name.substring(0, 1));
                    reply.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
                    replies.add(reply);
                }
            }
        }
        return replies;
    }

    private TreeHolePost mapPost(ResultSet resultSet) throws SQLException {
        TreeHolePost post = new TreeHolePost();
        long id = resultSet.getLong("id");
        post.setId(id);
        post.setContent(resultSet.getString("content"));
        post.setMood(resultSet.getString("mood"));
        post.setStatus(resultSet.getString("status"));
        post.setSupportCount(resultSet.getInt("support_count"));
        post.setReplyCount(resultSet.getInt("reply_count"));
        post.setCreatedAt(TimeUtil.dateTime(resultSet, "created_at"));
        post.setAlias("树洞旅人 " + String.format("%02d", id % 100));
        return post;
    }

    private static final class TreeHoleStatus {
        private static final String APPROVED = "APPROVED";

        private TreeHoleStatus() {
        }
    }
}
