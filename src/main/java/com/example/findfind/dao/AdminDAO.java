package com.example.findfind.dao;

import com.example.findfind.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.LinkedHashMap;

public class AdminDAO {

    // 获取仪表盘统计数据
    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new HashMap<>();
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();

            // 1. 用户总数
            rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
            if (rs.next()) {
                stats.put("userCount", rs.getInt(1));
            }

            // 2. 物品总数
            rs = stmt.executeQuery("SELECT COUNT(*) FROM items");
            if (rs.next()) {
                stats.put("itemCount", rs.getInt(1));
            }

            // 3. 今日新增用户数
            rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE DATE(createTime) = CURDATE()");
            if (rs.next()) {
                stats.put("newUsersToday", rs.getInt(1));
            }

            // 4. 待处理物品数（状态为pending）
            rs = stmt.executeQuery("SELECT COUNT(*) FROM items WHERE status = 'pending'");
            if (rs.next()) {
                stats.put("pendingItems", rs.getInt(1));
            }

            // 5. 丢失物品数量
            rs = stmt.executeQuery("SELECT COUNT(*) FROM items WHERE type = 'lost'");
            if (rs.next()) {
                stats.put("lostCount", rs.getInt(1));
            }

            // 6. 捡到物品数量
            rs = stmt.executeQuery("SELECT COUNT(*) FROM items WHERE type = 'found'");
            if (rs.next()) {
                stats.put("foundCount", rs.getInt(1));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, stmt, rs);
        }

        // 设置默认值
        stats.putIfAbsent("userCount", 0);
        stats.putIfAbsent("itemCount", 0);
        stats.putIfAbsent("newUsersToday", 0);
        stats.putIfAbsent("pendingItems", 0);
        stats.putIfAbsent("lostCount", 0);
        stats.putIfAbsent("foundCount", 0);

        // 注意：你的代码中引用了这些字段，但我们的查询没有返回，需要添加默认值
        stats.put("commentCount", 0); // 如果你还没有评论表
        stats.put("messageCount", 0); // 如果你还没有消息统计
        stats.put("newCommentsToday", 0);
        stats.put("unreadMessages", 0);

        return stats;
    }

    // 其他方法（用于你Servlet中调用的）
    public int getPendingReviewCount() {
        return 0; // 待实现
    }

    public int getInactiveUserCount() {
        return 0; // 待实现
    }

    public int getReportedCommentCount() {
        return 0; // 待实现
    }

    public int getClaimedItemCount() {
        // 统计已认领的物品
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                     "SELECT COUNT(*) FROM items WHERE status = 'claimed'")) {
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 获取最近7天的统计（用户注册和物品发布）
     */
    public List<Map<String, Object>> getWeeklyStats() {
        List<Map<String, Object>> stats = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 修改SQL查询，确保包含所有最近7天，即使没有数据也要显示0
            String sql = "SELECT dates.date, " +
                    "COALESCE(user_count, 0) as userCount, " +
                    "COALESCE(item_count, 0) as itemCount " +
                    "FROM (" +
                    // 生成最近7天的日期序列
                    "    SELECT DATE_SUB(CURDATE(), INTERVAL n DAY) as date " +
                    "    FROM (" +
                    "        SELECT 0 as n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 " +
                    "        UNION SELECT 4 UNION SELECT 5 UNION SELECT 6" +
                    "    ) numbers" +
                    ") dates " +
                    "LEFT JOIN (" +
                    "    SELECT DATE(createTime) as date, " +
                    "           COUNT(*) as user_count " +
                    "    FROM users " +
                    "    WHERE createTime >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
                    "    GROUP BY DATE(createTime)" +
                    ") users_stats ON dates.date = users_stats.date " +
                    "LEFT JOIN (" +
                    "    SELECT DATE(createTime) as date, " +
                    "           COUNT(*) as item_count " +
                    "    FROM items " +
                    "    WHERE createTime >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
                    "    GROUP BY DATE(createTime)" +
                    ") items_stats ON dates.date = items_stats.date " +
                    "ORDER BY dates.date";

            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            SimpleDateFormat sdf = new SimpleDateFormat("MM-dd");
            while (rs.next()) {
                Map<String, Object> dayStat = new HashMap<>();
                Date date = rs.getDate("date");
                dayStat.put("date", sdf.format(date)); // 格式化为"MM-dd"
                dayStat.put("userCount", rs.getInt("userCount"));
                dayStat.put("itemCount", rs.getInt("itemCount"));
                stats.add(dayStat);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            // 查询失败时，返回动态生成的最近7天数据（全部为0）
            return generateDynamicWeeklyStats();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return stats;
    }

    /**
     * 生成动态的最近7天数据（当查询失败时使用）
     */
    private List<Map<String, Object>> generateDynamicWeeklyStats() {
        List<Map<String, Object>> stats = new ArrayList<>();
        SimpleDateFormat sdf = new SimpleDateFormat("MM-dd");
        Calendar cal = Calendar.getInstance();

        // 生成最近7天的日期（从6天前到今天）
        for (int i = 6; i >= 0; i--) {
            Calendar tempCal = (Calendar) cal.clone();
            tempCal.add(Calendar.DAY_OF_YEAR, -i);

            Map<String, Object> dayStat = new HashMap<>();
            dayStat.put("date", sdf.format(tempCal.getTime()));
            dayStat.put("userCount", 0);
            dayStat.put("itemCount", 0);
            stats.add(dayStat);
        }

        return stats;
    }

    /**
     * 获取物品分类统计
     */
    public List<Map<String, Object>> getItemCategoryStats() {
        List<Map<String, Object>> stats = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT category, COUNT(*) as count FROM items GROUP BY category ORDER BY count DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> catStat = new HashMap<>();
                catStat.put("category", rs.getString("category"));
                catStat.put("count", rs.getInt("count"));
                stats.add(catStat);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            // 返回示例数据
            return new ArrayList<>();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return stats;
    }

    /**
     * 获取物品状态统计
     */
    public List<Map<String, Object>> getItemStatusStats() {
        List<Map<String, Object>> stats = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            // 修改SQL，将null状态转换为'unknown'
            String sql = "SELECT COALESCE(status, 'unknown') as status, COUNT(*) as count FROM items GROUP BY COALESCE(status, 'unknown')";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> statusStat = new HashMap<>();
                String status = rs.getString("status");
                statusStat.put("status", getStatusChinese(status));
                statusStat.put("count", rs.getInt("count"));
                stats.add(statusStat);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return stats;
    }

    // 辅助方法：获取状态的中文名称
    private String getStatusChinese(String status) {
        // 添加空值检查
        if (status == null) {
            return "未知状态";
        }

        switch (status) {
            case "pending": return "待认领";
            case "claimed": return "已认领";
            case "found": return "已找回";      // 添加新状态处理
            case "searching": return "寻找中"; // 添加新状态处理
            default: return status;
        }
    }

    // 示例数据方法（当数据库查询失败时使用）
    private List<Map<String, Object>> getSampleWeeklyStats() {
        List<Map<String, Object>> stats = new ArrayList<>();
        String[] dates = {"12-10", "12-11", "12-12", "12-13", "12-14", "12-15", "12-16"};

        Random random = new Random();
        for (String date : dates) {
            Map<String, Object> dayStat = new HashMap<>();
            dayStat.put("date", date);
            dayStat.put("userCount", random.nextInt(10) + 1);
            dayStat.put("itemCount", random.nextInt(20) + 5);
            stats.add(dayStat);
        }

        return stats;
    }


    public int getPendingReportsCount() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM reports WHERE status = 'pending'";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    public int getSystemLogsCount() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM system_logs";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 获取每小时用户活跃统计（基于system_logs表）
     */
    public Map<String, Integer> getHourlyActivityStats() {
        Map<String, Integer> hourStats = new LinkedHashMap<>();  // 使用LinkedHashMap保证顺序
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            // 统计过去24小时内每个小时的操作次数
            String sql = "SELECT HOUR(createdAt) as hour, COUNT(*) as count " +
                    "FROM system_logs " +
                    "WHERE createdAt >= DATE_SUB(NOW(), INTERVAL 1 DAY) " +
                    "GROUP BY HOUR(createdAt) " +
                    "ORDER BY hour";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            // 先初始化24小时，数量为0（确保所有小时都有数据）
            for (int i = 0; i < 24; i++) {
                hourStats.put(String.format("%02d:00", i), 0);
            }

            // 填充实际数据
            while (rs.next()) {
                int hour = rs.getInt("hour");
                int count = rs.getInt("count");
                // 确保hour在0-23范围内
                if (hour >= 0 && hour < 24) {
                    hourStats.put(String.format("%02d:00", hour), count);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            // 如果查询失败，返回包含24小时的LinkedHashMap（全部为0）
            return createEmptyHourStats();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return hourStats;
    }

    /**
     * 创建空的24小时统计数据（全部为0）
     */
    private Map<String, Integer> createEmptyHourStats() {
        Map<String, Integer> emptyStats = new LinkedHashMap<>();
        for (int i = 0; i < 24; i++) {
            emptyStats.put(String.format("%02d:00", i), 0);
        }
        return emptyStats;
    }

    /**
     * 获取用户活跃度分布（更合理的计算）
     */
    public Map<String, Integer> getUserActivityDistribution() {
        Map<String, Integer> distribution = new HashMap<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 1. 今日新注册用户数
            String newUsersSql = "SELECT COUNT(*) FROM users WHERE DATE(createTime) = CURDATE()";
            pstmt = conn.prepareStatement(newUsersSql);
            rs = pstmt.executeQuery();
            int newUsersToday = rs.next() ? rs.getInt(1) : 0;
            distribution.put("新用户", newUsersToday);

            pstmt.close();
            rs.close();

            // 2. 今日活跃用户数（去重，包括新老用户）
            String activeUsersSql = "SELECT COUNT(DISTINCT userId) FROM system_logs " +
                    "WHERE DATE(createdAt) = CURDATE() AND userId IS NOT NULL";
            pstmt = conn.prepareStatement(activeUsersSql);
            rs = pstmt.executeQuery();
            int activeUsersToday = rs.next() ? rs.getInt(1) : 0;
            distribution.put("今日活跃用户", activeUsersToday);

            pstmt.close();
            rs.close();

            // 3. 今日老用户活跃数（排除新用户）
            String oldActiveUsersSql = "SELECT COUNT(DISTINCT l.userId) FROM system_logs l " +
                    "LEFT JOIN users u ON l.userId = u.userId " +
                    "WHERE DATE(l.createdAt) = CURDATE() " +
                    "AND DATE(u.createTime) < CURDATE()";
            pstmt = conn.prepareStatement(oldActiveUsersSql);
            rs = pstmt.executeQuery();
            int oldActiveUsersToday = rs.next() ? rs.getInt(1) : 0;
            distribution.put("老活跃用户", oldActiveUsersToday);

            pstmt.close();
            rs.close();

            // 4. 总用户数
            String totalUsersSql = "SELECT COUNT(*) FROM users";
            pstmt = conn.prepareStatement(totalUsersSql);
            rs = pstmt.executeQuery();
            int totalUsers = rs.next() ? rs.getInt(1) : 0;
            distribution.put("总用户数", totalUsers);

            pstmt.close();
            rs.close();

            // 5. 计算沉默用户（总用户 - 今日活跃用户）
            int silentUsers = Math.max(0, totalUsers - activeUsersToday);
            distribution.put("沉默用户", silentUsers);

            // 6. 计算普通用户（总用户 - 新用户 - 沉默用户）
            int regularUsers = Math.max(0, totalUsers - newUsersToday - silentUsers);
            distribution.put("普通用户", regularUsers);

            // 7. 计算今日未活跃用户
            int inactiveToday = Math.max(0, totalUsers - activeUsersToday);
            distribution.put("今日未活跃", inactiveToday);

        } catch (SQLException e) {
            e.printStackTrace();
            // 提供默认值
            distribution.put("新用户", 0);
            distribution.put("今日活跃用户", 0);
            distribution.put("老活跃用户", 0);
            distribution.put("总用户数", 0);
            distribution.put("沉默用户", 0);
            distribution.put("普通用户", 0);
            distribution.put("今日未活跃", 0);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return distribution;
    }


}

