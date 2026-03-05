package com.example.findfind.controller.user;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/item/delete")
public class UserItemDeleteServlet extends HttpServlet {

    private ItemDAO itemDAO = new ItemDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            // 检查用户是否登录
            HttpSession session = request.getSession(false);
            if (session == null) {
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            User user = (User) session.getAttribute("user");
            if (user == null) {
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            // 获取要删除的物品ID
            String itemIdStr = request.getParameter("id");
            if (itemIdStr == null || itemIdStr.trim().isEmpty()) {
                out.write("{\"success\": false, \"message\": \"物品ID不能为空\"}");
                return;
            }

            int itemId = Integer.parseInt(itemIdStr);
            int userId = user.getUserId();

            System.out.println("用户删除物品请求 - 用户ID: " + userId + ", 物品ID: " + itemId);

            // 调用DAO删除方法（验证用户权限）
            boolean success = itemDAO.deleteItem(itemId, userId);

            if (success) {
                out.write("{\"success\": true, \"message\": \"删除成功\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"删除失败，可能物品不存在或无权删除\"}");
            }

        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"参数错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"服务器错误: " + e.getMessage() + "\"}");
        }
    }
}