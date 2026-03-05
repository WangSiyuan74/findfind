package com.example.findfind.controller.admin;

import com.example.findfind.dao.ReportDAO;
import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.Report;
import com.example.findfind.model.User;
import com.example.findfind.model.Item;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/report-manage")
public class AdminReportManageServlet extends HttpServlet {

    private ReportDAO reportDAO;
    private ItemDAO itemDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        reportDAO = new ReportDAO();
        itemDAO = new ItemDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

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
            // 获取分页参数
            int page = 1;
            int pageSize = 15;
            try {
                page = Integer.parseInt(request.getParameter("page"));
            } catch (NumberFormatException e) {
                page = 1;
            }

            // 获取筛选参数
            String search = request.getParameter("search");
            String status = request.getParameter("status");
            String reportType = request.getParameter("reportType");

            // 获取举报列表
            List<Report> reports = reportDAO.getReportsBySearch(page, pageSize, search, status, reportType);

            // 为每个举报添加额外信息
            for (Report report : reports) {
                // 获取举报人用户名
                User reporter = userDAO.getUserById(report.getReporterId());
                if (reporter != null) {
                    report.setReporterName(reporter.getUsername());
                }

                // 根据被举报对象类型获取相应信息
                String targetType = report.getTargetType();
                int targetId = report.getTargetId();

                if ("item".equals(targetType)) {
                    Item item = itemDAO.getItemById(targetId);
                    if (item != null) {
                        // 使用 targetTitle 存储物品标题
                        report.setTargetTitle(item.getTitle());
                    }
                } else if ("user".equals(targetType)) {
                    User targetUser = userDAO.getUserById(targetId);
                    if (targetUser != null) {
                        // 使用 targetTitle 存储用户名
                        report.setTargetTitle(targetUser.getUsername());
                    }
                }
            }

            int totalReports = reportDAO.getReportCountBySearch(search, status, reportType);
            int totalPages = (int) Math.ceil((double) totalReports / pageSize);

            // 获取统计信息
            int pendingCount = reportDAO.getReportCountBySearch(null, "pending", null);
            int todayCount = reportDAO.getTodayNewReportsCount();
            int resolvedCount = reportDAO.getResolvedReportsCount();

            // 计算处理率
            double handlingRate = 0.0;
            if (totalReports > 0) {
                handlingRate = Math.round((resolvedCount * 100.0 / totalReports) * 100.0) / 100.0;
            }

            // 设置请求属性
            request.setAttribute("reports", reports);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("pageSize", pageSize);
            request.setAttribute("totalReports", totalReports);
            request.setAttribute("pendingReports", pendingCount);
            request.setAttribute("resolvedReports", resolvedCount);
            request.setAttribute("newReportsToday", todayCount);
            request.setAttribute("handlingRate", handlingRate);
            request.setAttribute("searchFilter", search);
            request.setAttribute("statusFilter", status);
            request.setAttribute("reportTypeFilter", reportType);

            // 转发到举报管理页面
            request.getRequestDispatcher("/jsp/admin/report_manage.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error/500.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 处理举报状态更新
        String action = request.getParameter("action");

        if ("updateStatus".equals(action)) {
            try {
                int reportId = Integer.parseInt(request.getParameter("reportId"));
                String status = request.getParameter("status");

                boolean success = reportDAO.updateReportStatus(reportId, status);

                if (success) {
                    response.getWriter().write("{\"success\": true, \"message\": \"状态更新成功\"}");
                } else {
                    response.getWriter().write("{\"success\": false, \"message\": \"状态更新失败\"}");
                }
            } catch (Exception e) {
                response.getWriter().write("{\"success\": false, \"message\": \"参数错误\"}");
            }
        }
    }
}