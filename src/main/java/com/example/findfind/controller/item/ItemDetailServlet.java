package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.CommentDAO;  // 新增导入
import com.example.findfind.model.Item;
import com.example.findfind.model.User;
import com.example.findfind.model.Comment;  // 新增导入
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.ArrayList;
import java.util.Map;

@WebServlet("/item/detail")
public class ItemDetailServlet extends HttpServlet {

    private final ItemDAO itemDAO = new ItemDAO();
    private final CommentDAO commentDAO = new CommentDAO();  // 新增CommentDAO实例

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("=== 进入ItemDetailServlet，处理物品详情请求 ===");

        // 1. 获取参数
        String idParam = request.getParameter("id");
        System.out.println("接收到的物品ID参数: " + idParam);

        if (idParam == null || idParam.trim().isEmpty()) {
            System.out.println("物品ID参数为空，重定向到列表");
            redirectToList(request, response);
            return;
        }

        try {
            // 2. 获取物品
            int itemId = Integer.parseInt(idParam);
            System.out.println("正在查询物品ID: " + itemId);

            Item item = itemDAO.getItemById(itemId);

            if (item == null) {
                System.out.println("物品ID " + itemId + " 不存在");
                showError(request, response, "该物品不存在或已被删除");
                return;
            }

            System.out.println("找到物品: " + item.getTitle() + " (ID: " + item.getItemId() + ")");

            // 3. 处理业务逻辑
            processItemDetail(request, item);

            // 4. 转发到JSP
            System.out.println("转发到detail.jsp页面");
            request.getRequestDispatcher("/jsp/item/detail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            System.err.println("物品ID格式错误: " + e.getMessage());
            redirectToList(request, response);
        } catch (Exception e) {
            System.err.println("处理物品详情时出错: " + e.getMessage());
            e.printStackTrace();
            redirectToList(request, response);
        }
    }

    /**
     * 处理物品详情业务逻辑
     */
    private void processItemDetail(HttpServletRequest request, Item item) {
        System.out.println("开始处理物品详情，物品ID: " + item.getItemId());

        // 设置物品信息
        request.setAttribute("item", item);

        // ==================== 新增：获取评论列表 ====================
        try {
            System.out.println("正在获取评论列表...");
            List<Comment> comments = commentDAO.getCommentsByItemId(item.getItemId());
            System.out.println("获取到的评论数量: " + (comments != null ? comments.size() : "null"));

            // 设置评论列表到request
            request.setAttribute("comments", comments != null ? comments : new ArrayList<Comment>());
        } catch (Exception e) {
            System.err.println("获取评论列表时出错: " + e.getMessage());
            e.printStackTrace();
            // 出错时设置空列表
            request.setAttribute("comments", new ArrayList<Comment>());
        }
        // ==================== 新增结束 ====================

        // 获取所有状态列表
        List<Map<String, String>> allStatusList = Item.getStatusList();
        request.setAttribute("statusList", allStatusList);

        // 根据用户角色过滤状态
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (currentUser != null && currentUser.getUserId() == item.getUserId()) {
            // 发布者视角：显示所有状态
            request.setAttribute("filteredStatusList", allStatusList);
            request.setAttribute("isOwner", true);
            System.out.println("当前用户是物品所有者: " + currentUser.getUsername());
        } else {
            // 寻找者视角：仅显示寻找相关状态
            List<Map<String, String>> finderStatus = getFinderStatusList(allStatusList);
            request.setAttribute("filteredStatusList", finderStatus);
            request.setAttribute("isOwner", false);
            System.out.println("当前用户不是物品所有者");
        }
    }

    /**
     * 获取寻找者视角的状态列表
     */
    private List<Map<String, String>> getFinderStatusList(List<Map<String, String>> allStatusList) {
        List<Map<String, String>> finderStatus = new ArrayList<>();
        for (Map<String, String> status : allStatusList) {
            String code = status.get("code");
            if (Item.STATUS_FOUND.equals(code) || Item.STATUS_SEARCHING.equals(code)) {
                finderStatus.add(status);
            }
        }
        return finderStatus;
    }

    /**
     * 重定向到物品列表
     */
    private void redirectToList(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.sendRedirect(request.getContextPath() + "/item/list");
    }

    /**
     * 显示错误信息并转发到列表页
     */
    private void showError(HttpServletRequest request, HttpServletResponse response, String errorMsg)
            throws ServletException, IOException {
        request.setAttribute("error", errorMsg);
        request.getRequestDispatcher("/jsp/item/list.jsp").forward(request, response);
    }
}