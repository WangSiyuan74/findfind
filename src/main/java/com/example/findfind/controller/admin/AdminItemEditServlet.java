package com.example.findfind.controller.admin;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;
import com.example.findfind.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/admin/items/edit")
public class AdminItemEditServlet extends HttpServlet {

    private ItemDAO itemDAO = new ItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            // 获取要编辑的物品ID
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/admin/items");
                return;
            }

            int itemId = Integer.parseInt(idParam);

            // 获取物品信息
            Item item = itemDAO.getItemById(itemId);
            if (item == null) {
                // 物品不存在，返回物品列表
                request.setAttribute("error", "物品不存在或已被删除");
                request.getRequestDispatcher("/jsp/admin/item_list.jsp").forward(request, response);
                return;
            }

            // 设置请求属性
            request.setAttribute("item", item);
            request.setAttribute("isAdminEdit", true); // 标记为管理员编辑模式

            // 转发到编辑页面（使用用户端的编辑页面）
            request.getRequestDispatcher("/jsp/item/edit.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/items");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "加载物品失败");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"未登录\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"无权限\"}");
            return;
        }

        // 用于调试
        System.out.println("=== 开始处理管理员物品编辑请求 ===");

        try {
            request.setCharacterEncoding("UTF-8");
            response.setContentType("application/json;charset=UTF-8");

            // 获取表单数据
            String idParam = request.getParameter("itemId");
            System.out.println("itemId参数: " + idParam);

            if (idParam == null || idParam.trim().isEmpty()) {
                response.getWriter().write("{\"success\": false, \"message\": \"物品ID不能为空\"}");
                return;
            }

            int itemId = Integer.parseInt(idParam);
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String category = request.getParameter("category");
            String location = request.getParameter("location");
            String status = request.getParameter("status");
            String type = request.getParameter("type");

            // 获取日期参数
            String lostDateStr = request.getParameter("lostDate");
            String foundDateStr = request.getParameter("foundDate");

            System.out.println("表单数据:");
            System.out.println("itemId: " + itemId);
            System.out.println("title: " + title);
            System.out.println("description: " + description);
            System.out.println("category: " + category);
            System.out.println("location: " + location);
            System.out.println("status: " + status);
            System.out.println("type: " + type);
            System.out.println("lostDateStr: " + lostDateStr);
            System.out.println("foundDateStr: " + foundDateStr);

            // 基本验证
            if (title == null || title.trim().isEmpty()) {
                response.getWriter().write("{\"success\": false, \"message\": \"标题不能为空\"}");
                return;
            }

            // 获取物品信息（验证物品存在）
            Item item = itemDAO.getItemById(itemId);
            if (item == null) {
                response.getWriter().write("{\"success\": false, \"message\": \"物品不存在\"}");
                return;
            }

            // 如果没有传递type，使用原来的type
            if (type == null || type.trim().isEmpty()) {
                type = item.getType();
            }

            // 解析日期
            java.util.Date lostDate = null;
            java.util.Date foundDate = null;

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");

            if ("lost".equals(type) && lostDateStr != null && !lostDateStr.trim().isEmpty()) {
                try {
                    lostDate = sdf.parse(lostDateStr);
                    System.out.println("解析lostDate成功: " + lostDate);
                } catch (Exception e) {
                    System.err.println("解析lostDate失败: " + lostDateStr);
                    // 如果解析失败，使用当前时间
                    lostDate = new java.util.Date();
                }
            } else if ("found".equals(type) && foundDateStr != null && !foundDateStr.trim().isEmpty()) {
                try {
                    foundDate = sdf.parse(foundDateStr);
                    System.out.println("解析foundDate成功: " + foundDate);
                } catch (Exception e) {
                    System.err.println("解析foundDate失败: " + foundDateStr);
                    // 如果解析失败，使用当前时间
                    foundDate = new java.util.Date();
                }
            }

            // 使用新的管理员更新方法
            boolean success = itemDAO.updateItemByAdmin(
                    itemId, title, description, category, location,
                    status, lostDate, foundDate, type
            );

            if (success) {
                System.out.println("管理员更新物品成功");

                // 更新成功，设置成功消息
                session.setAttribute("message", "物品信息更新成功");

                // 返回JSON响应
                response.getWriter().write("{\"success\": true, \"message\": \"保存成功\", \"redirect\": \"" +
                        request.getContextPath() + "/admin/items\"}");
            } else {
                System.out.println("管理员更新物品失败");
                response.getWriter().write("{\"success\": false, \"message\": \"更新失败，请重试\"}");
            }

        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"参数格式错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"服务器错误: " + e.getMessage() + "\"}");
        } finally {
            System.out.println("=== 结束处理管理员物品编辑请求 ===\n");
        }
    }
    private boolean updateItemAsAdmin(int itemId, String title, String description,
                                      String category, String location, String status,
                                      String lostDateStr, String foundDateStr, String itemType) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            System.out.println("准备更新物品，类型: " + itemType + ", ID: " + itemId);

            // 使用正确的SQL语句，匹配数据库表结构
            String sql = "UPDATE items SET title = ?, description = ?, category = ?, " +
                    "location = ?, status = ?, updateTime = NOW() " +
                    "WHERE itemId = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, title);
            pstmt.setString(2, description);
            pstmt.setString(3, category);
            pstmt.setString(4, location);
            pstmt.setString(5, status);
            pstmt.setInt(6, itemId);

            System.out.println("执行SQL: " + sql);
            System.out.println("参数: title=" + title + ", description=" + description +
                    ", category=" + category + ", location=" + location +
                    ", status=" + status);

            int rows = pstmt.executeUpdate();
            System.out.println("影响行数: " + rows);

            if (rows > 0) {
                // 如果是丢失物品，更新lostDate
                if ("lost".equals(itemType) && lostDateStr != null && !lostDateStr.trim().isEmpty()) {
                    try {
                        String updateLostDateSql = "UPDATE items SET lostDate = ? WHERE itemId = ?";
                        PreparedStatement pstmt2 = conn.prepareStatement(updateLostDateSql);
                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                        Date lostDate = sdf.parse(lostDateStr);
                        pstmt2.setDate(1, new java.sql.Date(lostDate.getTime()));
                        pstmt2.setInt(2, itemId);
                        pstmt2.executeUpdate();
                        pstmt2.close();
                    } catch (Exception e) {
                        System.err.println("更新lostDate失败: " + e.getMessage());
                    }
                }
                // 如果是捡到物品，更新foundDate
                else if ("found".equals(itemType) && foundDateStr != null && !foundDateStr.trim().isEmpty()) {
                    try {
                        String updateFoundDateSql = "UPDATE items SET foundDate = ? WHERE itemId = ?";
                        PreparedStatement pstmt2 = conn.prepareStatement(updateFoundDateSql);
                        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                        Date foundDate = sdf.parse(foundDateStr);
                        pstmt2.setDate(1, new java.sql.Date(foundDate.getTime()));
                        pstmt2.setInt(2, itemId);
                        pstmt2.executeUpdate();
                        pstmt2.close();
                    } catch (Exception e) {
                        System.err.println("更新foundDate失败: " + e.getMessage());
                    }
                }
            }

            return rows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("SQL错误: " + e.getMessage());
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
}