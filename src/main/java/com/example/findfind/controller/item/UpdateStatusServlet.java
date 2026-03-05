package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/item/update-status")
public class UpdateStatusServlet extends HttpServlet {

    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("=== 开始处理状态更新请求 ===");

        // 设置响应类型
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            // 获取参数
            String itemIdStr = request.getParameter("itemId");
            String status = request.getParameter("status");

            System.out.println("接收到参数 - itemId: " + itemIdStr + ", status: " + status);

            // 验证参数
            if (itemIdStr == null || status == null || itemIdStr.isEmpty() || status.isEmpty()) {
                System.out.println("参数错误：itemId或status为空");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"参数错误：缺少itemId或status\"}");
                return;
            }

            // 验证状态值
            if (!isValidStatus(status)) {
                System.out.println("无效的状态值：" + status);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"无效的状态值\"}");
                return;
            }

            int itemId;
            try {
                itemId = Integer.parseInt(itemIdStr);
            } catch (NumberFormatException e) {
                System.out.println("itemId格式错误：" + itemIdStr);
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"success\": false, \"message\": \"物品ID格式错误\"}");
                return;
            }

            // 获取用户信息
            HttpSession session = request.getSession(false);
            if (session == null) {
                System.out.println("用户未登录");
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            User user = (User) session.getAttribute("user");
            if (user == null) {
                System.out.println("会话中用户信息不存在");
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                out.write("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            System.out.println("当前用户ID：" + user.getUserId() + ", 角色：" + user.getRole());

            // 获取物品信息
            Item item = itemDAO.getItemById(itemId);
            if (item == null) {
                System.out.println("物品不存在，ID：" + itemId);
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.write("{\"success\": false, \"message\": \"物品不存在\"}");
                return;
            }

            System.out.println("物品信息 - ID：" + item.getItemId() + ", 发布者ID：" + item.getUserId() + ", 当前状态：" + item.getStatus());

            // 权限检查
            boolean isOwner = item.getUserId() == user.getUserId();
            boolean isAdmin = "admin".equals(user.getRole());

            if (!isOwner && !isAdmin) {
                System.out.println("权限不足 - 用户ID：" + user.getUserId() + " 不是物品发布者");
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                out.write("{\"success\": false, \"message\": \"只有发布者或管理员可以修改状态\"}");
                return;
            }

            // 检查状态是否与当前相同
            if (status.equals(item.getStatus())) {
                System.out.println("状态未改变，无需更新");
                out.write("{\"success\": true, \"message\": \"状态未改变\"}");
                return;
            }

            // 更新状态
            System.out.println("准备更新状态为：" + status);
            boolean success = itemDAO.updateItemStatus(itemId, status);

            if (success) {
                System.out.println("状态更新成功");
                out.write("{\"success\": true, \"message\": \"状态更新成功\"}");
            } else {
                System.out.println("数据库更新失败");
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.write("{\"success\": false, \"message\": \"状态更新失败，数据库错误\"}");
            }

        } catch (Exception e) {
            System.err.println("处理状态更新时发生异常：");
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"success\": false, \"message\": \"服务器内部错误\"}");
        } finally {
            out.close();
            System.out.println("=== 状态更新请求处理完成 ===\n");
        }
    }

    // 验证状态值是否有效 - 修改为只接受4个状态
    private boolean isValidStatus(String status) {
        return status != null &&
                (status.equals("pending") ||     // 待认领
                        status.equals("claimed") ||     // 已认领
                        status.equals("found") ||        // 已找回
                        status.equals("searching"));    // 寻找中
    }
}