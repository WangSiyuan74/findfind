package com.example.findfind.dao;

import com.example.findfind.model.Comment;
import com.example.findfind.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

public class CommentDAO {

    // 添加评论
    public int addComment(Comment comment) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            // 注意：SQL需要支持返回生成的键
            String sql = "INSERT INTO comments (itemId, userId, content, parentId, createTime) " +
                    "VALUES (?, ?, ?, ?, NOW())";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setInt(1, comment.getItemId());
            pstmt.setInt(2, comment.getUserId());
            pstmt.setString(3, comment.getContent());
            pstmt.setInt(4, comment.getParentId());

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                // 获取生成的ID
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
            return -1;
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }

    // 根据评论ID获取评论
    public Comment getCommentById(int commentId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Comment comment = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, u.username, i.title as itemTitle " +
                    "FROM comments c " +
                    "LEFT JOIN users u ON c.userId = u.userId " +
                    "LEFT JOIN items i ON c.itemId = i.itemId " +
                    "WHERE c.commentId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                comment = resultSetToComment(rs);
                comment.setUsername(rs.getString("username"));
                comment.setItemTitle(rs.getString("itemTitle"));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return comment;
    }

    // 获取所有评论列表
    public List<Comment> getAllComments(String keyword, String orderBy) {
        List<Comment> commentList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT c.*, u.username, i.title as itemTitle ");
            sql.append("FROM comments c ");
            sql.append("LEFT JOIN users u ON c.userId = u.userId ");
            sql.append("LEFT JOIN items i ON c.itemId = i.itemId ");

            if (keyword != null && !keyword.isEmpty()) {
                sql.append("WHERE c.content LIKE ? ");
            }

            if (orderBy != null && !orderBy.isEmpty()) {
                sql.append("ORDER BY ");
                if ("newest".equals(orderBy)) {
                    sql.append("c.createTime DESC");
                } else if ("oldest".equals(orderBy)) {
                    sql.append("c.createTime ASC");
                } else {
                    sql.append("c.createTime DESC");
                }
            } else {
                sql.append("ORDER BY c.createTime DESC");
            }

            pstmt = conn.prepareStatement(sql.toString());

            if (keyword != null && !keyword.isEmpty()) {
                pstmt.setString(1, "%" + keyword + "%");
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Comment comment = resultSetToComment(rs);
                comment.setUsername(rs.getString("username"));
                comment.setItemTitle(rs.getString("itemTitle"));
                commentList.add(comment);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return commentList;
    }

    // 删除评论
    public boolean deleteComment(int commentId) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM comments WHERE commentId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }

        return false;
    }

    // 批量删除评论
    public int batchDeleteComments(List<Integer> commentIds) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int deletedCount = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM comments WHERE commentId = ?";
            pstmt = conn.prepareStatement(sql);

            for (int commentId : commentIds) {
                pstmt.setInt(1, commentId);
                pstmt.addBatch();
            }

            int[] results = pstmt.executeBatch();
            for (int result : results) {
                if (result > 0) {
                    deletedCount++;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }

        return deletedCount;
    }

    // 获取评论统计信息
    public Map<String, Object> getCommentStats() {
        Map<String, Object> stats = new HashMap<>();
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();

            // 总评论数
            String totalSql = "SELECT COUNT(*) FROM comments";
            rs = stmt.executeQuery(totalSql);
            if (rs.next()) {
                stats.put("totalComments", rs.getInt(1));
            }

            // 今日评论数
            String todaySql = "SELECT COUNT(*) FROM comments WHERE DATE(createTime) = CURDATE()";
            rs = stmt.executeQuery(todaySql);
            if (rs.next()) {
                stats.put("todayComments", rs.getInt(1));
            }

            // 本周评论数
            String weekSql = "SELECT COUNT(*) FROM comments WHERE YEARWEEK(createTime) = YEARWEEK(NOW())";
            rs = stmt.executeQuery(weekSql);
            if (rs.next()) {
                stats.put("weekComments", rs.getInt(1));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, stmt, rs);
        }

        return stats;
    }

    private Comment resultSetToComment(ResultSet rs) throws SQLException {
        Comment comment = new Comment();
        comment.setCommentId(rs.getInt("commentId"));
        comment.setItemId(rs.getInt("itemId"));
        comment.setUserId(rs.getInt("userId"));
        comment.setParentId(rs.getInt("parentId"));
        comment.setContent(rs.getString("content"));
        comment.setCreateTime(rs.getTimestamp("createTime"));
        return comment;
    }

    /**
     * 根据物品ID获取评论列表
     */
    public List<Comment> getCommentsByItemId(int itemId) {
        List<Comment> comments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            System.out.println("正在查询物品ID " + itemId + " 的评论");

            // 修正SQL：根据您的数据库字段名
            String sql = "SELECT c.commentId, c.itemId, c.userId, c.parentId, c.content, c.createTime, " +
                    "u.username, u.avatar as userAvatar " +
                    "FROM comments c " +
                    "LEFT JOIN users u ON c.userId = u.userId " +
                    "WHERE c.itemId = ? " +
                    "ORDER BY c.createTime ASC";

            System.out.println("查询SQL: " + sql);
            System.out.println("查询参数 itemId: " + itemId);

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            rs = pstmt.executeQuery();

            int count = 0;
            while (rs.next()) {
                count++;
                Comment comment = new Comment();

                // 设置评论基本信息
                comment.setCommentId(rs.getInt("commentId"));
                comment.setItemId(rs.getInt("itemId"));
                comment.setUserId(rs.getInt("userId"));

                // 处理parentId，可能为NULL
                Object parentIdObj = rs.getObject("parentId");
                if (parentIdObj != null) {
                    comment.setParentId(rs.getInt("parentId"));
                } else {
                    comment.setParentId(0); // 默认值
                }

                comment.setContent(rs.getString("content"));

                // 处理createTime，可能为NULL
                Timestamp createTime = rs.getTimestamp("createTime");
                if (createTime != null) {
                    comment.setCreateTime(new Date(createTime.getTime()));
                }

                // 设置用户信息（从JOIN的用户表获取）
                comment.setUsername(rs.getString("username"));
                comment.setUserAvatar(rs.getString("userAvatar"));

                comments.add(comment);

                System.out.println("评论 " + count + ": ID=" + comment.getCommentId() +
                        ", 用户=" + comment.getUsername() +
                        ", 内容=" + comment.getContent() +
                        ", 时间=" + comment.getCreateTime());
            }

            System.out.println("总共查询到 " + count + " 条评论");

        } catch (SQLException e) {
            System.err.println("查询评论列表时出错: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return comments;
    }

    /**
     * 获取评论数量（根据物品ID）
     */
    public int getCommentCountByItemId(int itemId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM comments WHERE itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return count;
    }

    /**
     * 获取回复列表
     */
    public List<Comment> getRepliesByParentId(int parentId) {
        List<Comment> replies = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, u.username, u.avatar as userAvatar " +
                    "FROM comments c " +
                    "LEFT JOIN users u ON c.userId = u.userId " +
                    "WHERE c.parentId = ? " +
                    "ORDER BY c.createTime ASC";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, parentId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Comment comment = resultSetToComment(rs);
                comment.setUsername(rs.getString("username"));
                comment.setUserAvatar(rs.getString("avatar"));
                replies.add(comment);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return replies;
    }

    public Comment getLatestComment(int userId, int itemId) {
        Comment comment = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM comments WHERE userId = ? AND itemId = ? ORDER BY commentId DESC LIMIT 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, itemId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                comment = new Comment();
                comment.setCommentId(rs.getInt("commentId"));
                comment.setItemId(rs.getInt("itemId"));
                comment.setUserId(rs.getInt("userId"));
                comment.setContent(rs.getString("content"));
                comment.setParentId(rs.getInt("parentId"));
                comment.setCreateTime(rs.getTimestamp("createTime"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return comment;
    }

    public int getNewCommentsCount(String date) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM comments WHERE DATE(createTime) = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, date);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return count;
    }

    /**
     * 获取总评论数
     */
    public int getTotalCommentsCount() {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT COUNT(*) FROM comments");

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, stmt, rs);
        }
        return count;
    }
}