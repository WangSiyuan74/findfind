package com.example.findfind.dao;

import com.example.findfind.model.Log;
import com.example.findfind.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LogDAO {

    // 插入日志记录 - 修正字段名
    public boolean addLog(Log log) {
        String sql = "INSERT INTO system_logs (userId, username, action, module, ipAddress, userAgent, logLevel, details, createdAt) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setInt(1, log.getUserId());
            stmt.setString(2, log.getUsername());
            stmt.setString(3, log.getAction());
            stmt.setString(4, log.getModule());
            stmt.setString(5, log.getIpAddress());
            stmt.setString(6, log.getUserAgent());
            stmt.setString(7, log.getLogLevel());
            stmt.setString(8, log.getDetails());

            int affectedRows = stmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        log.setLogId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
            return false;
        } catch (SQLException e) {
            System.err.println("插入日志失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // 获取所有日志（分页） - 修正字段名
    public List<Log> getAllLogs(int page, int pageSize) throws SQLException {
        List<Log> logs = new ArrayList<>();
        String sql = "SELECT * FROM system_logs ORDER BY createdAt DESC LIMIT ? OFFSET ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, pageSize);
            stmt.setInt(2, (page - 1) * pageSize);

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                logs.add(mapResultSetToLog(rs));
            }
        }
        return logs;
    }

    // 按条件搜索日志 - 修正字段名
    public List<Log> searchLogs(String username, String module, String logLevel,
                                java.util.Date startDate, java.util.Date endDate,
                                int page, int pageSize) throws SQLException {

        System.out.println("===== LogDAO.searchLogs 调试 =====");
        System.out.println("username: " + username);
        System.out.println("module: " + module);
        System.out.println("logLevel: " + logLevel);
        System.out.println("startDate: " + startDate);
        System.out.println("endDate: " + endDate);
        System.out.println("page: " + page);
        System.out.println("pageSize: " + pageSize);

        List<Log> logs = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM system_logs WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (username != null && !username.isEmpty()) {
            sql.append(" AND username LIKE ?");
            params.add("%" + username + "%");
        }

        if (module != null && !module.isEmpty()) {
            sql.append(" AND module = ?");
            params.add(module);
        }

        if (logLevel != null && !logLevel.isEmpty()) {
            sql.append(" AND logLevel = ?");
            params.add(logLevel);
        }

        if (startDate != null) {
            sql.append(" AND createdAt >= ?");
            params.add(new java.sql.Timestamp(startDate.getTime()));
        }

        if (endDate != null) {
            sql.append(" AND createdAt <= ?");
            params.add(new java.sql.Timestamp(endDate.getTime()));
        }

        sql.append(" ORDER BY createdAt DESC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                logs.add(mapResultSetToLog(rs));
            }
        }
        return logs;
    }

    // 获取日志总数 - 修正字段名
    public int getLogCount() throws SQLException {
        String sql = "SELECT COUNT(*) FROM system_logs";

        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    // 按条件获取日志数量 - 修正字段名
    public int getSearchLogCount(String username, String module, String logLevel,
                                 java.util.Date startDate, java.util.Date endDate) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM system_logs WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (username != null && !username.isEmpty()) {
            sql.append(" AND username LIKE ?");
            params.add("%" + username + "%");
        }

        if (module != null && !module.isEmpty()) {
            sql.append(" AND module = ?");
            params.add(module);
        }

        if (logLevel != null && !logLevel.isEmpty()) {
            sql.append(" AND logLevel = ?");
            params.add(logLevel);
        }

        if (startDate != null) {
            sql.append(" AND createdAt >= ?");
            params.add(new java.sql.Timestamp(startDate.getTime()));
        }

        if (endDate != null) {
            sql.append(" AND createdAt <= ?");
            params.add(new java.sql.Timestamp(endDate.getTime()));
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    // 清除指定天数之前的日志 - 修正字段名
    public int clearOldLogs(int days) throws SQLException {
        String sql = "DELETE FROM system_logs WHERE createdAt < DATE_SUB(NOW(), INTERVAL ? DAY)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, days);
            return stmt.executeUpdate();
        }
    }

    // 获取所有模块列表 - 修正字段名
    public List<String> getAllModules() throws SQLException {
        List<String> modules = new ArrayList<>();
        String sql = "SELECT DISTINCT module FROM system_logs WHERE module IS NOT NULL AND module != '' ORDER BY module";

        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                modules.add(rs.getString("module"));
            }
        }
        return modules;
    }

    // ResultSet 映射到 Log 对象 - 修正字段映射
    private Log mapResultSetToLog(ResultSet rs) throws SQLException {
        Log log = new Log();
        log.setLogId(rs.getInt("logId"));
        log.setUserId(rs.getInt("userId"));
        log.setUsername(rs.getString("username"));
        log.setAction(rs.getString("action"));
        log.setModule(rs.getString("module"));
        log.setIpAddress(rs.getString("ipAddress"));
        log.setUserAgent(rs.getString("userAgent"));
        log.setLogLevel(rs.getString("logLevel"));
        log.setDetails(rs.getString("details"));
        log.setCreatedAt(rs.getTimestamp("createdAt"));
        return log;
    }

    // 新增：根据用户ID获取用户最近的操作日志
    public List<Log> getLogsByUserId(int userId, int limit) throws SQLException {
        List<Log> logs = new ArrayList<>();
        String sql = "SELECT * FROM system_logs WHERE userId = ? ORDER BY createdAt DESC LIMIT ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, userId);
            stmt.setInt(2, limit);

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                logs.add(mapResultSetToLog(rs));
            }
        }
        return logs;
    }

    // 新增：获取系统错误日志
    public List<Log> getErrorLogs(int limit) throws SQLException {
        List<Log> logs = new ArrayList<>();
        String sql = "SELECT * FROM system_logs WHERE logLevel = 'ERROR' ORDER BY createdAt DESC LIMIT ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, limit);

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                logs.add(mapResultSetToLog(rs));
            }
        }
        return logs;
    }
}