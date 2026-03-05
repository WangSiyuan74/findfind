package com.example.findfind.controller.admin;

import com.example.findfind.dao.AdminDAO;
import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.*;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private AdminDAO adminDAO = new AdminDAO();
    private UserDAO userDAO = new UserDAO();
    private ItemDAO itemDAO = new ItemDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            // 不是管理员，重定向到首页
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            // 获取统计数据
            Map<String, Object> stats = adminDAO.getDashboardStats();

            // 设置请求属性
            request.setAttribute("userCount", stats.get("userCount"));
            request.setAttribute("itemCount", stats.get("itemCount"));
            request.setAttribute("newUsersToday", stats.get("newUsersToday"));
            request.setAttribute("pendingItems", stats.get("pendingItems"));
            request.setAttribute("lostCount", stats.get("lostCount"));
            request.setAttribute("foundCount", stats.get("foundCount"));
            request.setAttribute("claimedItems", stats.get("claimedItems"));
            request.setAttribute("searchingItems", ItemDAO.getSearchingCount());

            // ============ 新增：图表数据 ============

            // 1. 最近7天的数据（用户注册和物品发布）
            List<Map<String, Object>> weeklyStats = adminDAO.getWeeklyStats();
            request.setAttribute("weeklyStats", weeklyStats);

            // 转换为JSON字符串供JavaScript使用
            List<String> weekDates = new ArrayList<>();
            List<Integer> weekUserData = new ArrayList<>();
            List<Integer> weekItemData = new ArrayList<>();

            for (Map<String, Object> dayStat : weeklyStats) {
                weekDates.add((String) dayStat.get("date"));
                weekUserData.add(Integer.parseInt(dayStat.get("userCount").toString()));
                weekItemData.add(Integer.parseInt(dayStat.get("itemCount").toString()));
            }

            request.setAttribute("weekDatesJson", gson.toJson(weekDates));
            request.setAttribute("weekUserDataJson", gson.toJson(weekUserData));
            request.setAttribute("weekItemDataJson", gson.toJson(weekItemData));

            // 2. 物品分类统计
            List<Map<String, Object>> categoryStats = adminDAO.getItemCategoryStats();
            request.setAttribute("categoryStats", categoryStats);

            List<String> categoryLabels = new ArrayList<>();
            List<Integer> categoryData = new ArrayList<>();
            List<String> categoryColors = Arrays.asList(
                    "#FF6384", "#36A2EB", "#FFCE56", "#4BC0C0",
                    "#9966FF", "#FF9F40", "#8AC926", "#1982C4"
            );

            for (int i = 0; i < categoryStats.size(); i++) {
                Map<String, Object> cat = categoryStats.get(i);
                categoryLabels.add((String) cat.get("category"));
                categoryData.add(Integer.parseInt(cat.get("count").toString()));
            }

            request.setAttribute("categoryLabelsJson", gson.toJson(categoryLabels));
            request.setAttribute("categoryDataJson", gson.toJson(categoryData));
            request.setAttribute("categoryColorsJson", gson.toJson(categoryColors.subList(0, Math.min(categoryStats.size(), categoryColors.size()))));

            // 3. 物品状态分布
            List<Map<String, Object>> statusStats = adminDAO.getItemStatusStats();
            request.setAttribute("statusStats", statusStats);

            // 4. 用户活跃时段（基于system_logs表的真实数据）
            Map<String, Integer> hourStats = adminDAO.getHourlyActivityStats();

            List<String> hourLabels = new ArrayList<>(hourStats.keySet());
            List<Integer> hourData = new ArrayList<>(hourStats.values());

            System.out.println("用户活跃时段数据 - 标签: " + hourLabels);
            System.out.println("用户活跃时段数据 - 数值: " + hourData);

            request.setAttribute("hourLabelsJson", gson.toJson(hourLabels));
            request.setAttribute("hourDataJson", gson.toJson(hourData));

            // 当前日期
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy年MM月dd日 HH:mm:ss");
            request.setAttribute("today", sdf.format(new Date()));

            // 计算系统运行时间
            if (session.getCreationTime() > 0) {
                long startTime = session.getCreationTime();
                long currentTime = System.currentTimeMillis();
                long diffMinutes = (currentTime - startTime) / (1000 * 60);
                long diffHours = diffMinutes / 60;
                long diffDays = diffHours / 24;
                request.setAttribute("uptime",
                        diffDays > 0 ? diffDays + "天" :
                                diffHours > 0 ? diffHours + "小时" : diffMinutes + "分钟");
            } else {
                request.setAttribute("uptime", "新会话");
            }

            // 管理员信息
            request.setAttribute("adminInfo", user);

            // 转发到仪表盘页面
            request.getRequestDispatcher("/jsp/admin/dashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error/500.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            // 设置字符编码
            request.setCharacterEncoding("UTF-8");
            response.setContentType("text/html;charset=UTF-8");

            // 获取操作类型
            String action = request.getParameter("action");

            if ("profile".equals(action)) {
                // 处理个人信息更新
                handleProfileUpdate(request, response, user);
            } else if ("password".equals(action)) {
                // 处理密码修改
                handlePasswordChange(request, response, user);
            } else {
                // 未知操作，重定向回个人中心
                response.sendRedirect(request.getContextPath() + "/admin/profile");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "操作失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/admin/admin_profile.jsp").forward(request, response);
        }
    }

    // 处理个人信息更新
    private void handleProfileUpdate(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        // 创建 UserDAO 实例
        UserDAO userDAO = new UserDAO();

        try {
            // 更新用户信息
            boolean success = userDAO.updateUserProfile(user.getUserId(), email, phone);

            if (success) {
                // 更新 session 中的用户信息
                user.setEmail(email);
                user.setPhone(phone);
                request.getSession().setAttribute("user", user);

                // 设置成功消息
                request.setAttribute("message", "个人信息更新成功");
            } else {
                request.setAttribute("error", "个人信息更新失败");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "更新个人信息时出错: " + e.getMessage());
        }

        // 转发回个人中心页面
        doGet(request, response);
    }

    // 处理密码修改
    private void handlePasswordChange(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // 验证密码
        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("error", "新密码与确认密码不一致");
            doGet(request, response);
            return;
        }

        // 创建 UserDAO 实例
        UserDAO userDAO = new UserDAO();

        try {
            // 验证当前密码（需要 UserDAO 中有验证密码的方法）
            boolean isValid = userDAO.validateUser(user.getUsername(), currentPassword);

            if (!isValid) {
                request.setAttribute("error", "当前密码错误");
                doGet(request, response);
                return;
            }

            // 更新密码
            boolean success = userDAO.updatePassword(user.getUserId(), newPassword);

            if (success) {
                request.setAttribute("message", "密码修改成功");
            } else {
                request.setAttribute("error", "密码修改失败");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "修改密码时出错: " + e.getMessage());
        }

        // 转发回个人中心页面
        doGet(request, response);
    }
}
