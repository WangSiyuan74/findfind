package com.example.findfind.controller.admin;

import com.example.findfind.dao.AdminDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.MessageDAO;
import com.example.findfind.dao.CommentDAO;
import com.example.findfind.model.User;
import com.example.findfind.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

@WebServlet("/admin/reports")
public class AdminReportServlet extends HttpServlet {

    private AdminDAO adminDAO;
    private UserDAO userDAO;
    private ItemDAO itemDAO;
    private MessageDAO messageDAO;
    private CommentDAO commentDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        // 初始化各个DAO
        adminDAO = new AdminDAO();
        userDAO = new UserDAO();
        itemDAO = new ItemDAO();
        messageDAO = new MessageDAO();
        commentDAO = new CommentDAO(); // 新增评论DAO
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            String type = request.getParameter("type");
            if (type == null || type.trim().isEmpty()) {
                type = "today"; // 默认为今日报表
            }

            // 根据报表类型处理
            switch (type) {
                case "today":
                    handleReport(request, response, "today");
                    break;
                case "yesterday":
                    handleReport(request, response, "yesterday");
                    break;
                default:
                    handleReport(request, response, "today");
            }

        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = URLEncoder.encode("系统错误：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/dashboard?error=" + errorMsg);
        }
    }

    private void handleReport(HttpServletRequest request, HttpServletResponse response, String period)
            throws ServletException, IOException {

        try {
            LocalDate reportDate = LocalDate.now();
            LocalDate compareDate = LocalDate.now().minusDays(1);
            String periodTitle = "今日报表";

            String dateStr = reportDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));
            String compareDateStr = compareDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd"));

            // 获取统计数据
            Map<String, Object> stats = new HashMap<>();

            // 获取今日数据
            stats.put("todayNewUsers", userDAO.getNewUsersCount(dateStr));

            stats.put("todayNewItems", itemDAO.getNewItemsCount(dateStr));

            stats.put("todayNewMessages", messageDAO.getNewMessagesCount(dateStr));
            stats.put("todayNewComments", commentDAO.getNewCommentsCount(dateStr));

            // 系统总统计
            Map<String, Object> totals = adminDAO.getDashboardStats();
            stats.put("totalUsers", totals.get("userCount"));
            stats.put("totalItems", totals.get("itemCount"));
            stats.put("totalMessages", messageDAO.getTotalMessagesCount());
            stats.put("totalComments", commentDAO.getTotalCommentsCount());

            // ============ 新增：图表真实数据 ============

            // 1. 今日每小时用户注册数据
            List<Integer> hourlyUserRegistrations = getHourlyUserRegistrations(dateStr);
            stats.put("hourlyUserRegistrations", hourlyUserRegistrations);

            // 2. 今日每小时物品发布数据
            List<Integer> hourlyItemPublications = getHourlyItemPublications(dateStr);
            stats.put("hourlyItemPublications", hourlyItemPublications);

            // 3. 今日每小时消息发送数据
            List<Integer> hourlyMessageSends = getHourlyMessageSends(dateStr);
            stats.put("hourlyMessageSends", hourlyMessageSends);

            // 4. 用户活跃度分布（真实数据）
            Map<String, Integer> userActivityDistribution = getUserActivityDistribution();
            stats.put("userActivityDistribution", userActivityDistribution);

            // 设置请求属性
            request.setAttribute("stats", stats);
            request.setAttribute("reportType", period);
            request.setAttribute("reportDate", dateStr);
            request.setAttribute("reportTitle", periodTitle + " - " + dateStr);
            request.setAttribute("period", period);

            // 转发到报表页面
            request.getRequestDispatcher("/jsp/admin/report.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "生成报表失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/admin/report.jsp").forward(request, response);
        }
    }

    /**
     * 获取今日每小时用户注册数据
     */
    private List<Integer> getHourlyUserRegistrations(String dateStr) {
        List<Integer> hourlyData = new ArrayList<>(Collections.nCopies(24, 0));

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                     "SELECT HOUR(createTime) as hour, COUNT(*) as count " +
                             "FROM users WHERE DATE(createTime) = ? GROUP BY HOUR(createTime)")) {

            pstmt.setString(1, dateStr);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                int hour = rs.getInt("hour");
                int count = rs.getInt("count");
                if (hour >= 0 && hour < 24) {
                    hourlyData.set(hour, count);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return hourlyData;
    }

    /**
     * 获取今日每小时物品发布数据
     */
    private List<Integer> getHourlyItemPublications(String dateStr) {
        List<Integer> hourlyData = new ArrayList<>(Collections.nCopies(24, 0));

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                     "SELECT HOUR(createTime) as hour, COUNT(*) as count " +
                             "FROM items WHERE DATE(createTime) = ? GROUP BY HOUR(createTime)")) {

            pstmt.setString(1, dateStr);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                int hour = rs.getInt("hour");
                int count = rs.getInt("count");
                if (hour >= 0 && hour < 24) {
                    hourlyData.set(hour, count);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return hourlyData;
    }

    /**
     * 获取今日每小时消息发送数据
     */
    private List<Integer> getHourlyMessageSends(String dateStr) {
        List<Integer> hourlyData = new ArrayList<>(Collections.nCopies(24, 0));

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                     "SELECT HOUR(createTime) as hour, COUNT(*) as count " +
                             "FROM messages WHERE DATE(createTime) = ? GROUP BY HOUR(createTime)")) {

            pstmt.setString(1, dateStr);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                int hour = rs.getInt("hour");
                int count = rs.getInt("count");
                if (hour >= 0 && hour < 24) {
                    hourlyData.set(hour, count);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        return hourlyData;
    }

    /**
     * 获取用户活跃度分布
     */
    private Map<String, Integer> getUserActivityDistribution() {
        Map<String, Integer> distribution = new HashMap<>();

        try (Connection conn = DBUtil.getConnection();
             Statement stmt = conn.createStatement()) {

            // 活跃用户（今天有操作）
            ResultSet rs = stmt.executeQuery(
                    "SELECT COUNT(DISTINCT userId) FROM system_logs WHERE DATE(createdAt) = CURDATE()");
            if (rs.next()) {
                distribution.put("活跃用户", rs.getInt(1));
            }

            // 总用户数
            rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
            if (rs.next()) {
                int totalUsers = rs.getInt(1);
                int activeUsers = distribution.getOrDefault("活跃用户", 0);

                // 计算其他分类（简化版）
                distribution.put("总用户数", totalUsers);
                distribution.put("沉默用户", Math.max(0, totalUsers - activeUsers));

                // 新增用户（今日）
                rs = stmt.executeQuery("SELECT COUNT(*) FROM users WHERE DATE(createTime) = CURDATE()");
                if (rs.next()) {
                    distribution.put("新用户", rs.getInt(1));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return distribution;
    }


    /**
     * 获取指定日期的活动记录
     */
    private List<Map<String, Object>> getActivityRecords(String dateStr) {
        // 使用AdminDAO来获取活动记录
        // 这里我们创建一个方法来获取当天所有活动
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> activities = new ArrayList<>();

        try {
            conn = DBUtil.getConnection();

            // 合并查询所有活动，包括：用户注册、物品发布、消息发送
            String sql = "SELECT " +
                    "  '用户注册' as activityType, " +
                    "  u.username as username, " +
                    "  u.createTime as activityTime, " +
                    "  '新用户注册' as details " +
                    "FROM users u " +
                    "WHERE DATE(u.createTime) = ? " +
                    "UNION ALL " +
                    "SELECT " +
                    "  CASE i.type WHEN 'lost' THEN '失物发布' ELSE '招领发布' END as activityType, " +
                    "  u2.username as username, " +
                    "  i.createTime as activityTime, " +
                    "  CONCAT('发布：', i.title) as details " +
                    "FROM items i " +
                    "JOIN users u2 ON i.userId = u2.userId " +
                    "WHERE DATE(i.createTime) = ? " +
                    "UNION ALL " +
                    "SELECT " +
                    "  '消息发送' as activityType, " +
                    "  m.fromUserName as username, " +
                    "  m.createTime as activityTime, " +
                    "  CONCAT('发送消息：', SUBSTRING(m.content, 1, 20)) as details " +
                    "FROM messages m " +
                    "WHERE DATE(m.createTime) = ? " +
                    "UNION ALL " +
                    "SELECT " +
                    "  '评论发表' as activityType, " +
                    "  u3.username as username, " +
                    "  c.createTime as activityTime, " +
                    "  CONCAT('评论：', SUBSTRING(c.content, 1, 20)) as details " +
                    "FROM comments c " +
                    "JOIN users u3 ON c.userId = u3.userId " +
                    "WHERE DATE(c.createTime) = ? " +
                    "ORDER BY activityTime DESC " +
                    "LIMIT 50";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, dateStr);
            pstmt.setString(2, dateStr);
            pstmt.setString(3, dateStr);
            pstmt.setString(4, dateStr);  // 修复：添加评论表的日期参数

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Map<String, Object> activity = new HashMap<>();
                activity.put("activityType", rs.getString("activityType"));
                activity.put("userName", rs.getString("username"));
                activity.put("activityTime", rs.getTimestamp("activityTime"));
                activity.put("details", rs.getString("details"));
                activities.add(activity);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return activities;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}