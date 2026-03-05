package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;
import com.example.findfind.util.LogUtil;  // 添加日志工具类导入

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/item/publish")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 1, // 1MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class PublishItemServlet extends HttpServlet {

    private ItemDAO itemDAO = new ItemDAO();

    // 图片上传目录
    private static final String UPLOAD_DIRECTORY = "uploads";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 记录访问发布页面
        LogUtil.logUserAction(request, "访问发布物品页面", "物品管理", "用户访问物品发布页面");

        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            // 未登录，跳转到登录页面
            request.setAttribute("error", "请先登录后再发布物品");
            request.getRequestDispatcher("/login").forward(request, response);
            return;
        }

        // 转发到发布页面
        request.getRequestDispatcher("/jsp/item/publish.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 设置编码
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            // 记录未登录用户尝试发布物品
            LogUtil.logError(request, "未登录用户尝试发布物品", "物品管理", "用户未登录，无法发布物品");

            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userId = user.getUserId();
        String username = user.getUsername();

        try {
            // 获取表单参数
            String title = request.getParameter("title");
            String type = request.getParameter("type");
            String category = request.getParameter("category");
            String location = request.getParameter("location");
            String lostDateStr = request.getParameter("lost_date");
            String foundDateStr = request.getParameter("found_date");
            String description = request.getParameter("description");

            // 验证必填字段
            if (title == null || title.trim().isEmpty() ||
                    location == null || location.trim().isEmpty()) {
                // 记录发布失败：必填字段为空
                LogUtil.logError(request, "发布物品失败", "物品管理",
                        "用户 " + username + " 发布物品时必填字段为空，标题: " +
                                (title == null ? "null" : title) +
                                ", 地点: " + (location == null ? "null" : location));

                request.setAttribute("error", "标题和地点是必填项");
                request.getRequestDispatcher("/jsp/item/publish.jsp").forward(request, response);
                return;
            }

            // 处理日期
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date lostDate = null;
            Date foundDate = null;

            if (lostDateStr != null && !lostDateStr.isEmpty()) {
                try {
                    lostDate = sdf.parse(lostDateStr);
                } catch (ParseException e) {
                    e.printStackTrace();
                    // 记录日期解析错误
                    LogUtil.logError(request, "发布物品失败", "物品管理",
                            "用户 " + username + " 发布物品时日期格式错误: " + lostDateStr);
                }
            }

            if (foundDateStr != null && !foundDateStr.isEmpty()) {
                try {
                    foundDate = sdf.parse(foundDateStr);
                } catch (ParseException e) {
                    e.printStackTrace();
                    // 记录日期解析错误
                    LogUtil.logError(request, "发布物品失败", "物品管理",
                            "用户 " + username + " 发布物品时日期格式错误: " + foundDateStr);
                }
            }

            // 处理图片上传
            String imageUrl = null;
            Part filePart = request.getPart("image");

            if (filePart != null && filePart.getSize() > 0) {
                // 获取上传目录的真实路径
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }

                // 生成唯一的文件名
                String fileName = System.currentTimeMillis() + "_" + getFileName(filePart);
                String filePath = uploadPath + File.separator + fileName;

                // 保存文件
                filePart.write(filePath);

                // 保存相对路径到数据库
                imageUrl = UPLOAD_DIRECTORY + "/" + fileName;

                // 记录图片上传成功
                LogUtil.logUserAction(request, "上传物品图片", "物品管理",
                        "用户 " + username + " 上传了物品图片: " + fileName);
            }

            // 创建物品对象
            Item item = new Item();
            item.setUserId(userId);
            item.setTitle(title);
            item.setType(type);
            item.setCategory(category);
            item.setLocation(location);
            item.setLostDate(lostDate);
            item.setFoundDate(foundDate);
            item.setDescription(description);
            item.setImageUrl(imageUrl);

            // 保存到数据库
            boolean success = itemDAO.addItem(item);

            if (success) {
                // 获取插入后生成的物品ID
                // 注意：需要在 ItemDAO 的 addItem 方法中设置返回的 ID
                // 如果您的 ItemDAO 的 addItem 方法返回生成的 ID，可以这样获取：
                // int itemId = itemDAO.getLastInsertId();  // 假设有这样的方法

                // 或者，如果 item 对象在 addItem 方法中被设置了 ID
                int itemId = item.getItemId();

                if (itemId > 0) {
                    // 记录发布成功日志
                    LogUtil.logItemAction(request, "发布物品", itemId, title, "成功发布新物品");
                    LogUtil.logUserAction(request, "发布物品成功", "物品管理",
                            "用户 " + username + " 发布了新物品: " + title + " (ID: " + itemId + ")");

                    request.getSession().setAttribute("message", "物品发布成功！");
                    // 发布成功，跳转到物品详情页或列表页
                    response.sendRedirect(request.getContextPath() + "/item/detail?id=" + itemId);
                } else {
                    // 如果无法获取 itemId，记录警告但仍继续
                    LogUtil.logUserAction(request, "发布物品成功（但未获取ID）", "物品管理",
                            "用户 " + username + " 发布了新物品: " + title);

                    request.getSession().setAttribute("message", "物品发布成功！");
                    response.sendRedirect(request.getContextPath() + "/item/list");
                }
            } else {
                // 记录发布失败日志
                String errorMessage = "数据库插入失败，未知原因";
                LogUtil.logError(request, "发布物品失败", "物品管理",
                        "发布物品时发生错误: " + errorMessage + ", 用户ID: " + userId + ", 用户名: " + username);
                LogUtil.logUserAction(request, "发布物品失败", "物品管理",
                        "用户 " + username + " 发布物品失败: " + title);

                request.setAttribute("error", "发布失败，请稍后重试");
                request.getRequestDispatcher("/jsp/item/publish.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // 记录系统异常
            LogUtil.logError(request, "发布物品异常", "物品管理",
                    "发布物品时发生异常: " + e.getMessage() + ", 用户ID: " + userId + ", 用户名: " + username);

            request.setAttribute("error", "系统错误：" + e.getMessage());
            request.getRequestDispatcher("/jsp/item/publish.jsp").forward(request, response);
        }
    }

    // 获取文件名
    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp != null) {
            String[] tokens = contentDisp.split(";");
            for (String token : tokens) {
                if (token.trim().startsWith("filename")) {
                    String fileName = token.substring(token.indexOf("=") + 2, token.length() - 1);
                    // 提取文件名（去掉路径）
                    if (fileName.contains("\\")) {
                        fileName = fileName.substring(fileName.lastIndexOf("\\") + 1);
                    } else if (fileName.contains("/")) {
                        fileName = fileName.substring(fileName.lastIndexOf("/") + 1);
                    }
                    return fileName;
                }
            }
        }
        return "";
    }
}