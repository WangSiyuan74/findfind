package com.example.findfind.controller.user;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.io.File;

@WebServlet(name = "UserUpdateServlet", urlPatterns = {"/user/update"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 1024 * 1024 * 5,   // 5MB
        maxRequestSize = 1024 * 1024 * 10 // 10MB
)
public class UserUpdateServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        PrintWriter out = response.getWriter();

        if (currentUser == null) {
            out.print("{\"success\": false, \"message\": \"用户未登录\"}");
            return;
        }

        String action = request.getParameter("action");

        if ("profile".equals(action)) {
            // 更新个人信息
            updateProfile(request, response, currentUser, out);
        } else if ("password".equals(action)) {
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

        // 验证邮箱是否已被其他用户使用
        User existingUser = userDAO.findByEmail(email);
        if (existingUser != null && existingUser.getUserId() != currentUser.getUserId()) {
            out.print("{\"success\": false, \"message\": \"该邮箱已被其他用户使用\"}");
            return;
        }

        // 处理头像上传
        String avatarFileName = currentUser.getAvatar(); // 默认使用当前头像
        Part filePart = request.getPart("avatar");
        if (filePart != null && filePart.getSize() > 0) {
            System.out.println("收到头像文件: " + filePart.getSubmittedFileName() +
                    ", 大小: " + filePart.getSize() + " bytes");

            // 验证文件类型
            String contentType = filePart.getContentType();
            System.out.println("文件类型: " + contentType);

            // ... 处理文件保存 ...

            // 保存新文件
            String fileName = System.currentTimeMillis() + "_" + currentUser.getUserId() +
                    getFileExtension(filePart.getSubmittedFileName());
            System.out.println("生成文件名: " + fileName);

            // 保存路径
            String uploadPath = getServletContext().getRealPath("/uploads/avatars");
            System.out.println("保存路径: " + uploadPath);

            // 确保目录存在
            java.io.File uploadDir = new java.io.File(uploadPath);
            if (!uploadDir.exists()) {
                System.out.println("创建目录: " + uploadPath);
                uploadDir.mkdirs();
            }

            // 保存文件
            System.out.println("=== 文件上传调试信息 ===");
            System.out.println("文件名: " + fileName);
            System.out.println("上传路径: " + uploadPath);
            System.out.println("完整保存路径: " + (uploadPath + java.io.File.separator + fileName));
            filePart.write(uploadPath + java.io.File.separator + fileName);
            avatarFileName = fileName;

            System.out.println("头像文件已保存: " + fileName);
            // 保存后检查文件是否存在
            File savedFile = new File(uploadPath + java.io.File.separator + fileName);
            System.out.println("文件是否保存成功: " + savedFile.exists());
            System.out.println("文件大小: " + savedFile.length() + " bytes");
        }

        // 更新数据库
        System.out.println("更新数据库头像字段为: " + avatarFileName);
        boolean avatarUpdated = userDAO.updateUserAvatar(currentUser.getUserId(), avatarFileName);

        if (avatarUpdated) {
            System.out.println("数据库更新成功");
        } else {
            System.out.println("数据库更新失败");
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

        // 密码强度验证
        boolean hasLetter = newPassword.matches(".*[a-zA-Z].*");
        boolean hasNumber = newPassword.matches(".*\\d.*");

        if (!hasLetter || !hasNumber) {
            out.print("{\"success\": false, \"message\": \"密码应包含字母和数字\"}");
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
}