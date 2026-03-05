package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet(name = "ItemEditServlet", urlPatterns = {"/item/edit"})
public class ItemEditServlet extends HttpServlet {

    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String itemIdStr = request.getParameter("id");

        if (itemIdStr == null || itemIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/item/list");
            return;
        }

        try {
            int itemId = Integer.parseInt(itemIdStr);

            // 获取物品信息
            Item item = itemDAO.getItemById(itemId);

            if (item == null) {
                response.sendRedirect(request.getContextPath() + "/item/list");
                return;
            }

            // 检查权限：只有物品发布者可以编辑
            if (item.getUserId() != currentUser.getUserId()) {
                request.setAttribute("error", "您没有权限编辑此物品");
                request.getRequestDispatcher("/jsp/item/detail.jsp").forward(request, response);
                return;
            }

            request.setAttribute("item", item);
            request.getRequestDispatcher("/jsp/item/edit.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/item/list");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String itemIdStr = request.getParameter("itemId");
        String title = request.getParameter("title");
        String type = request.getParameter("type");
        String category = request.getParameter("category");
        String location = request.getParameter("location");
        String lostDateStr = request.getParameter("lostDate");
        String foundDateStr = request.getParameter("foundDate");
        String description = request.getParameter("description");
        String status = request.getParameter("status");

        try {
            int itemId = Integer.parseInt(itemIdStr);

            // 验证必要参数
            if (title == null || title.trim().isEmpty() ||
                    category == null || category.trim().isEmpty() ||
                    location == null || location.trim().isEmpty()) {

                request.getSession().setAttribute("error", "请填写所有必填字段");
                response.sendRedirect(request.getContextPath() + "/item/edit?id=" + itemId);
                return;
            }

            // 获取原物品信息以验证权限
            Item originalItem = itemDAO.getItemById(itemId);
            if (originalItem == null) {
                response.sendRedirect(request.getContextPath() + "/item/list");
                return;
            }

            // 检查权限
            if (originalItem.getUserId() != currentUser.getUserId()) {
                request.getSession().setAttribute("error", "您没有权限编辑此物品");
                response.sendRedirect(request.getContextPath() + "/item/detail?id=" + itemId);
                return;
            }

            // 创建更新后的物品对象
            Item item = new Item();
            item.setItemId(itemId);
            item.setUserId(currentUser.getUserId());
            item.setTitle(title);
            item.setType(type);
            item.setCategory(category);
            item.setLocation(location);
            item.setDescription(description);
            item.setStatus(status);

            // 设置图片路径（保持不变）
            item.setImageUrl(originalItem.getImageUrl());

            // 处理日期
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

            if ("lost".equals(type) && lostDateStr != null && !lostDateStr.trim().isEmpty()) {
                try {
                    Date lostDate = sdf.parse(lostDateStr);
                    item.setLostDate(lostDate);
                    item.setFoundDate(null);
                } catch (ParseException e) {
                    // 日期格式错误，使用原日期
                    item.setLostDate(originalItem.getLostDate());
                }
            } else if ("found".equals(type) && foundDateStr != null && !foundDateStr.trim().isEmpty()) {
                try {
                    Date foundDate = sdf.parse(foundDateStr);
                    item.setFoundDate(foundDate);
                    item.setLostDate(null);
                } catch (ParseException e) {
                    // 日期格式错误，使用原日期
                    item.setFoundDate(originalItem.getFoundDate());
                }
            } else {
                // 保持原日期
                item.setLostDate(originalItem.getLostDate());
                item.setFoundDate(originalItem.getFoundDate());
            }

            // 更新物品
            boolean success = itemDAO.updateItem(item);

            if (success) {
                request.getSession().setAttribute("success", "物品信息更新成功");
                response.sendRedirect(request.getContextPath() + "/item/detail?id=" + itemId);
            } else {
                request.getSession().setAttribute("error", "物品信息更新失败");
                response.sendRedirect(request.getContextPath() + "/item/edit?id=" + itemId);
            }

        } catch (NumberFormatException e) {
            request.getSession().setAttribute("error", "物品ID格式错误");
            response.sendRedirect(request.getContextPath() + "/item/list");
        }
    }
}