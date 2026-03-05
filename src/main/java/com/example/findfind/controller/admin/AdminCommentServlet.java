package com.example.findfind.controller.admin;

import com.example.findfind.dao.CommentDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import com.example.findfind.model.Comment;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.io.PrintWriter;



@WebServlet("/admin/comments")
public class AdminCommentServlet extends HttpServlet {

    private CommentDAO commentDAO = new CommentDAO();
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 设置字符编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        User user = (User) session.getAttribute("user");
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            deleteComment(request, response);
        } else if ("view".equals(action)) {
            viewComment(request, response);
        } else {
            listComments(request, response);
        }
    }

    private void listComments(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 获取查询参数
        String keyword = request.getParameter("keyword");
        String orderBy = request.getParameter("orderBy") != null ? request.getParameter("orderBy") : "newest";

        // 获取评论列表
        List<Comment> commentList = commentDAO.getAllComments(keyword, orderBy);

        // 获取评论统计
        Map<String, Object> stats = commentDAO.getCommentStats();

        // 设置请求属性
        request.setAttribute("commentList", commentList);
        request.setAttribute("keyword", keyword);
        request.setAttribute("orderBy", orderBy);
        request.setAttribute("stats", stats);

        // 转发到评论管理页面
        request.getRequestDispatcher("/jsp/admin/comment_list.jsp").forward(request, response);
    }

    private void viewComment(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int commentId = Integer.parseInt(request.getParameter("commentId"));
            Comment comment = commentDAO.getCommentById(commentId);

            if (comment != null) {
                // 构建JSON响应
                String json = String.format("{\"success\": true, \"data\": {" +
                                "\"commentId\": %d, " +
                                "\"itemId\": %d, " +
                                "\"userId\": %d, " +
                                "\"parentId\": %d, " +
                                "\"content\": \"%s\", " +
                                "\"createTime\": \"%s\", " +
                                "\"username\": \"%s\", " +
                                "\"itemTitle\": \"%s\"" +
                                "}}",
                        comment.getCommentId(),
                        comment.getItemId(),
                        comment.getUserId(),
                        comment.getParentId(),
                        escapeJson(comment.getContent()),
                        comment.getCreateTime(),
                        escapeJson(comment.getUsername()),
                        escapeJson(comment.getItemTitle()));

                response.getWriter().write(json);
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"评论不存在\"}");
            }
        } catch (NumberFormatException e) {
            response.getWriter().write("{\"success\": false, \"message\": \"参数错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"服务器错误\"}");
        }
    }

    private void deleteComment(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            int commentId = Integer.parseInt(request.getParameter("commentId"));
            boolean success = commentDAO.deleteComment(commentId);

            String json = String.format("{\"success\": %s, \"message\": \"%s\"}",
                    success, success ? "删除成功" : "删除失败");
            out.print(json);

        } catch (NumberFormatException e) {
            out.print("{\"success\": false, \"message\": \"参数错误\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\": false, \"message\": \"服务器错误\"}");
        } finally {
            out.flush();
            out.close();
        }
    }

    // 辅助方法：转义JSON字符串中的特殊字符
    private String escapeJson(String str) {
        if (str == null) return "";
        return str.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}