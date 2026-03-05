package com.example.findfind.controller.user;

import com.example.findfind.dao.ItemDAO;
import com.example.findfind.dao.UserDAO;
import com.example.findfind.model.Item;
import com.example.findfind.model.User;
import com.example.findfind.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.List;

@WebServlet({"/", "/home"})
public class HomeServlet extends HttpServlet {

    private ItemDAO itemDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        itemDAO = new ItemDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        try {
            // 1. 获取热门物品（按浏览量排序）- 需要修改获取方法
            List<Item> hotItems = itemDAO.getHotItems(8);

            // 2. 获取最新物品
            List<Item> latestItems = itemDAO.getLatestItems(6);

            // 3. 获取统计数据 - 修改SQL语句
            int userCount = getTotalUserCount();
            int itemCount = getTotalItemCount();
            int foundCount = getFoundItemCount();
            int lostCount = getLostItemCount();

            // 4. 获取数据库连接状态
            boolean dbConnected = testDatabaseConnection();

            // 设置请求属性
            request.setAttribute("user", user);
            request.setAttribute("hotItems", hotItems);
            request.setAttribute("latestItems", latestItems);
            request.setAttribute("userCount", userCount);
            request.setAttribute("itemCount", itemCount);
            request.setAttribute("foundCount", foundCount);
            request.setAttribute("lostCount", lostCount);
            request.setAttribute("dbConnected", dbConnected);

            // 如果有用户登录，获取用户统计数据
            if (user != null) {
                int userLostCount = itemDAO.getItemCountByUserAndType(user.getUserId(), "lost");
                int userFoundCount = itemDAO.getItemCountByUserAndType(user.getUserId(), "found");
                int userPendingCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "pending");
                // 修改：completedCount 改为 foundItemCount
                int userFoundItemCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "found");
                // 添加寻找中统计
                int userSearchingCount = itemDAO.getItemCountByUserAndStatus(user.getUserId(), "searching");

                request.setAttribute("userLostCount", userLostCount);
                request.setAttribute("userFoundCount", userFoundCount);
                request.setAttribute("userPendingCount", userPendingCount);
                request.setAttribute("userFoundItemCount", userFoundItemCount);  // 修改这里
                request.setAttribute("userSearchingCount", userSearchingCount);  // 添加这个
            }

            // 根据用户状态决定转发到哪个页面
            if (user != null) {
                // 已登录用户，转到 home.jsp（已登录首页）
                request.getRequestDispatcher("/jsp/home.jsp").forward(request, response);
            } else {
                // 未登录用户，转到 index.jsp（未登录首页）
                request.getRequestDispatcher("/jsp/index.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // 发生错误时，显示未登录首页
            request.getRequestDispatcher("/jsp/index.jsp").forward(request, response);
        }
    }

    // 修改统计方法，删除 completed 状态的排除
    private int getTotalUserCount() {
        String sql = "SELECT COUNT(*) FROM users WHERE status = 'active'";
        return getCountFromDatabase(sql);
    }

    private int getTotalItemCount() {
        // 修改：不再排除 completed 状态
        String sql = "SELECT COUNT(*) FROM items";  // 修改这里
        return getCountFromDatabase(sql);
    }

    private int getFoundItemCount() {
        // 修改：不再排除 completed 状态
        String sql = "SELECT COUNT(*) FROM items WHERE type = 'found'";  // 修改这里
        return getCountFromDatabase(sql);
    }

    private int getLostItemCount() {
        // 修改：不再排除 completed 状态
        String sql = "SELECT COUNT(*) FROM items WHERE type = 'lost'";  // 修改这里
        return getCountFromDatabase(sql);
    }

    private int getCountFromDatabase(String sql) {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, stmt, rs);
        }
        return 0;
    }

    private boolean testDatabaseConnection() {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            return conn != null && !conn.isClosed();
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, null, null);
        }
    }
}