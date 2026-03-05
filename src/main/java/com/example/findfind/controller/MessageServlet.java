package com.example.findfind.controller;

import com.example.findfind.model.Message;
import com.example.findfind.model.User;
import com.example.findfind.model.Item;
import com.example.findfind.dao.MessageDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.dao.ItemDAO;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Date;
import java.util.Map;

@WebServlet(name = "MessageServlet", urlPatterns = {"/messages/*"})
public class MessageServlet extends HttpServlet {

    private MessageDAO messageDAO;
    private UserDAO userDAO;
    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        messageDAO = new MessageDAO();
        userDAO = new UserDAO();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getPathInfo();

        try {
            if (action == null || action.equals("/")) {
                // 显示消息列表
                listMessages(request, response, user);
            } else if (action.equals("/inbox")) {
                // 收件箱
                showInbox(request, response, user);
            } else if (action.equals("/sent")) {
                // 已发送
                showSentMessages(request, response, user);
            } else if (action.equals("/send")) {
                // ✅ 合并：显示发送消息表单页面
                showSendForm(request, response, user);
            } else if (action.equals("/view")) {
                // 查看消息详情
                viewMessage(request, response, user);
            } else if (action.equals("/delete")) {
                // 删除消息
                deleteMessage(request, response, user);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getPathInfo();

        if (action.equals("/send")) {
            // ✅ 合并：处理消息发送
            sendMessage(request, response, user);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }

    // ================ 原有方法保持不变 ================

    private void listMessages(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        List<Message> inboxMessages = messageDAO.getMessagesByReceiver(user.getUserId(), true);
        int unreadCount = messageDAO.getUnreadCount(user.getUserId());

        request.setAttribute("inboxMessages", inboxMessages);
        request.setAttribute("unreadCount", unreadCount);
        request.setAttribute("active", "messages");

        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/message/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showInbox(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        System.out.println("=== showInbox（使用Map格式） ===");
        System.out.println("User ID: " + user.getUserId());

        // 使用新的Map方法
        List<Map<String, Object>> messages = messageDAO.getInboxMessagesWithAvatar(user.getUserId(), false);

        System.out.println("Messages count: " + messages.size());
        for (Map<String, Object> msg : messages) {
            System.out.println("Message: ID=" + msg.get("messageId") +
                    ", Title=" + msg.get("title") +
                    ", From=" + msg.get("fromUserName"));
        }

        request.setAttribute("messages", messages);
        request.setAttribute("type", "inbox");
        request.setAttribute("active", "messages");

        // 添加未读数量
        int unreadCount = messageDAO.getUnreadCount(user.getUserId());
        request.setAttribute("unreadCount", unreadCount);

        RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/message/inbox.jsp");
        dispatcher.forward(request, response);
    }

    private void showSentMessages(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        try {
            // 使用正确的方法获取包含头像的已发送消息
            List<Map<String, Object>> sentMessages = messageDAO.getSentMessagesWithAvatar(user.getUserId());

            // 设置请求属性
            request.setAttribute("sentMessages", sentMessages);
            request.setAttribute("type", "sent");
            request.setAttribute("active", "messages");

            // 转发到已发送消息页面
            RequestDispatcher dispatcher = request.getRequestDispatcher("/jsp/message/sent_messages.jsp");
            dispatcher.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "加载已发送消息失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/error/500.jsp").forward(request, response);
        }
    }

    // ================ 合并的方法 ================

    /**
     * ✅ 合并：显示发送消息表单页面
     */
    private void showSendForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String itemIdStr = request.getParameter("itemId");
        String receiverIdStr = request.getParameter("receiverId");

        // 打印调试信息
        System.out.println("DEBUG MessageServlet.showSendForm():");
        System.out.println("  itemId=" + itemIdStr + ", receiverId=" + receiverIdStr);
        System.out.println("  Current user: " + user.getUsername() + " (ID: " + user.getUserId() + ")");

        // 如果 itemId 为 0 或无效，不强制要求
        if (receiverIdStr == null || receiverIdStr.trim().isEmpty()) {
            request.setAttribute("error", "缺少必要参数：receiverId");
            request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);
            return;
        }

        try {
            int receiverId = Integer.parseInt(receiverIdStr);

            // 检查接收者是否存在
            User receiver = userDAO.findById(receiverId);
            if (receiver == null) {
                request.setAttribute("error", "接收者不存在");
                request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);
                return;
            }

            // 不能给自己发消息
            if (user.getUserId() == receiverId) {
                request.setAttribute("error", "不能给自己发送消息");
                request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);
                return;
            }

            // 如果有 itemId，尝试获取物品信息
            if (itemIdStr != null && !itemIdStr.trim().isEmpty()) {
                try {
                    int itemId = Integer.parseInt(itemIdStr);
                    Item item = itemDAO.getItemById(itemId);
                    if (item != null) {
                        request.setAttribute("item", item);
                    } else {
                        // 物品不存在，但仍然可以发送消息（不强制要求物品存在）
                        request.setAttribute("itemId", itemId);
                    }
                } catch (NumberFormatException e) {
                    // 忽略无效的 itemId
                }
            }

            // 设置属性
            request.setAttribute("receiverId", receiverId);
            request.setAttribute("receiver", receiver);
            request.setAttribute("active", "messages");

            // 转发到发送页面
            request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            request.setAttribute("error", "参数格式错误");
            request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "系统错误：" + e.getMessage());
            request.getRequestDispatcher("/jsp/message/send.jsp").forward(request, response);
        }
    }

    /**
     * ✅ 合并：处理消息发送
     */
    private void sendMessage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        PrintWriter out = response.getWriter();

        try {
            String itemIdStr = request.getParameter("itemId");
            String receiverIdStr = request.getParameter("receiverId");
            String title = request.getParameter("title");
            String content = request.getParameter("content");

            // 打印调试信息
            System.out.println("=== DEBUG MessageServlet.sendMessage() ===");
            System.out.println("itemId=" + itemIdStr + ", receiverId=" + receiverIdStr);
            System.out.println("title=" + title + ", content=" + content);
            System.out.println("当前用户: " + user.getUsername() + " (ID: " + user.getUserId() + ")");

            if (receiverIdStr == null || receiverIdStr.trim().isEmpty() ||
                    title == null || title.trim().isEmpty() ||
                    content == null || content.trim().isEmpty()) {
                out.write("{\"success\": false, \"message\": \"缺少必要参数\"}");
                return;
            }

            int receiverId = Integer.parseInt(receiverIdStr);

            // 不能给自己发消息
            if (user.getUserId() == receiverId) {
                out.write("{\"success\": false, \"message\": \"不能给自己发送消息\"}");
                return;
            }

            // 创建消息
            Message message = new Message();
            message.setFromUserId(user.getUserId());
            message.setToUserId(receiverId);
            message.setFromUserName(user.getUsername() != null ? user.getUsername() : "用户");
            message.setTitle(title);
            message.setContent(content);
            message.setIsRead(0);
            message.setCreateTime(new Date());

// 如果有 itemId，设置 itemId，否则为 0
            if (itemIdStr != null && !itemIdStr.trim().isEmpty()) {
                try {
                    int itemId = Integer.parseInt(itemIdStr);
                    message.setItemId(itemId);
                    System.out.println("DEBUG: 设置 itemId = " + itemId);
                } catch (NumberFormatException e) {
                    System.out.println("DEBUG: itemId 格式错误: " + itemIdStr);
                    message.setItemId(0); // 设置为 0，表示没有关联物品
                }
            } else {
                message.setItemId(0); // 设置为 0，表示没有关联物品
            }

// 保存消息
            System.out.println("DEBUG: 开始保存消息到数据库...");
            System.out.println("消息对象: " + message.toString());

            boolean success = messageDAO.addMessage(message);

            System.out.println("DEBUG: 保存结果: " + (success ? "成功" : "失败"));

            if (success) {
                out.write("{\"success\": true, \"message\": \"消息发送成功\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"消息发送失败\"}");
            }

        } catch (NumberFormatException e) {
            System.out.println("DEBUG: NumberFormatException: " + e.getMessage());
            out.write("{\"success\": false, \"message\": \"参数格式错误\"}");
        } catch (Exception e) {
            System.out.println("DEBUG: Exception: " + e.getMessage());
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"发送失败: " + e.getMessage() + "\"}");
        }
    }

    private void viewMessage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        String messageIdStr = request.getParameter("id");
        System.out.println("=== viewMessage（使用Map格式） ===");
        System.out.println("Message ID: " + messageIdStr);
        System.out.println("Current User ID: " + user.getUserId());

        if (messageIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/messages/inbox");
            return;
        }

        try {
            int messageId = Integer.parseInt(messageIdStr);
            // 使用新的Map方法
            Map<String, Object> message = messageDAO.getMessageByIdAsMap(messageId);

            System.out.println("Message found: " + (message != null));
            if (message != null) {
                System.out.println("Message details - From: " + message.get("fromUserId") +
                        ", To: " + message.get("toUserId"));
            }

            if (message == null) {
                request.setAttribute("error", "消息不存在");
                request.getRequestDispatcher("/jsp/message/view.jsp").forward(request, response);
                return;
            }

            // 权限检查
            int fromUserId = (Integer) message.get("fromUserId");
            int toUserId = (Integer) message.get("toUserId");
            boolean hasPermission = (fromUserId == user.getUserId() ||
                    toUserId == user.getUserId());

            if (!hasPermission) {
                System.out.println("Permission denied for user " + user.getUserId());
                request.setAttribute("error", "无权查看此消息");
                request.getRequestDispatcher("/jsp/message/view.jsp").forward(request, response);
                return;
            }

            // 标记为已读（如果是收件人）
            if (toUserId == user.getUserId()) {
                Integer isRead = (Integer) message.get("isRead");
                if (isRead != null && isRead == 0) {
                    messageDAO.markAsRead(messageId);
                    message.put("isRead", 1);
                }
            }

            request.setAttribute("message", message);
            request.getRequestDispatcher("/jsp/message/view.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            System.out.println("Invalid message ID format: " + messageIdStr);
            request.setAttribute("error", "无效的消息ID");
            request.getRequestDispatcher("/jsp/message/view.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "系统错误: " + e.getMessage());
            request.getRequestDispatcher("/jsp/message/view.jsp").forward(request, response);
        }
    }

    private void deleteMessage(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {

        String messageIdStr = request.getParameter("id");
        String type = request.getParameter("type");

        if (messageIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/messages/inbox");
            return;
        }

        try {
            int messageId = Integer.parseInt(messageIdStr);
            int rowsAffected = messageDAO.deleteMessage(messageId, user.getUserId());
            boolean success = (rowsAffected > 0);

            if (success) {
                request.getSession().setAttribute("success", "消息删除成功");
            } else {
                request.getSession().setAttribute("error", "消息删除失败");
            }

            if ("sent".equals(type)) {
                response.sendRedirect(request.getContextPath() + "/messages/sent");
            } else {
                response.sendRedirect(request.getContextPath() + "/messages/inbox");
            }

        } catch (NumberFormatException e) {
            // ✅ 修复：添加缺失的双引号
            response.sendRedirect(request.getContextPath() + "/messages/inbox");
        }
    }
}