package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet(name = "ResetPasswordServlet", urlPatterns = {"/reset-password"})
public class ResetPasswordServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. 详细记录请求信息
        System.out.println("=== RESET PASSWORD POST REQUEST ===");
        System.out.println("Request URL: " + request.getRequestURL());
        System.out.println("Query String: " + request.getQueryString());
        System.out.println("Content Type: " + request.getContentType());
        System.out.println("Character Encoding: " + request.getCharacterEncoding());

        // 2. 打印所有接收到的参数
        System.out.println("All parameters received:");
        java.util.Enumeration<String> paramNames = request.getParameterNames();
        if (!paramNames.hasMoreElements()) {
            System.out.println("WARNING: No parameters received at all!");
        } else {
            while (paramNames.hasMoreElements()) {
                String paramName = paramNames.nextElement();
                String paramValue = request.getParameter(paramName);
                System.out.println("  " + paramName + " = '" + paramValue + "'" +
                        (paramValue == null ? " (NULL)" :
                                paramValue.trim().isEmpty() ? " (EMPTY)" :
                                        " (Length: " + paramValue.length() + ")"));
            }
        }

        // 3. 获取特定参数
        String userIdStr = request.getParameter("userId");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        String username = request.getParameter("username");

        System.out.println("\nSpecific parameters:");
        System.out.println("userId = '" + userIdStr + "'");
        System.out.println("password = '" + (password != null ? "***" : "NULL") + "'");
        System.out.println("confirm_password = '" + (confirmPassword != null ? "***" : "NULL") + "'");
        System.out.println("username = '" + username + "'");

        // 4. 验证参数
        boolean hasError = false;
        StringBuilder errorMsg = new StringBuilder();

        if (userIdStr == null || userIdStr.trim().isEmpty()) {
            System.out.println("ERROR: userId is null or empty");
            errorMsg.append("用户ID不能为空");
            hasError = true;
        } else {
            System.out.println("userId validation passed");
        }

        if (password == null || password.trim().isEmpty()) {
            System.out.println("ERROR: password is null or empty");
            if (hasError) errorMsg.append("，");
            errorMsg.append("新密码不能为空");
            hasError = true;
        } else {
            System.out.println("password validation passed");
        }

        if (confirmPassword == null || confirmPassword.trim().isEmpty()) {
            System.out.println("ERROR: confirm_password is null or empty");
            if (hasError) errorMsg.append("，");
            errorMsg.append("确认密码不能为空");
            hasError = true;
        } else {
            System.out.println("confirm_password validation passed");
        }

        if (hasError) {
            System.out.println("Parameter validation failed: " + errorMsg.toString());
            request.setAttribute("error", errorMsg.toString());
            request.setAttribute("userId", userIdStr);
            request.setAttribute("username", username);
            request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
            return;
        }

        try {
            int userId = Integer.parseInt(userIdStr);

            // 验证密码长度
            if (password.length() < 6) {
                request.setAttribute("error", "密码长度至少需要6位");
                request.setAttribute("userId", userId);
                request.setAttribute("username", request.getParameter("username"));
                request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
                return;
            }

            // 验证密码一致性
            if (!password.equals(confirmPassword)) {
                request.setAttribute("error", "两次输入的密码不一致");
                request.setAttribute("userId", userId);
                request.setAttribute("username", request.getParameter("username"));
                request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
                return;
            }

            // 更新密码（实际应该加密）
            boolean success = userDAO.updatePassword(userId, password);

            if (success) {
                // 密码重置成功
                System.out.println("密码重置成功 - 用户ID: " + userId);

                // 设置成功信息
                request.setAttribute("resetSuccess", true);
                request.setAttribute("userId", userId);
                request.setAttribute("username", request.getParameter("username"));

                // 转发到重置密码页面显示成功信息
                request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
            } else {
                // 更新失败
                request.setAttribute("error", "密码重置失败，请稍后重试");
                request.setAttribute("userId", userId);
                request.setAttribute("username", request.getParameter("username"));
                request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
            }

        } catch (NumberFormatException e) {
            request.setAttribute("error", "用户ID格式错误");
            request.getRequestDispatcher("/jsp/user/reset_password.jsp").forward(request, response);
        }
    }
}