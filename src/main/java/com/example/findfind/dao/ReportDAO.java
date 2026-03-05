package com.example.findfind.dao;

import com.example.findfind.model.Report;
import com.example.findfind.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReportDAO {

    // 添加举报
    public boolean addReport(Report report) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO reports (reporterId, targetType, targetId, reportType, description, status) VALUES (?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, report.getReporterId());
            pstmt.setString(2, report.getTargetType());
            pstmt.setInt(3, report.getTargetId());
            pstmt.setString(4, report.getReportType());
            pstmt.setString(5, report.getDescription());
            pstmt.setString(6, report.getStatus());

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    // 获取所有举报（分页）
    public List<Report> getAllReports(int page, int pageSize, String status, String targetType) {
        List<Report> reports = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder(
                    "SELECT r.*, u.username as reporterName, u.email as reporterEmail " +
                            "FROM reports r " +
                            "LEFT JOIN users u ON r.reporterId = u.userId " +
                            "WHERE 1=1"
            );

            List<Object> params = new ArrayList<>();

            if (status != null && !status.isEmpty()) {
                sql.append(" AND r.status = ?");
                params.add(status);
            }

            if (targetType != null && !targetType.isEmpty()) {
                sql.append(" AND r.targetType = ?");
                params.add(targetType);
            }

            sql.append(" ORDER BY r.createdAt DESC LIMIT ?, ?");

            pstmt = conn.prepareStatement(sql.toString());

            int paramIndex = 1;
            for (Object param : params) {
                pstmt.setObject(paramIndex++, param);
            }

            pstmt.setInt(paramIndex++, (page - 1) * pageSize);
            pstmt.setInt(paramIndex, pageSize);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Report report = mapReportFromResultSet(rs);
                report.setReporterName(rs.getString("reporterName"));
                reports.add(report);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return reports;
    }

    // 获取举报数量
    public int getReportCount(String status, String targetType) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM reports WHERE 1=1");

            List<Object> params = new ArrayList<>();

            if (status != null && !status.isEmpty()) {
                sql.append(" AND status = ?");
                params.add(status);
            }

            if (targetType != null && !targetType.isEmpty()) {
                sql.append(" AND targetType = ?");  // 修改为target_type（小写下划线）
                params.add(targetType);
            }

            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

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


    // 获取举报详情
    public Report getReportById(int reportId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Report report = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT r.*, u.username as reporterName FROM reports r " +
                    "LEFT JOIN users u ON r.reporterId = u.userId " +
                    "WHERE r.reportId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, reportId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                report = mapReportFromResultSet(rs);
                report.setReporterName(rs.getString("reporterName"));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return report;
    }

    // 更新举报状态
    public boolean updateReportStatus(int reportId, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE reports SET status = ?, updatedAt = CURRENT_TIMESTAMP WHERE reportId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, status);
            pstmt.setInt(2, reportId);

            int rows = pstmt.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    // 获取今日新增举报数量
    public int getTodayNewReportsCount() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM reports WHERE DATE(createdAt) = CURDATE() AND status = 'pending'";
            pstmt = conn.prepareStatement(sql);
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

    // 从ResultSet映射Report对象
    private Report mapReportFromResultSet(ResultSet rs) throws SQLException {
        Report report = new Report();
        report.setReportId(rs.getInt("reportId"));
        report.setReporterId(rs.getInt("reporterId"));
        report.setTargetType(rs.getString("targetType"));
        report.setTargetId(rs.getInt("targetId"));
        report.setReportType(rs.getString("reportType"));
        report.setDescription(rs.getString("description"));
        report.setStatus(rs.getString("status"));
        report.setCreatedAt(rs.getTimestamp("createdAt").toLocalDateTime());
        report.setUpdatedAt(rs.getTimestamp("updatedAt").toLocalDateTime());
        return report;
    }

    public int getResolvedReportsCount() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM reports WHERE status = 'resolved'";
            pstmt = conn.prepareStatement(sql);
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

    // 在ReportDAO类中添加以下方法：

    // 根据搜索条件获取举报列表
    public List<Report> getReportsBySearch(int page, int pageSize, String search, String status, String reportType) {
        List<Report> reports = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 构建动态SQL
            StringBuilder sql = new StringBuilder(
                    "SELECT r.*, u.username as reporterName, u.email as reporterEmail " +
                            "FROM reports r " +
                            "LEFT JOIN users u ON r.reporterId = u.userId " +
                            "WHERE 1=1"
            );

            List<Object> params = new ArrayList<>();

            // 添加搜索条件
            if (search != null && !search.trim().isEmpty()) {
                sql.append(" AND (r.description LIKE ? OR r.reportId = ? OR u.username LIKE ?)");
                String searchPattern = "%" + search.trim() + "%";
                params.add(searchPattern);

                // 尝试将搜索词转换为数字（用于ID搜索）
                try {
                    int reportId = Integer.parseInt(search.trim());
                    params.add(reportId);
                } catch (NumberFormatException e) {
                    params.add(0); // 如果不是数字，设置一个不会匹配的值
                }

                params.add(searchPattern); // 用户名搜索
            }

            // 添加状态筛选
            if (status != null && !status.trim().isEmpty()) {
                sql.append(" AND r.status = ?");
                params.add(status.trim());
            }

            // 添加举报类型筛选
            if (reportType != null && !reportType.trim().isEmpty()) {
                sql.append(" AND r.reportType = ?");
                params.add(reportType.trim());
            }

            sql.append(" ORDER BY r.createdAt DESC LIMIT ?, ?");

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            int paramIndex = 1;
            for (Object param : params) {
                pstmt.setObject(paramIndex++, param);
            }

            pstmt.setInt(paramIndex++, (page - 1) * pageSize);
            pstmt.setInt(paramIndex, pageSize);

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Report report = mapReportFromResultSet(rs);
                report.setReporterName(rs.getString("reporterName"));
                reports.add(report);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return reports;
    }

    // 根据搜索条件获取举报数量
    public int getReportCountBySearch(String search, String status, String reportType) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM reports r LEFT JOIN users u ON r.reporterId = u.userId WHERE 1=1");

            List<Object> params = new ArrayList<>();

            // 添加搜索条件
            if (search != null && !search.trim().isEmpty()) {
                sql.append(" AND (r.description LIKE ? OR r.reportId = ? OR u.username LIKE ?)");
                String searchPattern = "%" + search.trim() + "%";
                params.add(searchPattern);

                try {
                    int reportId = Integer.parseInt(search.trim());
                    params.add(reportId);
                } catch (NumberFormatException e) {
                    params.add(0);
                }

                params.add(searchPattern);
            }

            // 添加状态筛选
            if (status != null && !status.trim().isEmpty()) {
                sql.append(" AND r.status = ?");
                params.add(status.trim());
            }

            // 添加举报类型筛选
            if (reportType != null && !reportType.trim().isEmpty()) {
                sql.append(" AND r.report_type = ?");
                params.add(reportType.trim());
            }

            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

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



}