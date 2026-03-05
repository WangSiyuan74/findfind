package com.example.findfind.controller;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/search")
public class SearchServlet extends HttpServlet {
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

        try {
            // 获取搜索参数
            String keyword = request.getParameter("keyword");
            String category = request.getParameter("category");
            String location = request.getParameter("location");
            String type = request.getParameter("type");
            String status = request.getParameter("status");

            // 获取分页参数
            String pageStr = request.getParameter("page");
            String pageSizeStr = request.getParameter("pageSize");

            int page = 1;
            int pageSize = 12;

            try {
                if (pageStr != null && !pageStr.isEmpty()) {
                    page = Integer.parseInt(pageStr);
                }
                if (pageSizeStr != null && !pageSizeStr.isEmpty()) {
                    pageSize = Integer.parseInt(pageSizeStr);
                }
            } catch (NumberFormatException e) {
                // 使用默认值
            }

            // 执行搜索
            List<Item> itemList = itemDAO.searchItems(keyword, category, location, type, status, page, pageSize);

            // 获取总记录数
            int totalResults = itemDAO.countSearchResults(keyword, category, location, type, status);
            int totalPages = (int) Math.ceil((double) totalResults / pageSize);

            // 设置请求属性
            request.setAttribute("itemList", itemList);
            request.setAttribute("keyword", keyword);
            request.setAttribute("category", category);
            request.setAttribute("location", location);
            request.setAttribute("type", type);
            request.setAttribute("status", status);
            request.setAttribute("page", page);
            request.setAttribute("pageSize", pageSize);
            request.setAttribute("totalResults", totalResults);
            request.setAttribute("totalPages", totalPages);

            // 转发到搜索结果页面
            request.getRequestDispatcher("/jsp/search/results.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "搜索失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/error/500.jsp").forward(request, response);
        }
    }
}