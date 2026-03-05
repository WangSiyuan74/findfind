package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/user/delete")
public class DeleteUserServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null) {
            out.print("{\"success\": false, \"message\": \"用户未登录\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (user == null) {
            out.print("{\"success\": false, \"message\": \"用户未登录\"}");
            return;
        }

        String password = request.getParameter("password");
        if (password == null || password.trim().isEmpty()) {
            out.print("{\"success\": false, \"message\": \"请输入密码\"}");
            return;
        }

        try {
            // 验证密码
            boolean valid = userDAO.verifyPassword(user.getUserId(), password);
            if (!valid) {
                out.print("{\"success\": false, \"message\": \"密码错误\"}");
                return;
            }

            // 删除用户（软删除或硬删除，根据你的需求）
            boolean deleted = userDAO.deleteUser(user.getUserId());

            if (deleted) {
                // 清除session
                session.invalidate();
                out.print("{\"success\": true, \"message\": \"账户已删除\"}");
            } else {
                out.print("{\"success\": false, \"message\": \"删除失败，请稍后重试\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\": false, \"message\": \"服务器错误：\" + e.getMessage()}");
        }
    }
}