package com.example.findfind.controller.admin;

import com.example.findfind.dao.ReportDAO;
import com.example.findfind.model.Report;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin/report-detail")
public class ReportDetailServlet extends HttpServlet {

    private ReportDAO reportDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        reportDAO = new ReportDAO();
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
            // 获取举报ID
            String reportIdStr = request.getParameter("id");
            if (reportIdStr == null || reportIdStr.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/admin/report-manage");
                return;
            }

            int reportId = Integer.parseInt(reportIdStr);
            Report report = reportDAO.getReportById(reportId);

            if (report == null) {
                request.setAttribute("error", "举报不存在或已被删除");
                request.getRequestDispatcher("/jsp/admin/report_manage.jsp").forward(request, response);
                return;
            }

            // 设置举报详情到request
            request.setAttribute("report", report);

            // 设置举报类型的中文显示
            String reportTypeChinese = convertReportType(report.getReportType());
            request.setAttribute("reportTypeChinese", reportTypeChinese);

            // 设置状态的中文显示
            String statusChinese = convertStatus(report.getStatus());
            request.setAttribute("statusChinese", statusChinese);

            // 转发到详情页面
            request.getRequestDispatcher("/jsp/admin/report_detail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("error", "参数格式错误");
            request.getRequestDispatcher("/jsp/admin/report_manage.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/error/500.jsp");
        }
    }

    // 转换举报类型为中文
    private String convertReportType(String englishType) {
        switch (englishType) {
            case "spam": return "垃圾信息";
            case "fraud": return "欺诈信息";
            case "inappropriate": return "不当内容";
            case "duplicate": return "重复发布";
            case "illegal": return "违法信息";
            case "other": return "其他问题";
            default: return englishType;
        }
    }

    // 转换状态为中文
    private String convertStatus(String englishStatus) {
        switch (englishStatus) {
            case "pending": return "待处理";
            case "investigating": return "调查中";
            case "resolved": return "已处理";
            case "rejected": return "已驳回";
            default: return englishStatus;
        }
    }
}