package com.example.findfind.controller.user;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import com.example.findfind.util.LogUtil;
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 销毁session
        HttpSession session = request.getSession(false);
        if (session != null) {
            // 获取用户信息用于日志记录
            Integer userId = (Integer) session.getAttribute("userId");
            String username = (String) session.getAttribute("username");
            String role = (String) session.getAttribute("role");

            // 记录登出日志
            if (userId != null && username != null) {
                LogUtil.logUserAction(request, "用户登出", "用户认证",
                        "用户 " + username + " 登出系统");

                if ("admin".equals(role)) {
                    LogUtil.logAdminAction(request, "管理员登出",
                            "管理员 " + username + " 登出后台系统");
                }
            }

            // 销毁session
            session.invalidate();
        }

        // 跳转到首页
        response.sendRedirect(request.getContextPath() + "/jsp/index.jsp");
    }
}