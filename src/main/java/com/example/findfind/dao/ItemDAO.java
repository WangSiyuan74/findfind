package com.example.findfind.dao;

import com.example.findfind.model.Item;
import com.example.findfind.util.DBUtil;
import java.util.Map;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;

public class ItemDAO {

    // 添加新物品
    public boolean addItem(Item item) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO items (userId, title, type, category, location, " +
                    "lostDate, foundDate, description, imageUrl, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setInt(1, item.getUserId());
            pstmt.setString(2, item.getTitle());
            pstmt.setString(3, item.getType());
            pstmt.setString(4, item.getCategory());
            pstmt.setString(5, item.getLocation());

            // 根据类型设置不同的日期
            if ("lost".equals(item.getType())) {
                pstmt.setDate(6, item.getLostDate() != null ? new Date(item.getLostDate().getTime()) : null);
                pstmt.setDate(7, null); // foundDate 为 null
            } else {
                pstmt.setDate(6, null); // lostDate 为 null
                pstmt.setDate(7, item.getFoundDate() != null ? new Date(item.getFoundDate().getTime()) : null);
            }

            pstmt.setString(8, item.getDescription());
            pstmt.setString(9, item.getImageUrl());

            // 修复：根据类型设置不同的默认状态
            String status = item.getStatus();
            if (status == null || status.trim().isEmpty()) {
                // 如果是丢失物品，默认状态为 "searching"（寻找中）
                // 如果是捡到物品，默认状态为 "pending"（待认领）
                if ("lost".equals(item.getType())) {
                    status = "searching";
                } else {
                    status = "pending";
                }
            }
            pstmt.setString(10, status);

            int affectedRows = pstmt.executeUpdate();

            if (affectedRows > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    item.setItemId(generatedKeys.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    // 根据ID获取物品
    public Item getItemById(int itemId) {
        Item item = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT i.*, u.username, u.avatar " +
                    "FROM items i " +
                    "LEFT JOIN users u ON i.userId = u.userId " +
                    "WHERE i.itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                item = resultSetToItem(rs);
                item.setUsername(rs.getString("username"));
                item.setUserAvatar(rs.getString("avatar"));

                // 增加浏览次数
                increaseViewCount(itemId);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return item;
    }

    // 根据条件获取物品列表
    public List<Item> getItemsByCondition(String type, String category, String keyword,
                                          String location, String status, String orderBy) {
        List<Item> itemList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT i.*, u.username, u.avatar ");
            sql.append("FROM items i ");
            sql.append("LEFT JOIN users u ON i.userId = u.userId ");
            sql.append("WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            if (type != null && !type.isEmpty()) {
                sql.append("AND i.type = ? ");
                params.add(type);
            }

            if (category != null && !category.isEmpty()) {
                sql.append("AND i.category = ? ");
                params.add(category);
            }

            if (keyword != null && !keyword.isEmpty()) {
                sql.append("AND (i.title LIKE ? OR i.description LIKE ?) ");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (location != null && !location.isEmpty()) {
                sql.append("AND i.location LIKE ? ");
                params.add("%" + location + "%");
            }

            if (status != null && !status.isEmpty()) {
                sql.append("AND i.status = ? ");
                params.add(status);
            }

            // 排序
            sql.append("ORDER BY ");
            if (orderBy != null && !orderBy.isEmpty()) {
                if ("newest".equals(orderBy)) {
                    sql.append("i.createTime DESC");
                } else if ("oldest".equals(orderBy)) {
                    sql.append("i.createTime ASC");
                } else if ("views".equals(orderBy)) {
                    sql.append("i.viewCount DESC");
                } else {
                    sql.append("i.createTime DESC");
                }
            } else {
                sql.append("i.createTime DESC");
            }

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Item item = resultSetToItem(rs);
                item.setUsername(rs.getString("username"));
                item.setUserAvatar(rs.getString("avatar"));
                itemList.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return itemList;
    }

    // 获取用户发布的物品
    public List<Item> getItemsByUser(int userId) {
        List<Item> itemList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT i.*, u.username, u.avatar " +
                    "FROM items i " +
                    "LEFT JOIN users u ON i.userId = u.userId " +
                    "WHERE i.userId = ? " +
                    "ORDER BY i.createTime DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Item item = resultSetToItem(rs);
                item.setUsername(rs.getString("username"));
                item.setUserAvatar(rs.getString("avatar"));
                itemList.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return itemList;
    }

    // 更新物品信息
    public boolean updateItem(Item item) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET title=?, type=?, category=?, location=?, " +
                    "lostDate=?, foundDate=?, description=?, imageUrl=?, status=? " +
                    "WHERE itemId=? AND userId=?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, item.getTitle());
            pstmt.setString(2, item.getType());
            pstmt.setString(3, item.getCategory());
            pstmt.setString(4, item.getLocation());
            pstmt.setDate(5, item.getLostDate() != null ? new Date(item.getLostDate().getTime()) : null);
            pstmt.setDate(6, item.getFoundDate() != null ? new Date(item.getFoundDate().getTime()) : null);
            pstmt.setString(7, item.getDescription());
            pstmt.setString(8, item.getImageUrl());
            pstmt.setString(9, item.getStatus());
            pstmt.setInt(10, item.getItemId());
            pstmt.setInt(11, item.getUserId());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    // 更新物品状态 - 修复方法名
    public boolean updateItemStatus(int itemId, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET status = ?, updateTime = CURRENT_TIMESTAMP WHERE itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, status);
            pstmt.setInt(2, itemId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    // 删除物品
    public boolean deleteItem(int itemId, int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM items WHERE itemId=? AND userId=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            pstmt.setInt(2, userId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    // 增加浏览次数
    public boolean increaseViewCount(int itemId) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET viewCount = viewCount + 1 WHERE itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    // 统计物品数量
    public int getItemCount(String type, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM items WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            if (type != null && !type.isEmpty()) {
                sql.append("AND type = ? ");
                params.add(type);
            }

            if (status != null && !status.isEmpty()) {
                sql.append("AND status = ? ");
                params.add(status);
            }

            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return count;
    }

    // 获取丢失物品数量
    public static int getLostCount() {
        return getItemCountStatic("lost", null);
    }

    // 获取捡到物品数量
    public static int getFoundCount() {
        return getItemCountStatic("found", null);
    }

    // 获取待认领物品数量
    public static int getPendingCount() {
        return getItemCountStatic(null, "pending");
    }

    // 获取寻找中物品数量
    public static int getSearchingCount() { return getItemCountStatic(null, "searching");
    }

    // 获取已找回物品数量
    public static int getFoundItemCount() { return getItemCountStatic(null, "found");
    }


    // 静态方法获取物品数量
    private static int getItemCountStatic(String type, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM items WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            if (type != null && !type.isEmpty()) {
                sql.append("AND type = ? ");
                params.add(type);
            }

            if (status != null && !status.isEmpty()) {
                sql.append("AND status = ? ");
                params.add(status);
            }

            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return count;
    }

    // 将ResultSet转换为Item对象
    private Item resultSetToItem(ResultSet rs) throws SQLException {
        Item item = new Item();
        item.setItemId(rs.getInt("itemId"));
        item.setTitle(rs.getString("title"));
        item.setDescription(rs.getString("description"));
        item.setCategory(rs.getString("category"));
        item.setLocation(rs.getString("location"));
        item.setType(rs.getString("type"));
        item.setStatus(rs.getString("status"));
        item.setLostDate(rs.getDate("lostDate"));
        item.setFoundDate(rs.getDate("foundDate"));
        item.setCreateTime(rs.getTimestamp("createTime"));
        item.setViewCount(rs.getInt("viewCount"));
        item.setImageUrl(rs.getString("imageUrl"));
        item.setUserId(rs.getInt("userId"));

        // 安全读取关联用户信息（LEFT JOIN 可能为 NULL）
        String username = null;
        String avatar = null;

        try {
            username = rs.getString("username");
            avatar = rs.getString("avatar");
        } catch (SQLException e) {
            // 如果字段不存在（开发阶段），记录日志但不中断
            System.err.println("警告：ResultSet 中缺少 username 或 avatar 字段");
        }

        item.setUsername(username);

        // 统一处理头像路径
        if (avatar != null && !avatar.trim().isEmpty()) {
            // 如果已经是 uploads/ 开头，直接使用（兼容旧数据）
            if (avatar.startsWith("uploads/") || avatar.startsWith("/uploads/")) {
                // 去掉开头的 /，确保格式统一为 uploads/...
                item.setUserAvatar(avatar.startsWith("/") ? avatar.substring(1) : avatar);
            } else {
                // 否则视为文件名，拼接标准路径
                item.setUserAvatar("uploads/avatars/" + avatar);
            }
        } else {
            // 无头像时使用默认
            item.setUserAvatar("uploads/avatars/1.png");
        }

        return item;
    }

    // 搜索物品（支持分页）
    public List<Item> searchItems(String keyword, String category, String location,
                                  String type, String status, int page, int pageSize) {
        List<Item> itemList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 构建基础查询
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT i.*, u.username, u.avatar ");
            sql.append("FROM items i ");
            sql.append("LEFT JOIN users u ON i.userId = u.userId ");
            sql.append("WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            // 添加搜索条件
            if (keyword != null && !keyword.isEmpty()) {
                sql.append("AND (i.title LIKE ? OR i.description LIKE ?) ");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (category != null && !category.isEmpty()) {
                sql.append("AND i.category = ? ");
                params.add(category);
            }

            if (location != null && !location.isEmpty()) {
                sql.append("AND i.location LIKE ? ");
                params.add("%" + location + "%");
            }

            if (type != null && !type.isEmpty()) {
                sql.append("AND i.type = ? ");
                params.add(type);
            }

            if (status != null && !status.isEmpty()) {
                sql.append("AND i.status = ? ");
                params.add(status);
            }

            // 排序
            sql.append("ORDER BY i.createTime DESC ");

            // 分页
            if (page > 0 && pageSize > 0) {
                int offset = (page - 1) * pageSize;
                sql.append("LIMIT ? OFFSET ?");
                params.add(pageSize);
                params.add(offset);
            }

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                Item item = resultSetToItem(rs);
                item.setUsername(rs.getString("username"));
                item.setUserAvatar(rs.getString("avatar"));
                itemList.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return itemList;
    }

    // 统计搜索结果数量
    public int countSearchResults(String keyword, String category, String location,
                                  String type, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            // 构建计数查询
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM items WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            // 添加搜索条件
            if (keyword != null && !keyword.isEmpty()) {
                sql.append("AND (title LIKE ? OR description LIKE ?) ");
                params.add("%" + keyword + "%");
                params.add("%" + keyword + "%");
            }

            if (category != null && !category.isEmpty()) {
                sql.append("AND category = ? ");
                params.add(category);
            }

            if (location != null && !location.isEmpty()) {
                sql.append("AND location LIKE ? ");
                params.add("%" + location + "%");
            }

            if (type != null && !type.isEmpty()) {
                sql.append("AND type = ? ");
                params.add(type);
            }

            if (status != null && !status.isEmpty()) {
                sql.append("AND status = ? ");
                params.add(status);
            }

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return count;
    }

    // 获取用户按类型统计的物品数量
    public int getItemCountByUserAndType(int userId, String type) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM items WHERE userId = ? AND type = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, type);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return 0;
    }

    // 如果需要，也可以添加按状态统计的方法
    public int getItemCountByUserAndStatus(int userId, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM items WHERE userId = ? AND status = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setString(2, status);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return 0;
    }

    // 获取用户物品总数
    public int getItemCountByUser(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM items WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }
    /**
     * 获取热门物品（按浏览次数排序）
     */
    public List<Item> getHotItems(int limit) {
        List<Item> items = new ArrayList<>();
        // 修改：使用正确的字段名和表名
        String sql = "SELECT i.*, u.username FROM items i " +
                "LEFT JOIN users u ON i.userId = u.userId " +
                "WHERE i.status IN ('pending', 'searching') " + // 只显示待认领和寻找中的物品
                "ORDER BY i.viewCount DESC, i.createTime DESC LIMIT ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Item item = extractItemFromResultSet(rs);
                items.add(item);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    /**
     * 获取最新物品
     */
    public List<Item> getLatestItems(int limit) {
        List<Item> items = new ArrayList<>();
        String sql = "SELECT i.*, u.username FROM items i " +
                "LEFT JOIN users u ON i.userId = u.userId " +
                "WHERE i.status IN ('pending', 'searching') " + // 只显示待认领和寻找中的物品
                "ORDER BY i.createTime DESC LIMIT ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, limit);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Item item = extractItemFromResultSet(rs);
                items.add(item);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return items;
    }

    /**
     * 从ResultSet中提取Item对象（根据实际表结构修改）
     */
    private Item extractItemFromResultSet(ResultSet rs) throws SQLException {
        Item item = new Item();
        item.setItemId(rs.getInt("itemId"));
        item.setUserId(rs.getInt("userId"));
        item.setTitle(rs.getString("title"));
        item.setType(rs.getString("type"));
        item.setCategory(rs.getString("category"));
        item.setLocation(rs.getString("location"));

        // 处理日期字段，可能为null
        Date lostDate = rs.getDate("lostDate");
        if (!rs.wasNull()) {
            item.setLostDate(lostDate);
        }

        Date foundDate = rs.getDate("foundDate");
        if (!rs.wasNull()) {
            item.setFoundDate(foundDate);
        }

        item.setDescription(rs.getString("description"));
        String imageUrl = rs.getString("imageUrl");
        item.setImageUrl(imageUrl);
        item.setStatus(rs.getString("status"));
        item.setViewCount(rs.getInt("viewCount"));
        item.setCreateTime(rs.getTimestamp("createTime"));
        item.setUpdateTime(rs.getTimestamp("updateTime"));
        item.setUsername(rs.getString("username")); // 从users表连接获取

        return item;
    }
    // 更新物品图片
    public boolean updateItemImage(int itemId, int userId, String imageUrl) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET imageUrl = ?, updateTime = CURRENT_TIMESTAMP " +
                    "WHERE itemId = ? AND userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, imageUrl);
            pstmt.setInt(2, itemId);
            pstmt.setInt(3, userId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
        return false;
    }

    //获取指定日期的新增物品数
    public int getNewItemsCount(String date) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM items WHERE DATE(createTime) = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, date);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return count;
    }

    //获取总物品数
    public int getTotalItemsCount() {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT COUNT(*) FROM items");

            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, stmt, rs);
        }
        return 0;
    }

    //获取今日发布物品的用户数
    public int getTodayItemUsersCount(String date) {
        String sql = "SELECT COUNT(DISTINCT userId) FROM items WHERE DATE(createTime) = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, date);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    //获取物品状态统计
    public Map<String, Integer> getItemStatusStats() {
        Map<String, Integer> stats = new HashMap<>();
        String sql = "SELECT status, COUNT(*) as count FROM items GROUP BY status";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                stats.put(rs.getString("status"), rs.getInt("count"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }

    // 在 ItemDAO.java 中添加以下方法：

    /**
     * 管理员更新物品信息（不需要验证用户权限）
     */
    public boolean updateItemByAdmin(Item item) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET " +
                    "title = ?, " +
                    "description = ?, " +
                    "category = ?, " +
                    "location = ?, " +
                    "status = ?, " +
                    "type = ?, " +
                    "lostDate = ?, " +
                    "foundDate = ?, " +
                    "imageUrl = ?, " +
                    "updateTime = NOW() " +
                    "WHERE itemId = ?";

            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, item.getTitle());
            pstmt.setString(2, item.getDescription());
            pstmt.setString(3, item.getCategory());
            pstmt.setString(4, item.getLocation());
            pstmt.setString(5, item.getStatus());
            pstmt.setString(6, item.getType());

            // 根据类型设置日期
            if ("lost".equals(item.getType())) {
                pstmt.setDate(7, item.getLostDate() != null ?
                        new Date(item.getLostDate().getTime()) : null);
                pstmt.setDate(8, null); // foundDate 为 null
            } else {
                pstmt.setDate(7, null); // lostDate 为 null
                pstmt.setDate(8, item.getFoundDate() != null ?
                        new Date(item.getFoundDate().getTime()) : null);
            }

            pstmt.setString(9, item.getImageUrl());
            pstmt.setInt(10, item.getItemId());

            System.out.println("执行管理员更新SQL: " + sql);
            System.out.println("参数: itemId=" + item.getItemId() +
                    ", title=" + item.getTitle() +
                    ", type=" + item.getType() +
                    ", status=" + item.getStatus());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("管理员更新物品失败: " + e.getMessage());
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    /**
     * 管理员更新物品（简化版，不需要传入完整的Item对象）
     */
    public boolean updateItemByAdmin(int itemId, String title, String description,
                                     String category, String location, String status,
                                     java.util.Date lostDate, java.util.Date foundDate, String type) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE items SET " +
                    "title = ?, " +
                    "description = ?, " +
                    "category = ?, " +
                    "location = ?, " +
                    "status = ?, " +
                    "type = ?, " +
                    "lostDate = ?, " +
                    "foundDate = ?, " +
                    "updateTime = NOW() " +
                    "WHERE itemId = ?";

            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, title);
            pstmt.setString(2, description);
            pstmt.setString(3, category);
            pstmt.setString(4, location);
            pstmt.setString(5, status);
            pstmt.setString(6, type);

            // 根据类型设置日期
            if ("lost".equals(type)) {
                pstmt.setDate(7, lostDate != null ?
                        new Date(lostDate.getTime()) : null);
                pstmt.setDate(8, null); // foundDate 为 null
            } else {
                pstmt.setDate(7, null); // lostDate 为 null
                pstmt.setDate(8, foundDate != null ?
                        new Date(foundDate.getTime()) : null);
            }

            pstmt.setInt(9, itemId);

            System.out.println("执行管理员更新SQL: " + sql);
            System.out.println("参数: itemId=" + itemId +
                    ", title=" + title +
                    ", type=" + type +
                    ", status=" + status);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("管理员更新物品失败: " + e.getMessage());
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    /**
     * 管理员删除物品（不需要验证用户权限）
     */
    public boolean deleteItemByAdmin(int itemId) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            // 首先删除相关的外键记录（如果有）
            // 注意：这里假设有外键约束，需要先删除关联记录
            // 根据你的数据库结构，可能需要先删除评论、消息等

            // 如果有评论表，先删除评论
            String deleteCommentsSql = "DELETE FROM comments WHERE itemId = ?";
            try (PreparedStatement commentStmt = conn.prepareStatement(deleteCommentsSql)) {
                commentStmt.setInt(1, itemId);
                commentStmt.executeUpdate();
            } catch (SQLException e) {
                // 可能没有评论表或者外键约束，继续执行
                System.out.println("删除评论时忽略错误: " + e.getMessage());
            }

            // 如果有消息表，删除相关消息
            String deleteMessagesSql = "DELETE FROM messages WHERE itemId = ?";
            try (PreparedStatement messageStmt = conn.prepareStatement(deleteMessagesSql)) {
                messageStmt.setInt(1, itemId);
                messageStmt.executeUpdate();
            } catch (SQLException e) {
                // 可能没有消息表或者外键约束，继续执行
                System.out.println("删除消息时忽略错误: " + e.getMessage());
            }

            // 删除物品
            String sql = "DELETE FROM items WHERE itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);

            System.out.println("执行管理员删除SQL: " + sql + ", itemId=" + itemId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            System.err.println("管理员删除物品失败: " + e.getMessage());
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }

    /**
     * 检查物品是否存在
     */
    public boolean itemExists(int itemId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM items WHERE itemId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return false;
    }



}