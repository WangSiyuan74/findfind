package com.example.findfind.controller.user;

import com.example.findfind.dao.MessageDAO;
import com.example.findfind.model.Message;
import com.example.findfind.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "UserMessagesServlet", urlPatterns = {"/user/messages"})
public class UserMessagesServlet extends HttpServlet {

    private MessageDAO messageDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        messageDAO = new MessageDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // ✅ 正确调用：获取用户作为接收者的消息（false表示获取全部消息，包括已读和未读）
        List<Message> messages = messageDAO.getMessagesByReceiver(currentUser.getUserId(), false);
        request.setAttribute("messages", messages);

        // ✅ 获取未读消息数量（用于显示红点提示）
        int unreadCount = messageDAO.getUnreadCount(currentUser.getUserId());
        request.setAttribute("unreadCount", unreadCount);

        // 转发到我的信息页面
        request.getRequestDispatcher("/user/messages.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}