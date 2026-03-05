package com.example.findfind.controller.admin;

import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.User;
import com.example.findfind.util.LogUtil;  // 添加日志工具类导入

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 检查是否是管理员
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            // 记录非法访问尝试
            LogUtil.logError(request, "非法访问管理员用户管理页面", "用户管理",
                    "非管理员用户尝试访问用户管理页面");
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try {
            String action = request.getParameter("action");

            if ("edit".equals(action)) {
                // 编辑用户页面
                handleEditUser(request, response);
            } else if ("disable".equals(action)) {
                // 禁用用户
                handleDisableUser(request, response, currentUser);
            } else if ("enable".equals(action)) {
                // 启用用户
                handleEnableUser(request, response, currentUser);
            } else {
                // 默认：显示用户列表
                handleUserList(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // 记录系统错误
            LogUtil.logError(request, "管理员用户管理页面异常", "用户管理",
                    "系统错误: " + e.getMessage());

            // 使用URL编码处理中文错误信息
            String errorMsg = URLEncoder.encode("系统错误：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
        }
    }

    private void handleUserList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // 记录管理员访问用户列表
            HttpSession session = request.getSession();
            String adminUsername = (String) session.getAttribute("username");
            LogUtil.logAdminAction(request, "查看用户列表",
                    "管理员 " + adminUsername + " 查看了用户列表");

            // 获取搜索参数
            String searchKeyword = request.getParameter("search");
            String roleFilter = request.getParameter("role");
            String statusFilter = request.getParameter("status");

            // 如果有搜索条件，记录搜索日志
            if ((searchKeyword != null && !searchKeyword.trim().isEmpty()) ||
                    (roleFilter != null && !roleFilter.trim().isEmpty()) ||
                    (statusFilter != null && !statusFilter.trim().isEmpty())) {

                LogUtil.logAdminAction(request, "搜索用户",
                        "搜索关键词: " + (searchKeyword != null ? searchKeyword : "无") +
                                ", 角色过滤: " + (roleFilter != null ? roleFilter : "无") +
                                ", 状态过滤: " + (statusFilter != null ? statusFilter : "无"));
            }

            // 分页参数
            int page = 1;
            int pageSize = 10;
            try {
                String pageParam = request.getParameter("page");
                if (pageParam != null && !pageParam.trim().isEmpty()) {
                    page = Integer.parseInt(pageParam);
                }
            } catch (NumberFormatException e) {
                page = 1;
            }

            // 获取用户列表
            List<User> users = userDAO.getAllUsers(page, pageSize, searchKeyword, roleFilter, statusFilter);
            int totalUsers = userDAO.getUserCount(searchKeyword, roleFilter, statusFilter);

            // 计算总页数
            int totalPages = (int) Math.ceil((double) totalUsers / pageSize);

            // 设置请求属性
            request.setAttribute("users", users);
            request.setAttribute("totalUsers", totalUsers);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("pageSize", pageSize);
            request.setAttribute("searchKeyword", searchKeyword);
            request.setAttribute("roleFilter", roleFilter);
            request.setAttribute("statusFilter", statusFilter);

            // 转发到用户列表页面
            request.getRequestDispatcher("/jsp/admin/user_list.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            // 记录获取用户列表失败的错误
            LogUtil.logError(request, "获取用户列表失败", "用户管理",
                    "数据库错误: " + e.getMessage());

            request.setAttribute("error", "获取用户列表失败: " + e.getMessage());
            request.getRequestDispatcher("/jsp/admin/user_list.jsp").forward(request, response);
        }
    }

    private void handleEditUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 编辑用户逻辑（稍后实现）
        // 记录访问编辑页面的日志
        String userIdParam = request.getParameter("id");
        if (userIdParam != null) {
            try {
                int userId = Integer.parseInt(userIdParam);
                HttpSession session = request.getSession();
                String adminUsername = (String) session.getAttribute("username");
                LogUtil.logAdminAction(request, "访问用户编辑页面",
                        "管理员 " + adminUsername + " 访问用户ID " + userId + " 的编辑页面");
            } catch (NumberFormatException e) {
                LogUtil.logError(request, "用户ID格式错误", "用户管理",
                        "编辑页面访问参数错误: " + userIdParam);
            }
        }
        request.getRequestDispatcher("/jsp/admin/user_edit.jsp").forward(request, response);
    }

    private void handleDisableUser(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                // 记录参数错误
                LogUtil.logError(request, "禁用用户失败", "用户管理",
                        "用户ID参数为空");

                String errorMsg = URLEncoder.encode("用户ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
                return;
            }

            int userId = Integer.parseInt(idParam);

            // 防止管理员禁用自己
            if (currentUser.getUserId() == userId) {
                // 记录管理员试图禁用自己的操作
                LogUtil.logError(request, "管理员试图禁用自己", "用户管理",
                        "管理员ID: " + currentUser.getUserId() + ", 用户名: " + currentUser.getUsername());

                String errorMsg = URLEncoder.encode("不能禁用自己", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
                return;
            }

            System.out.println("正在禁用用户ID: " + userId + ", 操作管理员ID: " + currentUser.getUserId());

            // 先检查用户是否存在
            User targetUser = userDAO.getUserById(userId);
            if (targetUser == null) {
                // 记录试图禁用不存在的用户
                LogUtil.logError(request, "禁用用户失败", "用户管理",
                        "试图禁用的用户ID " + userId + " 不存在");

                String errorMsg = URLEncoder.encode("用户不存在", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
                return;
            }

            // 如果已经是已封禁状态，直接返回
            if ("banned".equals(targetUser.getStatus())) {
                // 记录重复操作
                LogUtil.logAdminAction(request, "重复禁用用户",
                        "用户 " + targetUser.getUsername() + " (ID: " + userId + ") 已经是已封禁状态");

                String msg = URLEncoder.encode("用户已经是已封禁状态", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?msg=" + msg);
                return;
            }

            // 修改这里：将状态设为 "banned" 而不是 "inactive"
            boolean success = userDAO.updateUserStatus(userId, "banned");
            System.out.println("禁用用户结果: " + success);

            if (success) {
                // 记录成功禁用用户的日志
                LogUtil.logAdminAction(request, "禁用用户",
                        "管理员 " + currentUser.getUsername() +
                                " 禁用了用户 " + targetUser.getUsername() +
                                " (ID: " + userId + "), 原状态: " + targetUser.getStatus() +
                                ", 新状态: banned");

                String msg = URLEncoder.encode("用户已禁用", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?msg=" + msg);
            } else {
                // 记录禁用失败
                LogUtil.logError(request, "禁用用户失败", "用户管理",
                        "尝试禁用用户ID: " + userId + " 但数据库更新失败");

                String errorMsg = URLEncoder.encode("禁用失败，请稍后重试", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
            // 记录参数格式错误
            LogUtil.logError(request, "禁用用户参数错误", "用户管理",
                    "用户ID格式错误: " + request.getParameter("id"));

            String errorMsg = URLEncoder.encode("用户ID格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            // 记录禁用过程中的异常
            LogUtil.logError(request, "禁用用户异常", "用户管理",
                    "异常信息: " + e.getMessage());

            String errorMsg = URLEncoder.encode("禁用失败：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
        }
    }

    private void handleEnableUser(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        try {
            String idParam = request.getParameter("id");
            if (idParam == null || idParam.trim().isEmpty()) {
                // 记录参数错误
                LogUtil.logError(request, "启用用户失败", "用户管理",
                        "用户ID参数为空");

                String errorMsg = URLEncoder.encode("用户ID不能为空", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
                return;
            }

            int userId = Integer.parseInt(idParam);

            // 先检查用户是否存在
            User targetUser = userDAO.getUserById(userId);
            if (targetUser == null) {
                // 记录试图启用不存在的用户
                LogUtil.logError(request, "启用用户失败", "用户管理",
                        "试图启用的用户ID " + userId + " 不存在");

                String errorMsg = URLEncoder.encode("用户不存在", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
                return;
            }

            // 如果已经是活跃状态，直接返回
            if ("active".equals(targetUser.getStatus())) {
                // 记录重复操作
                LogUtil.logAdminAction(request, "重复启用用户",
                        "用户 " + targetUser.getUsername() + " (ID: " + userId + ") 已经是活跃状态");

                String msg = URLEncoder.encode("用户已经是活跃状态", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?msg=" + msg);
                return;
            }

            boolean success = userDAO.updateUserStatus(userId, "active");

            if (success) {
                // 记录成功启用用户的日志
                LogUtil.logAdminAction(request, "启用用户",
                        "管理员 " + currentUser.getUsername() +
                                " 启用了用户 " + targetUser.getUsername() +
                                " (ID: " + userId + "), 原状态: " + targetUser.getStatus() +
                                ", 新状态: active");

                String msg = URLEncoder.encode("用户已启用", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?msg=" + msg);
            } else {
                // 记录启用失败
                LogUtil.logError(request, "启用用户失败", "用户管理",
                        "尝试启用用户ID: " + userId + " 但数据库更新失败");

                String errorMsg = URLEncoder.encode("启用失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
            }
        } catch (NumberFormatException e) {
            // 记录参数格式错误
            LogUtil.logError(request, "启用用户参数错误", "用户管理",
                    "用户ID格式错误: " + request.getParameter("id"));

            String errorMsg = URLEncoder.encode("参数错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
        } catch (Exception e) {
            e.printStackTrace();
            // 记录启用过程中的异常
            LogUtil.logError(request, "启用用户异常", "用户管理",
                    "异常信息: " + e.getMessage());

            String errorMsg = URLEncoder.encode("启用失败：" + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMsg);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}