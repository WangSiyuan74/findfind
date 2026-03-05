package com.example.findfind.dao;

import com.example.findfind.model.Message;
import com.example.findfind.util.DBUtil;

import java.sql.*;
import java.util.*;

public class MessageDAO {

    // 添加消息（自动查询接收者用户名和物品标题）
    public boolean addMessage(Message message) {
        // 先查 toUserName 和 itemTitle
        String toUserName = "";
        String itemTitle = "";

        System.out.println("=== DEBUG MessageDAO.addMessage() ===");
        System.out.println("消息内容: " + message.getContent());
        System.out.println("接收者ID: " + message.getToUserId());
        System.out.println("物品ID: " + message.getItemId());

        // 检查 content 是否为空（NOT NULL 约束）
        if (message.getContent() == null || message.getContent().trim().isEmpty()) {
            System.out.println("ERROR: content 不能为空");
            return false;
        }

        try (Connection conn = DBUtil.getConnection()) {
            System.out.println("DEBUG: 数据库连接成功");

            // 1. 查询接收者是否存在且获取用户名
            String userSql = "SELECT username FROM users WHERE userId = ?";
            try (PreparedStatement userStmt = conn.prepareStatement(userSql)) {
                userStmt.setInt(1, message.getToUserId());
                ResultSet rs = userStmt.executeQuery();
                if (rs.next()) {
                    toUserName = rs.getString("username");
                    System.out.println("DEBUG: 查询到接收者用户名: " + toUserName);
                } else {
                    System.out.println("ERROR: 接收者ID " + message.getToUserId() + " 在 users 表中不存在");
                    return false; // 外键约束会失败
                }
            }

            // 2. 如果 itemId > 0，查询物品是否存在且获取标题
            if (message.getItemId() > 0) {
                String itemSql = "SELECT title FROM items WHERE itemId = ?";
                try (PreparedStatement itemStmt = conn.prepareStatement(itemSql)) {
                    itemStmt.setInt(1, message.getItemId());
                    ResultSet rs = itemStmt.executeQuery();
                    if (rs.next()) {
                        itemTitle = rs.getString("title");
                        System.out.println("DEBUG: 查询到物品标题: " + itemTitle);
                    } else {
                        System.out.println("ERROR: 物品ID " + message.getItemId() + " 在 items 表中不存在");
                        message.setItemId(0); // 设为0
                        itemTitle = "";
                    }
                }
            } else {
                System.out.println("DEBUG: 物品ID为0或未设置，跳过物品查询");
                itemTitle = "";
            }

            // SQL语句 - 注意参数顺序与表结构一致
            String sql = "INSERT INTO messages (fromUserId, toUserId, fromUserName, toUserName, itemId, itemTitle, title, content, isRead, createTime) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            System.out.println("DEBUG: SQL语句: " + sql);

            try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                pstmt.setInt(1, message.getFromUserId());
                pstmt.setInt(2, message.getToUserId());
                pstmt.setString(3, message.getFromUserName() != null ? message.getFromUserName() : "用户");
                pstmt.setString(4, toUserName != null ? toUserName : "用户");

                // ✅ 关键修复：如果 itemId <= 0，插入 NULL
                if (message.getItemId() > 0) {
                    pstmt.setInt(5, message.getItemId());
                } else {
                    pstmt.setNull(5, java.sql.Types.INTEGER);
                }

                pstmt.setString(6, itemTitle != null ? itemTitle : "");
                pstmt.setString(7, message.getTitle() != null ? message.getTitle() : "无标题");
                pstmt.setString(8, message.getContent());
                pstmt.setInt(9, message.getIsRead());

                // 使用当前时间
                java.sql.Timestamp now = new java.sql.Timestamp(System.currentTimeMillis());
                pstmt.setTimestamp(10, now);

                System.out.println("DEBUG: 准备执行SQL插入...");
                System.out.println("参数: fromUserId=" + message.getFromUserId() +
                        ", toUserId=" + message.getToUserId() +
                        ", itemId=" + (message.getItemId() > 0 ? message.getItemId() : "NULL"));

                int affectedRows = pstmt.executeUpdate();
                System.out.println("DEBUG: 受影响的行数: " + affectedRows);

                if (affectedRows > 0) {
                    ResultSet generatedKeys = pstmt.getGeneratedKeys();
                    if (generatedKeys.next()) {
                        int newId = generatedKeys.getInt(1);
                        message.setMessageId(newId);
                        message.setToUserName(toUserName);
                        message.setItemTitle(itemTitle);
                        System.out.println("DEBUG: 插入成功，生成的消息ID: " + newId);
                    }
                    return true;
                } else {
                    System.out.println("DEBUG: 插入失败，受影响行数为0");
                    return false;
                }
            }
        } catch (SQLException e) {
            System.out.println("=== SQLException 详情 ===");
            System.out.println("错误信息: " + e.getMessage());
            System.out.println("错误代码: " + e.getErrorCode());
            System.out.println("SQL状态: " + e.getSQLState());
            System.out.println("可能的外键约束问题: " +
                    (e.getMessage().contains("foreign key constraint") ? "是" : "否"));
            e.printStackTrace();
            return false;
        }
    }

    /**
     * 根据接收者 ID 获取消息列表
     */
    public List<Message> getMessagesByReceiver(int toUserId, boolean unreadOnly) {
        StringBuilder sql = new StringBuilder(
                "SELECT messageId, fromUserId, toUserId, fromUserName, toUserName, " +
                        "itemId, itemTitle, title, content, isRead, createTime " +
                        "FROM messages WHERE toUserId = ?"
        );
        if (unreadOnly) {
            sql.append(" AND isRead = 0");
        }
        sql.append(" ORDER BY createTime DESC");

        List<Message> messages = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {

            System.out.println("=== 执行SQL查询 ===");
            System.out.println("SQL: " + sql.toString());
            System.out.println("toUserId: " + toUserId);

            stmt.setInt(1, toUserId);
            ResultSet rs = stmt.executeQuery();

            int count = 0;
            while (rs.next()) {
                count++;
                Message msg = mapResultSetToMessage(rs);
                messages.add(msg);
                System.out.println("找到消息 #" + count + ": ID=" + msg.getMessageId() + ", 标题=" + msg.getTitle());
            }

            System.out.println("总共找到 " + count + " 条消息");

        } catch (SQLException e) {
            System.out.println("SQL查询错误: " + e.getMessage());
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * 根据发送者ID获取消息列表（发件箱）
     */
    public List<Message> getMessagesBySender(int fromUserId) {
        String sql = "SELECT messageId, fromUserId, toUserId, fromUserName, toUserName, " +
                "itemId, itemTitle, title, content, isRead, createTime " +
                "FROM messages WHERE fromUserId = ? ORDER BY createTime DESC";

        List<Message> messages = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, fromUserId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                messages.add(mapResultSetToMessage(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * 获取用户发送的消息列表（返回Map，包含头像）
     */
    public List<Map<String, Object>> getSentMessagesWithAvatar(int userId) {
        List<Map<String, Object>> messages = new ArrayList<>();

        String sql = "SELECT m.*, u.avatar as toUserAvatar " +
                "FROM messages m " +
                "LEFT JOIN users u ON m.toUserId = u.userId " +
                "WHERE m.fromUserId = ? " +
                "ORDER BY m.createTime DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            ResultSetMetaData metaData = rs.getMetaData();
            int columnCount = metaData.getColumnCount();

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                for (int i = 1; i <= columnCount; i++) {
                    String columnName = metaData.getColumnName(i);
                    Object value = rs.getObject(i);
                    row.put(columnName, value);
                }
                messages.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * 获取未读消息数量
     */
    public int getUnreadCount(int userId) {
        String sql = "SELECT COUNT(*) FROM messages WHERE toUserId = ? AND isRead = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 标记消息为已读
     */
    public boolean markAsRead(int messageId) {
        String sql = "UPDATE messages SET isRead = 1 WHERE messageId = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, messageId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * 根据消息ID获取单条消息
     */
    public Message getMessageById(int messageId) {
        String sql = "SELECT messageId, fromUserId, toUserId, fromUserName, toUserName, " +
                "itemId, itemTitle, title, content, isRead, createTime " +
                "FROM messages WHERE messageId = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, messageId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToMessage(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * 删除消息（仅当消息的发送者或接收者是当前用户时）
     */
    public int deleteMessage(int messageId, int userId) {
        String sql = "DELETE FROM messages WHERE messageId = ? AND (fromUserId = ? OR toUserId = ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, messageId);
            pstmt.setInt(2, userId);
            pstmt.setInt(3, userId);

            return pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 获取用户发送的消息列表 - 简化版
     */
    public List<Message> getSentMessagesByUser(int userId) throws SQLException {
        List<Message> messages = new ArrayList<>();
        String sql = "SELECT m.*, " +
                "u1.username as fromUserName, u1.avatar as fromUserAvatar, " +
                "u2.username as toUserName, u2.avatar as toUserAvatar, " +
                "i.title as itemTitle " +
                "FROM messages m " +
                "LEFT JOIN users u1 ON m.fromUserId = u1.userId " +
                "LEFT JOIN users u2 ON m.toUserId = u2.userId " +
                "LEFT JOIN items i ON m.itemId = i.itemId " +
                "WHERE m.fromUserId = ? " +
                "ORDER BY m.createTime DESC";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                Message message = new Message();
                message.setMessageId(rs.getInt("messageId"));
                message.setFromUserId(rs.getInt("fromUserId"));
                message.setToUserId(rs.getInt("toUserId"));
                message.setFromUserName(rs.getString("fromUserName"));
                message.setToUserName(rs.getString("toUserName"));

                // 设置头像属性（如果Message模型有这些属性）
                // message.setFromUserAvatar(rs.getString("fromUserAvatar"));
                // message.setToUserAvatar(rs.getString("toUserAvatar"));

                message.setItemId(rs.getInt("itemId"));
                message.setItemTitle(rs.getString("itemTitle"));
                message.setTitle(rs.getString("title"));
                message.setContent(rs.getString("content"));
                message.setIsRead(rs.getInt("isRead"));
                message.setCreateTime(rs.getTimestamp("createTime"));
                messages.add(message);
            }
        }
        return messages;
    }

    /**
     * 获取收件箱消息（带头像，返回Map格式）
     */
    public List<Map<String, Object>> getInboxMessagesWithAvatar(int toUserId, boolean unreadOnly) {
        List<Map<String, Object>> messages = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
                "SELECT m.*, fu.avatar as fromUserAvatar, tu.avatar as toUserAvatar " +
                        "FROM messages m " +
                        "LEFT JOIN users fu ON m.fromUserId = fu.userId " +
                        "LEFT JOIN users tu ON m.toUserId = tu.userId " +
                        "WHERE m.toUserId = ?"
        );

        if (unreadOnly) {
            sql.append(" AND m.isRead = 0");
        }
        sql.append(" ORDER BY m.createTime DESC");

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            System.out.println("=== 执行收件箱查询（Map格式） ===");
            System.out.println("SQL: " + sql.toString());
            System.out.println("toUserId: " + toUserId);

            pstmt.setInt(1, toUserId);
            ResultSet rs = pstmt.executeQuery();

            ResultSetMetaData metaData = rs.getMetaData();
            int columnCount = metaData.getColumnCount();

            int count = 0;
            while (rs.next()) {
                count++;
                Map<String, Object> row = new HashMap<>();
                for (int i = 1; i <= columnCount; i++) {
                    String columnName = metaData.getColumnName(i);
                    Object value = rs.getObject(i);

                    // 特殊处理 isRead 字段
                    if ("isRead".equals(columnName)) {
                        if (value instanceof Boolean) {
                            value = ((Boolean) value) ? 1 : 0;
                        }
                    }

                    row.put(columnName, value);
                }
                messages.add(row);
            }

            System.out.println("总共找到 " + count + " 条消息");

        } catch (SQLException e) {
            System.out.println("SQL查询错误: " + e.getMessage());
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * 根据消息ID获取单条消息（返回Map格式）
     */
    public Map<String, Object> getMessageByIdAsMap(int messageId) {
        String sql = "SELECT m.*, fu.avatar as fromUserAvatar, tu.avatar as toUserAvatar " +
                "FROM messages m " +
                "LEFT JOIN users fu ON m.fromUserId = fu.userId " +
                "LEFT JOIN users tu ON m.toUserId = tu.userId " +
                "WHERE m.messageId = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, messageId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                ResultSetMetaData metaData = rs.getMetaData();
                int columnCount = metaData.getColumnCount();
                Map<String, Object> message = new HashMap<>();

                for (int i = 1; i <= columnCount; i++) {
                    String columnName = metaData.getColumnName(i);
                    Object value = rs.getObject(i);

                    System.out.println("DEBUG: columnName=" + columnName +
                            ", value=" + value +
                            ", type=" + (value != null ? value.getClass().getName() : "null"));

                    // 特殊处理 isRead 字段
                    if ("isRead".equals(columnName)) {
                        if (value instanceof Boolean) {
                            // 将布尔值转换为整数
                            value = ((Boolean) value) ? 1 : 0;
                            System.out.println("DEBUG: Converted isRead from Boolean to Integer: " + value);
                        }
                    }

                    // 特殊处理 createTime 字段 - 将 LocalDateTime 转换为 Timestamp
                    if ("createTime".equals(columnName)) {
                        if (value instanceof java.time.LocalDateTime) {
                            java.time.LocalDateTime localDateTime = (java.time.LocalDateTime) value;
                            // 转换为 Timestamp
                            value = java.sql.Timestamp.valueOf(localDateTime);
                            System.out.println("DEBUG: Converted createTime from LocalDateTime to Timestamp: " + value);
                        } else if (value instanceof java.time.LocalDate) {
                            java.time.LocalDate localDate = (java.time.LocalDate) value;
                            // 转换为 Date
                            value = java.sql.Date.valueOf(localDate);
                            System.out.println("DEBUG: Converted createTime from LocalDate to Date: " + value);
                        }
                    }

                    message.put(columnName, value);
                }

                System.out.println("找到消息（Map格式）: ID=" + message.get("messageId"));
                return message;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    //获取用户接收的消息列表 - 简化版
    public List<Message> getReceivedMessagesByUser(int toUserId) throws SQLException {
        // 直接调用现有的getMessagesByReceiver方法
        return getMessagesByReceiver(toUserId, false);
    }

    //获取未读消息数量 - 简化版
    public int getUnreadMessageCount(int userId) throws SQLException {
        return getUnreadCount(userId);
    }

    //获取所有消息（管理员使用，带分页）
    public List<Message> getAllMessages(int page, int pageSize,
                                        String searchKeyword,
                                        String senderFilter,
                                        String receiverFilter,
                                        String readStatus) {
        List<Message> messages = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
                "SELECT messageId, fromUserId, toUserId, fromUserName, toUserName, " +
                        "itemId, itemTitle, title, content, isRead, createTime " +
                        "FROM messages WHERE 1=1"
        );

        List<Object> params = new ArrayList<>();

        // 搜索关键字（按标题或内容）
        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            sql.append(" AND (title LIKE ? OR content LIKE ?)");
            params.add("%" + searchKeyword + "%");
            params.add("%" + searchKeyword + "%");
        }

        // 发送者筛选
        if (senderFilter != null && !senderFilter.trim().isEmpty()) {
            sql.append(" AND fromUserName LIKE ?");
            params.add("%" + senderFilter + "%");
        }

        // 接收者筛选
        if (receiverFilter != null && !receiverFilter.trim().isEmpty()) {
            sql.append(" AND toUserName LIKE ?");
            params.add("%" + receiverFilter + "%");
        }

        // 阅读状态筛选
        if (readStatus != null && !readStatus.trim().isEmpty()) {
            if ("read".equals(readStatus)) {
                sql.append(" AND isRead = 1");
            } else if ("unread".equals(readStatus)) {
                sql.append(" AND isRead = 0");
            }
        }

        // 分页
        sql.append(" ORDER BY createTime DESC LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                messages.add(mapResultSetToMessage(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return messages;
    }

    //获取消息总数（用于分页）
    public int getMessageCount(String searchKeyword,
                               String senderFilter,
                               String receiverFilter,
                               String readStatus) {

        StringBuilder sql = new StringBuilder(
                "SELECT COUNT(*) FROM messages WHERE 1=1"
        );

        List<Object> params = new ArrayList<>();

        // 搜索关键字（按标题或内容）
        if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
            sql.append(" AND (title LIKE ? OR content LIKE ?)");
            params.add("%" + searchKeyword + "%");
            params.add("%" + searchKeyword + "%");
        }

        // 发送者筛选
        if (senderFilter != null && !senderFilter.trim().isEmpty()) {
            sql.append(" AND fromUserName LIKE ?");
            params.add("%" + senderFilter + "%");
        }

        // 接收者筛选
        if (receiverFilter != null && !receiverFilter.trim().isEmpty()) {
            sql.append(" AND toUserName LIKE ?");
            params.add("%" + receiverFilter + "%");
        }

        // 阅读状态筛选
        if (readStatus != null && !readStatus.trim().isEmpty()) {
            if ("read".equals(readStatus)) {
                sql.append(" AND isRead = 1");
            } else if ("unread".equals(readStatus)) {
                sql.append(" AND isRead = 0");
            }
        }

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 管理员删除消息（无需权限检查）
     */
    public boolean deleteMessageByAdmin(int messageId) {
        String sql = "DELETE FROM messages WHERE messageId = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, messageId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * 标记消息为已读（管理员版）
     */
    public boolean markAsReadByAdmin(int messageId) {
        String sql = "UPDATE messages SET isRead = 1 WHERE messageId = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, messageId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * 标记消息为未读（管理员版）
     */
    public boolean markAsUnreadByAdmin(int messageId) {
        String sql = "UPDATE messages SET isRead = 0 WHERE messageId = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, messageId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    //根据消息ID获取消息详情（管理员版）
    public Message getMessageDetail(int messageId) {
        return getMessageById(messageId); // 使用现有的方法
    }

    /**
     * 获取指定日期的新增消息数
     */
    public int getNewMessagesCount(String date) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM messages WHERE DATE(createTime) = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, date);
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
     * 获取总消息数
     */
    public int getTotalMessagesCount() {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT COUNT(*) FROM messages");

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

    /**
     * 获取未读消息总数（所有用户的）
     */
    public int getTotalUnreadCount() {
        String sql = "SELECT COUNT(*) FROM messages WHERE isRead = 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 获取今日发送消息的用户数
     */
    public int getTodayMessageUsersCount(String date) {
        String sql = "SELECT COUNT(DISTINCT fromUserId) FROM messages WHERE DATE(createTime) = ?";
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

    /**
     * 获取消息相关的物品统计
     */
    public int getMessagesWithItemCount() {
        String sql = "SELECT COUNT(*) FROM messages WHERE itemId IS NOT NULL AND itemId > 0";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // ------------------ 私有工具方法 ------------------

    private Message mapResultSetToMessage(ResultSet rs) throws SQLException {
        Message msg = new Message();
        msg.setMessageId(rs.getInt("messageId"));
        msg.setFromUserId(rs.getInt("fromUserId"));
        msg.setToUserId(rs.getInt("toUserId"));

        // 处理可能为null的字符串
        msg.setFromUserName(rs.getString("fromUserName") != null ? rs.getString("fromUserName") : "");
        msg.setToUserName(rs.getString("toUserName") != null ? rs.getString("toUserName") : "");

        msg.setItemId(rs.getInt("itemId"));
        if (rs.wasNull()) {
            msg.setItemId(0);
        }

        msg.setItemTitle(rs.getString("itemTitle") != null ? rs.getString("itemTitle") : "");
        msg.setTitle(rs.getString("title") != null ? rs.getString("title") : "");
        msg.setContent(rs.getString("content") != null ? rs.getString("content") : "");

        msg.setIsRead(rs.getInt("isRead"));

        // 处理时间字段
        Timestamp timestamp = rs.getTimestamp("createTime");
        if (timestamp != null) {
            msg.setCreateTime(new java.util.Date(timestamp.getTime()));
        }

        return msg;
    }

    /**
     * 批量删除消息（管理员版）- 性能优化版
     */
    public int deleteMessagesByAdminBatch(List<Integer> messageIds) {
        if (messageIds == null || messageIds.isEmpty()) {
            return 0;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();

            // 构建SQL语句，使用IN子句一次性删除多个
            StringBuilder sql = new StringBuilder("DELETE FROM messages WHERE messageId IN (");
            for (int i = 0; i < messageIds.size(); i++) {
                if (i > 0) {
                    sql.append(",");
                }
                sql.append("?");
            }
            sql.append(")");

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            for (int i = 0; i < messageIds.size(); i++) {
                pstmt.setInt(i + 1, messageIds.get(i));
            }

            return pstmt.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
}