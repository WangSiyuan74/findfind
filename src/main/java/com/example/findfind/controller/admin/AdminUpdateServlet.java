package com.example.findfind.controller.admin;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.io.File;

@WebServlet("/admin/update")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 1024 * 1024 * 5,   // 5MB
        maxRequestSize = 1024 * 1024 * 10 // 10MB
)
public class AdminUpdateServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        PrintWriter out = response.getWriter();

        // 检查是否是管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            out.print("{\"success\": false, \"message\": \"无权限操作\"}");
            return;
        }

        String action = request.getParameter("action");

        if ("updateProfile".equals(action)) {
            // 更新个人信息
            updateProfile(request, response, currentUser, out);
        } else if ("changePassword".equals(action)) {
            // 更新密码
            updatePassword(request, response, currentUser, out);
        } else {
            out.print("{\"success\": false, \"message\": \"无效的操作\"}");
        }
    }

    private void updateProfile(HttpServletRequest request, HttpServletResponse response,
                               User currentUser, PrintWriter out)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        // 验证邮箱格式
        if (email != null && !email.matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            out.print("{\"success\": false, \"message\": \"邮箱格式不正确\"}");
            return;
        }

        // 处理头像上传
        String avatarFileName = currentUser.getAvatar(); // 默认使用当前头像
        Part filePart = request.getPart("avatar");

        if (filePart != null && filePart.getSize() > 0) {
            System.out.println("管理员头像上传: " + filePart.getSubmittedFileName());

            // 验证文件类型
            String contentType = filePart.getContentType();
            if (!contentType.startsWith("image/")) {
                out.print("{\"success\": false, \"message\": \"只支持图片文件\"}");
                return;
            }

            // 保存新文件
            String fileName = "admin_" + System.currentTimeMillis() + "_" + currentUser.getUserId() +
                    getFileExtension(filePart.getSubmittedFileName());

            // 保存路径
            String uploadPath = getServletContext().getRealPath("/uploads/avatars");

            // 确保目录存在
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            // 保存文件
            filePart.write(uploadPath + File.separator + fileName);
            avatarFileName = fileName;

            // 更新数据库头像
            userDAO.updateUserAvatar(currentUser.getUserId(), avatarFileName);
        }

        // 更新用户基本信息（邮箱和电话）
        boolean profileUpdated = userDAO.updateUserProfile(currentUser.getUserId(), email, phone);

        if (profileUpdated) {
            // 更新session中的用户信息
            User updatedUser = userDAO.findById(currentUser.getUserId());
            request.getSession().setAttribute("user", updatedUser);

            out.print("{\"success\": true, \"message\": \"个人信息更新成功\", \"avatar\": \"" +
                    escapeJsonString(avatarFileName) + "\"}");
        } else {
            out.print("{\"success\": false, \"message\": \"个人信息更新失败\"}");
        }
    }

    private void updatePassword(HttpServletRequest request, HttpServletResponse response,
                                User currentUser, PrintWriter out)
            throws ServletException, IOException {

        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        // 验证参数
        if (currentPassword == null || newPassword == null || confirmPassword == null) {
            out.print("{\"success\": false, \"message\": \"请填写所有密码字段\"}");
            return;
        }

        // 验证当前密码：使用BCrypt验证
        User dbUser = userDAO.findById(currentUser.getUserId());
        if (dbUser == null) {
            out.print("{\"success\": false, \"message\": \"用户不存在\"}");
            return;
        }

        // 使用BCrypt验证当前密码
        if (!BCrypt.checkpw(currentPassword, dbUser.getPassword())) {
            out.print("{\"success\": false, \"message\": \"当前密码不正确\"}");
            return;
        }

        // 验证新密码
        if (!newPassword.equals(confirmPassword)) {
            out.print("{\"success\": false, \"message\": \"两次输入的新密码不一致\"}");
            return;
        }

        if (newPassword.length() < 6) {
            out.print("{\"success\": false, \"message\": \"新密码长度不能少于6位\"}");
            return;
        }

        // 更新密码
        boolean success = userDAO.updatePassword(currentUser.getUserId(), newPassword);

        if (success) {
            out.print("{\"success\": true, \"message\": \"密码修改成功\"}");
        } else {
            out.print("{\"success\": false, \"message\": \"密码修改失败\"}");
        }
    }

    private String getFileExtension(String fileName) {
        int dotIndex = fileName.lastIndexOf(".");
        return dotIndex == -1 ? "" : fileName.substring(dotIndex);
    }

    private String escapeJsonString(String input) {
        if (input == null) return "";
        return input.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 重定向到个人中心页面
        response.sendRedirect(request.getContextPath() + "/admin/profile");
    }
}