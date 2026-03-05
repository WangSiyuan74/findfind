package com.example.findfind.controller.admin;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin/items/delete")
public class AdminItemDeleteServlet extends HttpServlet {

    private ItemDAO itemDAO = new ItemDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        // 检查管理员权限
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.getWriter().write("{\"success\": false, \"message\": \"未登录\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.getWriter().write("{\"success\": false, \"message\": \"无权限\"}");
            return;
        }

        try {
            // 获取要删除的物品ID
            int itemId = Integer.parseInt(request.getParameter("itemId"));

            System.out.println("管理员删除物品请求，itemId: " + itemId);

            // 调用DAO删除方法
            boolean success = itemDAO.deleteItemByAdmin(itemId);

            if (success) {
                response.getWriter().write("{\"success\": true, \"message\": \"删除成功\"}");
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"删除失败\"}");
            }

        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"参数错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"服务器错误\"}");
        }
    }
}