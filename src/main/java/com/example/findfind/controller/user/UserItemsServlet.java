package com.example.findfind.controller.user;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/user/items")
public class UserItemsServlet extends HttpServlet {
    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            // 获取筛选参数
            String type = request.getParameter("type");
            String status = request.getParameter("status");

            // 构建重定向URL到个人中心，带上筛选参数
            String redirectUrl = request.getContextPath() + "/user/profile?tab=items";

            if (type != null && !type.isEmpty()) {
                redirectUrl += "&itemType=" + type;
            }

            if (status != null && !status.isEmpty()) {
                redirectUrl += "&itemStatus=" + status;
            }

            // 重定向到ProfileServlet
            response.sendRedirect(redirectUrl);

        } catch (Exception e) {
            e.printStackTrace();
            // 出错时也重定向到个人中心
            response.sendRedirect(request.getContextPath() + "/user/profile?tab=items");
        }
    }
}