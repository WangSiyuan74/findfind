package com.example.findfind.controller.user;

import com.example.findfind.dao.CommentDAO;
import com.example.findfind.model.Comment;
import com.example.findfind.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/comment/*")
public class CommentServlet extends HttpServlet {

    private CommentDAO commentDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        commentDAO = new CommentDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            String pathInfo = request.getPathInfo();
            String action = pathInfo != null ? pathInfo.substring(1) : "";

            switch (action) {
                case "add":
                    addComment(request, response, out);
                    break;
                case "delete":
                    deleteComment(request, response, out);
                    break;
                default:
                    out.write("{\"success\": false, \"message\": \"无效的操作\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"系统错误\"}");
        }
    }

    private void addComment(HttpServletRequest request, HttpServletResponse response, PrintWriter out) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.write("{\"success\": false, \"message\": \"请先登录\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        String content = request.getParameter("content");
        String itemIdStr = request.getParameter("itemId");
        String parentIdStr = request.getParameter("parentId");

        if (content == null || content.trim().isEmpty()) {
            out.write("{\"success\": false, \"message\": \"评论内容不能为空\"}");
            return;
        }

        if (itemIdStr == null || itemIdStr.trim().isEmpty()) {
            out.write("{\"success\": false, \"message\": \"物品ID不能为空\"}");
            return;
        }

        try {
            Comment comment = new Comment();
            comment.setItemId(Integer.parseInt(itemIdStr));
            comment.setUserId(user.getUserId());
            comment.setContent(content.trim());
            comment.setUsername(user.getUsername());
            comment.setUserAvatar(user.getAvatar() != null ? user.getAvatar() : "");

            if (parentIdStr != null && !parentIdStr.trim().isEmpty()) {
                comment.setParentId(Integer.parseInt(parentIdStr));
            }

            // 现在返回的是int
            int commentId = commentDAO.addComment(comment);

            if (commentId > 0) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
                String createTime = sdf.format(new Date());

                String jsonResponse = String.format(
                        "{\"success\": true, \"comment\": {" +
                                "\"commentId\": %d," +
                                "\"username\": \"%s\"," +
                                "\"userAvatar\": \"%s\"," +
                                "\"content\": \"%s\"," +
                                "\"createTime\": \"%s\"" +
                                "}}",
                        commentId, // 使用数据库生成的ID
                        escapeJson(user.getUsername()),
                        escapeJson(user.getAvatar() != null ? user.getAvatar() : ""),
                        escapeJson(content.trim()),
                        createTime
                );
                out.write(jsonResponse);
            } else {
                out.write("{\"success\": false, \"message\": \"评论发表失败\"}");
            }
        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"参数格式错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.write("{\"success\": false, \"message\": \"系统错误\"}");
        }
    }

    private void deleteComment(HttpServletRequest request, HttpServletResponse response, PrintWriter out) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.write("{\"success\": false, \"message\": \"请先登录\"}");
            return;
        }

        User user = (User) session.getAttribute("user");
        String commentIdStr = request.getParameter("commentId");

        if (commentIdStr == null || commentIdStr.trim().isEmpty()) {
            out.write("{\"success\": false, \"message\": \"评论ID不能为空\"}");
            return;
        }

        try {
            int commentId = Integer.parseInt(commentIdStr);

            // 检查评论是否存在且用户是否有权限删除
            Comment comment = commentDAO.getCommentById(commentId);
            if (comment == null) {
                out.write("{\"success\": false, \"message\": \"评论不存在\"}");
                return;
            }

            // 只有评论作者或管理员可以删除
            if (comment.getUserId() != user.getUserId() && !"admin".equals(user.getRole())) {
                out.write("{\"success\": false, \"message\": \"没有权限删除此评论\"}");
                return;
            }

            boolean success = commentDAO.deleteComment(commentId);

            if (success) {
                out.write("{\"success\": true, \"message\": \"评论删除成功\"}");
            } else {
                out.write("{\"success\": false, \"message\": \"评论删除失败\"}");
            }
        } catch (NumberFormatException e) {
            out.write("{\"success\": false, \"message\": \"参数格式错误\"}");
        }
    }

    // JSON转义方法
    private String escapeJson(String input) {
        if (input == null) return "";

        StringBuilder escaped = new StringBuilder();
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '\"':
                    escaped.append("\\\"");
                    break;
                case '\\':
                    escaped.append("\\\\");
                    break;
                case '\b':
                    escaped.append("\\b");
                    break;
                case '\f':
                    escaped.append("\\f");
                    break;
                case '\n':
                    escaped.append("\\n");
                    break;
                case '\r':
                    escaped.append("\\r");
                    break;
                case '\t':
                    escaped.append("\\t");
                    break;
                case '/':
                    escaped.append("\\/");  // 可选，JSON中允许不转义/
                    break;
                default:
                    // 对于其他控制字符，进行Unicode转义
                    if (c < 0x20) {
                        escaped.append(String.format("\\u%04x", (int) c));
                    } else {
                        escaped.append(c);
                    }
            }
        }
        return escaped.toString();
    }
}