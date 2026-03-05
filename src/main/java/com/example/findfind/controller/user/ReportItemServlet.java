package com.example.findfind.controller.user;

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
import java.io.PrintWriter;

@WebServlet("/item/report")
public class ReportItemServlet extends HttpServlet {

    private ReportDAO reportDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        reportDAO = new ReportDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession(false);

        try {
            // 检查用户是否登录
            if (session == null) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            User user = (User) session.getAttribute("user");
            if (user == null) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            // 获取参数
            int itemId;
            try {
                itemId = Integer.parseInt(request.getParameter("itemId"));
            } catch (NumberFormatException e) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"物品ID格式错误\"}");
                return;
            }

            String reportType = request.getParameter("reportType");
            String description = request.getParameter("description");

            // 验证参数
            if (reportType == null || reportType.trim().isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"请选择举报类型\"}");
                return;
            }

            if (description == null || description.trim().isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"请填写举报描述\"}");
                return;
            }

            // 检查用户是否举报过同一物品
            // 这里可以添加逻辑防止重复举报

            // 创建举报对象
            Report report = new Report(
                    user.getUserId(),
                    "item",
                    itemId,
                    reportType.trim(),
                    description.trim()
            );

            // 保存到数据库
            boolean success = reportDAO.addReport(report);

            if (success) {
                out.write("{\"success\": true, \"message\": \"举报成功，我们将尽快处理\"}");
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.write("{\"success\": false, \"message\": \"举报失败，请稍后重试\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"success\": false, \"message\": \"系统错误: " + e.getMessage() + "\"}");
        } finally {
            out.close();
        }
    }

    // 添加一个GET方法用于检查举报状态
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        HttpSession session = request.getSession(false);

        try {
            if (session == null) {
                out.write("{\"hasReported\": false}");
                return;
            }

            User user = (User) session.getAttribute("user");
            if (user == null) {
                out.write("{\"hasReported\": false}");
                return;
            }

            int itemId;
            try {
                itemId = Integer.parseInt(request.getParameter("itemId"));
            } catch (NumberFormatException e) {
                out.write("{\"hasReported\": false}");
                return;
            }

            // 这里可以添加检查用户是否已经举报过该物品的逻辑
            // 暂时返回false
            out.write("{\"hasReported\": false}");

        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"hasReported\": false}");
        } finally {
            out.close();
        }
    }
}