package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet(name = "VerifyAnswerServlet", urlPatterns = {"/verify-answer"})
public class VerifyAnswerServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userIdStr = request.getParameter("userId");
        String securityAnswer = request.getParameter("securityAnswer");

        if (userIdStr == null || securityAnswer == null) {
            request.setAttribute("error", "参数错误");
            request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
            return;
        }

        try {
            int userId = Integer.parseInt(userIdStr);

            // 验证安全问题答案
            boolean isValid = userDAO.verifySecurityAnswer(userId, securityAnswer);

            if (isValid) {
                // 验证成功，跳转到重置密码页面
                System.out.println("安全答案验证成功，用户ID: " + userId);

                // 获取完整的用户信息
                User user = userDAO.findById(userId);
                if (user != null) {
                    request.setAttribute("userId", userId);
                    request.setAttribute("username", user.getUsername());
                    request.setAttribute("phone", user.getPhone());
                    request.setAttribute("email", user.getEmail());

                    // 清除任何可能存在的错误信息
                    request.removeAttribute("error");

                    // 设置成功信息
                    request.setAttribute("success", "验证成功，请设置新密码");

                    // 转发到重置密码页面
                    request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
                    return;
                }
            } else {
                // 验证失败
                request.setAttribute("error", "安全问题的答案错误");
                request.setAttribute("userId", userId);
                // 重新获取安全问题
                com.example.findfind.model.User user = userDAO.findById(userId);
                if (user != null) {
                    request.setAttribute("securityQuestion", user.getSecurityQuestion());
                }
                request.getRequestDispatcher("/jsp/user/verify_answer.jsp").forward(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "参数格式错误");
            request.getRequestDispatcher("/jsp/user/find_account.jsp").forward(request, response);
        }
    }
}