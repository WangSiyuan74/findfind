package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet(name = "FindAccountServlet", urlPatterns = {"/find-account"})
public class FindAccountServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 显示查找账号页面
        request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String input = request.getParameter("usernameOrEmail");

        if (input == null || input.trim().isEmpty()) {
            request.setAttribute("error", "请输入用户名或邮箱");
            request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
            return;
        }

        // 查找用户
        User user = userDAO.findByUsernameOrEmail(input);

        if (user == null) {
            // 出于安全考虑，不提示"用户不存在"
            request.setAttribute("info", "如果账户存在，将显示安全问题");
            request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
            return;
        }

        // 检查用户是否设置了安全问题
        if (user.getSecurityQuestion() == null || user.getSecurityQuestion().isEmpty()) {
            request.setAttribute("error", "该账户未设置安全问题，请联系管理员");
            request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
            return;
        }

        // 用户存在且设置了安全问题，转发到验证页面
        request.setAttribute("user", user);
        request.setAttribute("userId", user.getUserId());
        request.setAttribute("securityQuestion", user.getSecurityQuestion());
        request.getRequestDispatcher("/jsp/user/verify_answer.jsp").forward(request, response);
    }
}