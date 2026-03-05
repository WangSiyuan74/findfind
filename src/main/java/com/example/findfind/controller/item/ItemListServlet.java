package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/item/list")
public class ItemListServlet extends HttpServlet {
    private ItemDAO itemDao;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDao = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        try {
            // 获取查询参数
            String type = request.getParameter("type");
            String category = request.getParameter("category");
            String status = request.getParameter("status");
            String keyword = request.getParameter("keyword");
            String location = request.getParameter("location");
            String orderBy = request.getParameter("orderBy");

            // 获取物品列表
            List<Item> itemList = itemDao.getItemsByCondition(type, category, keyword, location, status, orderBy);

            // 获取统计信息 - 添加寻找中统计
            int lostCount = ItemDAO.getLostCount();
            int foundCount = ItemDAO.getFoundCount();
            int pendingCount = ItemDAO.getPendingCount();
            // 添加寻找中统计（需要在ItemDAO中添加getSearchingCount方法）
            int searchingCount = ItemDAO.getSearchingCount();  // 需要先在ItemDAO中实现这个方法

            // 设置属性
            request.setAttribute("itemList", itemList);
            request.setAttribute("lostCount", lostCount);
            request.setAttribute("foundCount", foundCount);
            request.setAttribute("pendingCount", pendingCount);
            request.setAttribute("searchingCount", searchingCount);  // 添加这个

            // 转发到JSP
            request.getRequestDispatcher("/jsp/item/list.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "获取物品列表失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/error/500.jsp").forward(request, response);
        }
    }
}