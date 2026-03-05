package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 跳转到注册页面
        request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 设置编码
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 获取表单参数（新增安全问题和答案）
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String securityQuestion = request.getParameter("securityQuestion");
        String securityAnswer = request.getParameter("securityAnswer");

        // 验证输入（新增安全问题和答案的验证）
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                securityQuestion == null || securityQuestion.trim().isEmpty() ||
                securityAnswer == null || securityAnswer.trim().isEmpty()) {
            request.setAttribute("error", "用户名、密码、安全问题和答案不能为空");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 检查用户名长度
        if (username.length() < 3 || username.length() > 20) {
            request.setAttribute("error", "用户名长度应在3-20个字符之间");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 检查密码长度
        if (password.length() < 6) {
            request.setAttribute("error", "密码长度不能少于6位");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 检查安全问题答案长度（至少2个字符）
        if (securityAnswer.trim().length() < 1) {
            request.setAttribute("error", "安全问题答案至少需要1个字符");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 检查用户名是否已存在
        if (userDAO.isUsernameExist(username)) {
            request.setAttribute("error", "用户名已存在，请选择其他用户名");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 检查邮箱是否已存在（如果邮箱不为空）
        if (email != null && !email.trim().isEmpty() && userDAO.isEmailExist(email)) {
            request.setAttribute("error", "邮箱已被注册，请使用其他邮箱");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
            return;
        }

        // 创建用户对象
        User user = new User();
        user.setUsername(username);
        user.setPassword(password); // 注意：这里传递明文密码，UserDAO的create方法会用BCrypt加密
        user.setEmail(email);
        user.setPhone(phone);

        // 【核心修改】设置安全问题和答案
        user.setSecurityQuestion(securityQuestion);
        user.setSecurityAnswer(securityAnswer); // UserDAO的create方法会对答案进行BCrypt加密

        // 设置默认角色和状态
        user.setRole("user");
        user.setStatus("active");

        // 保存用户到数据库
        boolean success = userDAO.create(user);

        if (success) {
            // 注册成功，跳转到登录页面
            request.setAttribute("success", "注册成功，请登录");
            response.sendRedirect(request.getContextPath() + "/login");
        } else {
            request.setAttribute("error", "注册失败，请稍后重试");
            request.getRequestDispatcher("/jsp/user/register.jsp").forward(request, response);
        }
    }
}