package com.example.findfind.controller.item;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.model.User;
import org.json.JSONObject;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.UUID;

@WebServlet("/item/updateImage")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,      // 1MB
        maxFileSize = 1024 * 1024 * 5,       // 5MB
        maxRequestSize = 1024 * 1024 * 10    // 10MB
)
public class ItemImageUpdateServlet extends HttpServlet {

    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();
        JSONObject jsonResponse = new JSONObject();

        try {
            // 检查用户是否登录
            User currentUser = (User) request.getSession().getAttribute("user");
            if (currentUser == null) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "请先登录");
                out.print(jsonResponse.toString());
                return;
            }

            // 获取物品ID
            String itemIdStr = request.getParameter("itemId");
            if (itemIdStr == null || itemIdStr.trim().isEmpty()) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "物品ID不能为空");
                out.print(jsonResponse.toString());
                return;
            }

            int itemId = Integer.parseInt(itemIdStr);

            // 检查用户是否有权限修改此物品
            // 可以添加逻辑验证当前用户是否是物品的发布者

            // 处理图片上传
            Part filePart = request.getPart("itemImage");
            if (filePart == null || filePart.getSize() == 0) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "请选择图片文件");
                out.print(jsonResponse.toString());
                return;
            }

            // 验证文件类型
            String contentType = filePart.getContentType();
            if (contentType == null || !contentType.startsWith("image/")) {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "只能上传图片文件");
                out.print(jsonResponse.toString());
                return;
            }

            // 验证文件大小
            long fileSize = filePart.getSize();
            if (fileSize > 5 * 1024 * 1024) { // 5MB
                jsonResponse.put("success", false);
                jsonResponse.put("message", "图片大小不能超过5MB");
                out.print(jsonResponse.toString());
                return;
            }

            // 生成唯一文件名
            String originalFileName = filePart.getSubmittedFileName();
            String fileExtension = "";
            if (originalFileName != null && originalFileName.contains(".")) {
                fileExtension = originalFileName.substring(originalFileName.lastIndexOf("."));
            }

            String newFileName = UUID.randomUUID().toString() + fileExtension;

            // 按日期创建目录
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyyMM");
            String datePath = dateFormat.format(new Date());

            // 保存路径
            String uploadPath = getServletContext().getRealPath("/uploads/items/" + datePath);
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            // 保存文件
            String filePath = uploadPath + File.separator + newFileName;
            filePart.write(filePath);

            // 相对路径（用于数据库存储）
            String relativePath = "uploads/items/" + datePath + "/" + newFileName;

            // 更新数据库
            boolean success = itemDAO.updateItemImage(itemId, currentUser.getUserId(), relativePath);

            if (success) {
                jsonResponse.put("success", true);
                jsonResponse.put("message", "图片更新成功");
                jsonResponse.put("imageUrl", relativePath);
            } else {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "图片更新失败，请稍后重试");
            }

        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.put("success", false);
            jsonResponse.put("message", "服务器错误：" + e.getMessage());
        }

        out.print(jsonResponse.toString());
    }
}