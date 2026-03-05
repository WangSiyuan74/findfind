package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import com.example.findfind.util.LogUtil;  // 导入日志工具类
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Date;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 记录访问登录页面的日志
        LogUtil.logUserAction(request, "访问登录页面", "用户认证", "用户访问登录页面");

        // 跳转到登录页面
        request.getRequestDispatcher("/jsp/user/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 设置编码
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 获取表单参数
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // 验证输入
        if (username == null || username.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {

            // 记录登录输入无效的日志
            LogUtil.logLogin(request, 0, username != null ? username : "未知", false,
                    "用户名/邮箱或密码为空");

            request.setAttribute("error", "用户名/邮箱和密码不能为空");
            request.getRequestDispatcher("/jsp/user/login.jsp").forward(request, response);
            return;
        }

        // 使用UserDAO的validateUser方法验证用户
        boolean isValid = userDAO.validateUser(username, password);

        if (!isValid) {
            // 验证失败，记录登录失败日志
            LogUtil.logLogin(request, 0, username, false, "用户名/邮箱或密码错误");

            request.setAttribute("error", "用户名/邮箱或密码错误");
            request.getRequestDispatcher("/jsp/user/login.jsp").forward(request, response);
            return;
        }

        // 验证通过，获取用户信息（使用新的方法同时支持用户名和邮箱）
        User user = userDAO.findByUsernameOrEmail(username);

        // 检查是否找到用户
        if (user == null) {
            LogUtil.logLogin(request, 0, username, false, "用户不存在");
            request.setAttribute("error", "用户名/邮箱不存在");
            request.getRequestDispatcher("/jsp/user/login.jsp").forward(request, response);
            return;
        }

        // 检查用户状态
        if (!"active".equals(user.getStatus())) {
            // 记录账号被禁用的登录失败日志
            LogUtil.logLogin(request, user.getUserId(), user.getUsername(), false,
                    "账号状态异常: " + user.getStatus());

            request.setAttribute("error", "您的账号已被禁用，请联系管理员");
            request.getRequestDispatcher("/jsp/user/login.jsp").forward(request, response);
            return;
        }

        // 更新最后登录时间
        boolean updateSuccess = userDAO.updateLastLogin(user.getUserId());

        if (!updateSuccess) {
            // 记录更新最后登录时间失败的日志（警告级别，但不影响登录）
            LogUtil.logError(request, "更新最后登录时间失败", "用户认证",
                    "用户ID: " + user.getUserId() + ", 用户名: " + user.getUsername());
        }

        // 创建session，保存用户信息
        HttpSession session = request.getSession();
        session.setAttribute("user", user);
        session.setAttribute("userId", user.getUserId());
        session.setAttribute("username", user.getUsername());
        session.setAttribute("role", user.getRole());
        session.setAttribute("lastLogin", new Date());

        // 记录登录成功日志
        LogUtil.logLogin(request, user.getUserId(), user.getUsername(), true,
                "登录成功，角色: " + user.getRole());

        // 登录成功，跳转到首页
        // 根据角色跳转到不同页面
        if ("admin".equals(user.getRole())) {
            // 记录管理员登录的额外日志
            LogUtil.logAdminAction(request, "管理员登录系统", "管理员账号: " + user.getUsername() +
                    " 成功登录后台管理系统");

            // 管理员跳转到后台
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        } else {
            // 记录普通用户登录日志
            LogUtil.logUserAction(request, "用户登录成功", "用户认证",
                    "普通用户 " + user.getUsername() + " 登录系统");

            // 普通用户跳转到首页
            response.sendRedirect(request.getContextPath() + "/home");
        }
    }
}