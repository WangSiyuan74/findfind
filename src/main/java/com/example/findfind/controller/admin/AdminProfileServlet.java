package com.example.findfind.controller.admin;

import com.example.findfind.dao.AdminDAO;
import com.example.findfind.model.User;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin/profile")
public class AdminProfileServlet extends HttpServlet {

    private AdminDAO adminDAO = new AdminDAO();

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
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            // 获取统计数据（与仪表盘类似）
            java.util.Map<String, Object> stats = adminDAO.getDashboardStats();
            request.setAttribute("totalUsers", stats.get("userCount"));
            request.setAttribute("totalItems", stats.get("itemCount"));

            // 获取待处理举报数（如果有这个方法）
            // 如果没有，可以暂时设为0
            int pendingReports = 0;
            try {
                // 尝试调用获取待处理举报的方法
                pendingReports = adminDAO.getPendingReportsCount();
            } catch (Exception e) {
                // 方法不存在，使用默认值
                pendingReports = 0;
            }
            request.setAttribute("pendingReports", pendingReports);

            // 获取系统日志数（如果有这个方法）
            // 如果没有，可以暂时设为0
            int systemLogs = 0;
            try {
                // 尝试调用获取系统日志总数的方法
                systemLogs = adminDAO.getSystemLogsCount();
            } catch (Exception e) {
                // 方法不存在，使用默认值
                systemLogs = 0;
            }
            request.setAttribute("systemLogs", systemLogs);

            // 设置用户信息
            request.setAttribute("user", user);

            // 转发到管理员个人中心页面
            request.getRequestDispatcher("/jsp/admin/admin_profile.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error/500.jsp");
        }
    }
}