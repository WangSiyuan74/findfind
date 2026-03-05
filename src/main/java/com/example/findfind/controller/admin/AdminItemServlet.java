package com.example.findfind.controller.admin;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.io.PrintWriter;

@WebServlet("/admin/items")
public class AdminItemServlet extends HttpServlet {

    private ItemDAO itemDAO = new ItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        // 检查是否是导出请求
        String action = request.getParameter("action");
        if ("export".equals(action)) {
            exportItems(request, response);
            return;
        }

        // 获取查询参数
        String type = request.getParameter("type");
        String category = request.getParameter("category");
        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String dateRange = request.getParameter("dateRange");

        // 获取物品列表
        List<Item> itemList = itemDAO.getItemsByCondition(type, category, keyword, null, status, "newest");

        // 设置请求属性
        request.setAttribute("itemList", itemList);
        request.setAttribute("type", type);
        request.setAttribute("category", category);
        request.setAttribute("keyword", keyword);
        request.setAttribute("status", status);
        request.setAttribute("dateRange", dateRange);

        // 转发到物品管理页面
        request.getRequestDispatcher("/jsp/admin/item_list.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            deleteItem(request, response);
        } else if ("batch".equals(action)) {
            batchAction(request, response);
        }
    }

    private void deleteItem(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        try {
            int itemId = Integer.parseInt(request.getParameter("itemId"));
            boolean success = itemDAO.deleteItem(itemId,-1); // -1表示管理员删除

            response.setContentType("application/json");
            if (success) {
                response.getWriter().write("{\"success\": true, \"message\": \"删除成功\"}");
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"删除失败\"}");
            }
        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"参数错误\"}");
        }
    }

    private void batchAction(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        // 实现批量操作逻辑
        response.setContentType("application/json");
        response.getWriter().write("{\"success\": true, \"message\": \"批量操作成功\"}");
    }

    private void exportItems(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        // 获取筛选参数（与列表页面相同的参数）
        String type = request.getParameter("type");
        String category = request.getParameter("category");
        String keyword = request.getParameter("keyword");
        String status = request.getParameter("status");
        String dateRange = request.getParameter("dateRange");

        // 获取物品列表（使用相同的筛选条件）
        List<Item> itemList = itemDAO.getItemsByCondition(type, category, keyword, null, status, "newest");

        try {
            // 设置响应头，告诉浏览器这是一个CSV文件
            response.setContentType("text/csv;charset=UTF-8");
            response.setCharacterEncoding("UTF-8");
            String fileName = "物品列表_" + System.currentTimeMillis() + ".csv";
            response.setHeader("Content-Disposition", "attachment;filename=\"" + fileName + "\"");

            // 创建CSV文件
            PrintWriter writer = response.getWriter();

            // 写入表头
            writer.write("\uFEFF"); // UTF-8 BOM，确保Excel正确打开中文
            writer.write("物品ID,标题,发布者,类型,分类,地点,状态,浏览量,发布时间\n");

            // 写入数据行
            for (Item item : itemList) {
                String line = String.format("%d,%s,%s,%s,%s,%s,%s,%d,%s\n",
                        item.getItemId(),
                        escapeCsv(item.getTitle()),
                        escapeCsv(item.getUsername() != null ? item.getUsername() : "用户已删除"),
                        item.getType().equals("lost") ? "丢失" : "捡到",
                        escapeCsv(item.getCategory()),
                        escapeCsv(item.getLocation()),
                        escapeCsv(getStatusChinese(item.getStatus())),
                        item.getViewCount(),
                        item.getCreateTime());
                writer.write(line);
            }

            writer.flush();
            writer.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "导出失败: " + e.getMessage());
        }
    }

    // CSV转义处理（处理逗号、引号等特殊字符）
    private String escapeCsv(String value) {
        if (value == null) return "";
        // 如果包含逗号、双引号或换行，则用双引号括起来
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }

    // 状态中文转换
    private String getStatusChinese(String status) {
        if (status == null) return "未知状态";
        switch (status) {
            case "pending": return "待认领";
            case "claimed": return "已认领";
            case "found": return "已找回";
            case "searching": return "寻找中";
            default: return status;
        }
    }
}