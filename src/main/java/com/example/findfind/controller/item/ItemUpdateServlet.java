package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/item/updateStatus")
public class ItemUpdateServlet extends HttpServlet {
    private ItemDAO itemDAO = new ItemDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        Map<String, Object> result = new HashMap<>();

        try {
            // 获取参数
            int itemId = Integer.parseInt(request.getParameter("itemId"));
            String status = request.getParameter("status");

            // 验证参数 - 修改为4个状态
            if (!"pending".equals(status) && !"claimed".equals(status) &&
                    !"found".equals(status) && !"searching".equals(status)) {  // 修改这里
                result.put("success", false);
                result.put("message", "无效的状态值");
                out.print(new Gson().toJson(result));
                return;
            }

            // 获取当前登录用户
            HttpSession session = request.getSession();
            User currentUser = (User) session.getAttribute("user");
            if (currentUser == null) {
                result.put("success", false);
                result.put("message", "请先登录");
                out.print(new Gson().toJson(result));
                return;
            }

            // 获取物品并验证权限（必须是发布者）
            Item item = itemDAO.getItemById(itemId);
            if (item == null) {
                result.put("success", false);
                result.put("message", "物品不存在");
                out.print(new Gson().toJson(result));
                return;
            }

            if (item.getUserId() != currentUser.getUserId()) {
                result.put("success", false);
                result.put("message", "无权修改此物品状态");
                out.print(new Gson().toJson(result));
                return;
            }

            // 执行状态更新
            boolean success = itemDAO.updateItemStatus(itemId, status);
            result.put("success", success);
            result.put("message", success ? "状态更新成功" : "更新失败");

        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "服务器内部错误");
        } finally {
            out.print(new Gson().toJson(result));
            out.close();
        }
    }
}