package com.example.findfind.controller.admin;

import com.example.findfind.dao.MessageDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.Message;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.ArrayList;

@WebServlet("/admin/messages")
public class AdminMessageServlet extends HttpServlet {

    private MessageDAO messageDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        messageDAO = new MessageDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            String action = request.getParameter("action");

            if ("view".equals(action)) {
                // 查看消息详情
                handleViewMessage(request, response);
            } else if ("delete".equals(action)) {
                // 删除消息
                handleDeleteMessage(request, response);
            } else if ("markRead".equals(action)) {
                // 标记为已读
                handleMarkAsRead(request, response);
            } else if ("markUnread".equals(action)) {
                // 标记为未读
                handleMarkAsUnread(request, response);
            } else {
                // 默认：显示消息列表
                handleMessageList(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // 使用URL编码处理中文错误信息
            String errorMsg = URLEncoder.encode("系统错误：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员（和doGet中的相同检查）
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            String action = request.getParameter("action");
            String idsParam = request.getParameter("ids");

            if ("delete".equals(action) && idsParam != null && !idsParam.trim().isEmpty()) {
                // 处理批量删除
                handleBatchDelete(request, response, idsParam);
            } else {
                // 如果不是批量删除，调用doGet处理其他操作
                doGet(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"系统错误: " + e.getMessage() + "\"}");
        }
    }

    private void handleBatchDelete(HttpServletRequest request, HttpServletResponse response, String idsParam)
            throws IOException {

        String[] idArray = idsParam.split(",");
        List<Integer> messageIds = new ArrayList<>();

        for (String id : idArray) {
            try {
                messageIds.add(Integer.parseInt(id.trim()));
            } catch (NumberFormatException e) {
                // 跳过无效的ID
            }
        }

        if (messageIds.isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"没有选择有效的消息\"}");
            return;
        }

        int successCount = 0;
        for (Integer messageId : messageIds) {
            if (messageDAO.deleteMessageByAdmin(messageId)) {
                successCount++;
            }
        }

        response.setContentType("application/json");
        if (successCount > 0) {
            response.getWriter().write("{\"success\": true, \"message\": \"成功删除 " + successCount + " 条消息\"}");
        } else {
            response.getWriter().write("{\"success\": false, \"message\": \"删除失败\"}");
        }
    }

    private void handleMessageList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // 获取搜索参数
            String searchKeyword = request.getParameter("search");
            String senderFilter = request.getParameter("sender");
            String receiverFilter = request.getParameter("receiver");
            String readStatus = request.getParameter("readStatus");

            // 分页参数
            int page = 1;
            int pageSize = 15;
            try {
                String pageParam = request.getParameter("page");
                if (pageParam != null && !pageParam.trim().isEmpty()) {
                    page = Integer.parseInt(pageParam);
                }
            } catch (NumberFormatException e) {
                page = 1;
            }

            // 获取消息列表
            List<Message> messages = messageDAO.getAllMessages(page, pageSize,
                    searchKeyword, senderFilter, receiverFilter, readStatus);
            int totalMessages = messageDAO.getMessageCount(searchKeyword,
                    senderFilter, receiverFilter, readStatus);

            // 计算总页数
            int totalPages = (int) Math.ceil((double) totalMessages / pageSize);

            // 获取用户列表（用于筛选下拉框）
            List<User> users = userDAO.getAllUsers(1, 100, null, null, null);

            // 设置请求属性
            request.setAttribute("messages", messages);
            request.setAttribute("totalMessages", totalMessages);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("pageSize", pageSize);
            request.setAttribute("searchKeyword", searchKeyword);
            request.setAttribute("senderFilter", senderFilter);
            request.setAttribute("receiverFilter", receiverFilter);
            request.setAttribute("readStatus", readStatus);
            request.setAttribute("users", users);

            // 统计信息
            int unreadCount = messageDAO.getUnreadCount(0); // 0表示所有用户
            request.setAttribute("unreadCount", unreadCount);

            // 转发到消息列表页面
            request.getRequestDispatcher("/jsp/admin/message_list.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "获取消息列表失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/admin/message_list.jsp").forward(request, response);
        }
    }

    private void handleViewMessage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                String errorMsg = URLEncoder.encode("消息ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
                return;
            }

            int messageId = Integer.parseInt(idParam);
            Message message = messageDAO.getMessageDetail(messageId);

            if (message == null) {
                String errorMsg = URLEncoder.encode("消息不存在", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
                return;
            }

            request.setAttribute("message", message);
            request.getRequestDispatcher("/jsp/admin/message_detail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            String errorMsg = URLEncoder.encode("消息ID格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        }
    }

    private void handleDeleteMessage(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                String errorMsg = URLEncoder.encode("消息ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
                return;
            }

            int messageId = Integer.parseInt(idParam);
            boolean success = messageDAO.deleteMessageByAdmin(messageId);

            if (success) {
                String msg = URLEncoder.encode("消息删除成功", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?msg=" + msg);
            } else {
                String errorMsg = URLEncoder.encode("消息删除失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
            }
        } catch (NumberFormatException e) {
            String errorMsg = URLEncoder.encode("消息ID格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = URLEncoder.encode("删除失败：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        }
    }

    private void handleMarkAsRead(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                String errorMsg = URLEncoder.encode("消息ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
                return;
            }

            int messageId = Integer.parseInt(idParam);
            boolean success = messageDAO.markAsReadByAdmin(messageId);

            if (success) {
                String msg = URLEncoder.encode("消息已标记为已读", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?msg=" + msg);
            } else {
                String errorMsg = URLEncoder.encode("标记失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
            }
        } catch (NumberFormatException e) {
            String errorMsg = URLEncoder.encode("消息ID格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = URLEncoder.encode("操作失败：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        }
    }

    private void handleMarkAsUnread(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                String errorMsg = URLEncoder.encode("消息ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
                return;
            }

            int messageId = Integer.parseInt(idParam);
            boolean success = messageDAO.markAsUnreadByAdmin(messageId);

            if (success) {
                String msg = URLEncoder.encode("消息已标记为未读", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?msg=" + msg);
            } else {
                String errorMsg = URLEncoder.encode("标记失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
            }
        } catch (NumberFormatException e) {
            String errorMsg = URLEncoder.encode("消息ID格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = URLEncoder.encode("操作失败：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/messages?error=" + errorMsg);
        }
    }

}