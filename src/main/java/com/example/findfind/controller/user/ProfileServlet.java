package com.example.findfind.controller.user;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.MessageDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.Message;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.List;

@WebServlet("/user/profile")
public class ProfileServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();
    private ItemDAO itemDAO = new ItemDAO();
    private MessageDAO messageDAO = new MessageDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");

        try {
            // =============== 1. 获取筛选参数 ===============
            String itemType = request.getParameter("itemType"); // 物品类型筛选
            String itemStatus = request.getParameter("itemStatus"); // 物品状态筛选

            // 旧的参数名兼容（从UserItemsServlet来的）
            String type = request.getParameter("type");
            String status = request.getParameter("status");

            // 统一处理参数
            if (itemType == null && type != null) {
                itemType = type;
            }
            if (itemStatus == null && status != null) {
                itemStatus = status;
            }

            // =============== 2. 获取用户发布的物品 ===============
            List<Item> userItems = itemDAO.getItemsByUser(user.getUserId());

            // 创建final变量供lambda使用
            final String filterType = itemType;  // 复制到final变量
            final String filterStatus = itemStatus;  // 复制到final变量

            // 根据类型筛选
            if (filterType != null && !filterType.isEmpty()) {
                userItems.removeIf(item -> !filterType.equals(item.getType()));
            }

            // 根据状态筛选
            if (filterStatus != null && !filterStatus.isEmpty()) {
                userItems.removeIf(item -> !filterStatus.equals(item.getStatus()));
            }

            request.setAttribute("userItems", userItems);
            request.setAttribute("itemType", filterType);
            request.setAttribute("itemStatus", filterStatus);

            // =============== 3. 获取统计信息 ===============
            int lostCount = itemDAO.getItemCountByUserAndType(user.getUserId(), "lost");
            int foundCount = itemDAO.getItemCountByUserAndType(user.getUserId(), "found");
            int pendingCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "pending");
            // 修改：completedCount 改为 foundItemCount（已找回）
            int foundItemCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "found");
            // 添加寻找中统计
            int searchingCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "searching");

            // 筛选后的统计
            int filteredLostCount = lostCount;
            int filteredFoundCount = foundCount;

            if ("lost".equals(filterType)) {
                filteredFoundCount = 0;
            } else if ("found".equals(filterType)) {
                filteredLostCount = 0;
            }

            request.setAttribute("lostCount", lostCount);
            request.setAttribute("foundCount", foundCount);
            request.setAttribute("pendingCount", pendingCount);
            request.setAttribute("foundItemCount", foundItemCount);  // 修改这里
            request.setAttribute("searchingCount", searchingCount);   // 添加这个
            request.setAttribute("filteredLostCount", filteredLostCount);
            request.setAttribute("filteredFoundCount", filteredFoundCount);

            // =============== 4. 获取用户消息 ===============
            List<Message> messages = messageDAO.getMessagesByReceiver(user.getUserId(), false);
            int unreadCount = messageDAO.getUnreadCount(user.getUserId());
            request.setAttribute("messages", messages);
            request.setAttribute("unreadCount", unreadCount);

            // =============== 5. 获取已发送消息 ===============
            List<Message> sentMessages = messageDAO.getMessagesBySender(user.getUserId());
            request.setAttribute("sentMessages", sentMessages);

            // =============== 6. 更新用户信息 ===============
            User updatedUser = userDAO.findById(user.getUserId());

            if (updatedUser != null) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                if (updatedUser.getCreateTime() != null) {
                    request.setAttribute("createTimeFormatted",
                            sdf.format(updatedUser.getCreateTime()));
                }
                if (updatedUser.getLastLogin() != null) {
                    request.setAttribute("lastLoginFormatted",
                            sdf.format(updatedUser.getLastLogin()));
                }
                session.setAttribute("user", updatedUser);
                user = updatedUser;
            }

            // =============== 7. 设置选项卡激活状态 ===============
            String tab = request.getParameter("tab");
            if (tab == null) {
                // 如果有物品筛选参数，默认激活items选项卡
                if (itemType != null || itemStatus != null) {
                    tab = "items";
                }
            }
            request.setAttribute("activeTab", tab);

            // 调试信息
            System.out.println("=== ProfileServlet 调试信息 ===");
            System.out.println("用户ID: " + user.getUserId());
            System.out.println("激活选项卡: " + tab);
            System.out.println("物品类型筛选: " + itemType);
            System.out.println("物品状态筛选: " + itemStatus);
            System.out.println("物品数量: " + (userItems != null ? userItems.size() : 0));

            // 转发到个人中心页面
            request.getRequestDispatcher("/jsp/user/user_profile.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "加载个人中心失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/error/500.jsp").forward(request, response);
        }
    }
}