package com.example.findfind.dao;

import com.example.findfind.model.User;
import com.example.findfind.util.DBUtil;
import org.mindrot.jbcrypt.BCrypt;
import java.sql.*;
import java.util.Date;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

public class UserDAO {

    // 根据用户名查找用户
    public User findByUsername(String username) {
        User user = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = resultSetToUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return user;
    }

    // 根据用户ID查找用户
    public User findById(int userId) {
        User user = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = resultSetToUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return user;
    }

    //创建新用户（使用BCrypt加密）
    public boolean create(User user) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            // 使用BCrypt自动处理盐值
            String encryptedPassword = BCrypt.hashpw(user.getPassword(), BCrypt.gensalt());

            // 设置加密后的密码
            user.setPassword(encryptedPassword);

            // 执行插入（注意：SQL不再需要salt字段）
            String sql = "INSERT INTO users (username, password, email, phone, avatar, role, status, securityQuestion, securityAnswer) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword()); // BCrypt加密后的密码
            pstmt.setString(3, user.getEmail());
            pstmt.setString(4, user.getPhone());
            pstmt.setString(5, user.getAvatar());
            pstmt.setString(6, user.getRole());
            pstmt.setString(7, user.getStatus());

            String encryptedAnswer = BCrypt.hashpw(user.getSecurityAnswer(), BCrypt.gensalt());
            pstmt.setString(8, user.getSecurityQuestion());
            pstmt.setString(9, encryptedAnswer);

            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    user.setUserId(generatedKeys.getInt(1));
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

    // 修改后的密码验证方法（支持用户名和邮箱登录）
    public boolean validateUser(String input, String password) {
        User user = null;

        // 先尝试按用户名查找
        user = findByUsername(input);

        // 如果用户名没找到，再尝试按邮箱查找
        if (user == null) {
            user = findByEmail(input);
        }

        // 如果还是没找到用户，返回false
        if (user == null) return false;

        // 使用BCrypt验证密码
        return BCrypt.checkpw(password, user.getPassword());
    }


    // 更新用户最后登录时间
    public boolean updateLastLogin(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE users SET lastLogin = ? WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setTimestamp(1, new Timestamp(new Date().getTime()));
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

    // 检查用户名是否存在
    public boolean isUsernameExist(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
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

    // 将ResultSet转换为User对象
    private User resultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getInt("userId"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setAvatar(rs.getString("avatar"));
        user.setRole(rs.getString("role"));
        user.setStatus(rs.getString("status"));
        user.setCreateTime(rs.getTimestamp("createTime"));
        user.setLastLogin(rs.getTimestamp("lastLogin"));

        try {
            // 直接使用数据库中的列名，它们是下划线命名
            user.setSecurityQuestion(rs.getString("securityQuestion"));
            user.setSecurityAnswer(rs.getString("securityAnswer"));
        } catch (SQLException e) {
            System.err.println("[UserDAO] 警告：无法从数据库读取安全问题字段。");
            }

        return user;
    }

    /**
     * 更新用户个人信息
     */
    public boolean updateUserProfile(int userId, String email, String phone) {
        Connection conn = null;
        PreparedStatement stmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE users SET email = ?, phone = ? WHERE userId = ?";
            stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, phone);
            stmt.setInt(3, userId);

            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 关闭资源
            DBUtil.close(conn, stmt, null);
        }
    }


    // 检查邮箱是否存在
    public boolean isEmailExist(String email) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM users WHERE email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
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

    // 根据邮箱查找用户
    public User findByEmail(String email) {
        User user = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = resultSetToUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return user;
    }

    /**
     * 验证用户密码是否正确
     */
    public boolean verifyPassword(int userId, String inputPassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT password FROM users WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);

            rs = pstmt.executeQuery();
            if (rs.next()) {
                String storedHash = rs.getString("password");
                System.out.println("从数据库获取的密码哈希: " + storedHash);
                System.out.println("输入的密码: " + inputPassword);

                // 使用BCrypt验证
                boolean isValid = BCrypt.checkpw(inputPassword, storedHash);
                System.out.println("密码验证结果: " + isValid);

                return isValid;
            }
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }

    // 更新用户密码
    public boolean updatePassword(int userId, String newPassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            // 使用BCrypt加密新密码
            String encryptedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt());

            String sql = "UPDATE users SET password = ? WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, encryptedPassword);
            pstmt.setInt(2, userId);

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }


    public boolean updateUserAvatar(int userId, String avatar) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            // 使用 DBUtil 获取数据库连接
            conn = DBUtil.getConnection();

            String sql = "UPDATE users SET avatar = ? WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, avatar);
            pstmt.setInt(2, userId);

            int rows = pstmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 使用 DBUtil 关闭资源
            DBUtil.close(conn, pstmt);
        }
    }

    // 在UserDAO类中添加以下方法
    public boolean deleteUser(int userId) {
        String sql = "UPDATE users SET status = 'banned' WHERE userId = ?";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, userId);
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * 获取所有用户（支持分页、搜索、筛选）
     */
    public List<User> getAllUsers(int page, int pageSize,
                                  String searchKeyword, String roleFilter, String statusFilter) {
        List<User> userList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // 构建SQL查询
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT * FROM users WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            // 搜索条件
            if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                sql.append("AND (username LIKE ? OR email LIKE ?) ");
                params.add("%" + searchKeyword + "%");
                params.add("%" + searchKeyword + "%");
            }

            // 角色筛选
            if (roleFilter != null && !roleFilter.isEmpty()) {
                sql.append("AND role = ? ");
                params.add(roleFilter);
            }

            // 状态筛选
            if (statusFilter != null && !statusFilter.isEmpty()) {
                sql.append("AND status = ? ");
                params.add(statusFilter);
            }

            // 排序
            sql.append("ORDER BY userId DESC ");

            // 分页
            sql.append("LIMIT ? OFFSET ?");
            params.add(pageSize);
            params.add((page - 1) * pageSize);

            pstmt = conn.prepareStatement(sql.toString());

            // 设置参数
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();

            while (rs.next()) {
                User user = resultSetToUser(rs);
                userList.add(user);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return userList;
    }

    /**
     * 获取用户总数（支持搜索、筛选）
     */
    public int getUserCount(String searchKeyword, String roleFilter, String statusFilter) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DBUtil.getConnection();

            // 构建SQL查询
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT COUNT(*) FROM users WHERE 1=1 ");

            List<Object> params = new ArrayList<>();

            // 搜索条件
            if (searchKeyword != null && !searchKeyword.trim().isEmpty()) {
                sql.append("AND (username LIKE ? OR email LIKE ?) ");
                params.add("%" + searchKeyword + "%");
                params.add("%" + searchKeyword + "%");
            }

            // 角色筛选
            if (roleFilter != null && !roleFilter.isEmpty()) {
                sql.append("AND role = ? ");
                params.add(roleFilter);
            }

            // 状态筛选
            if (statusFilter != null && !statusFilter.isEmpty()) {
                sql.append("AND status = ? ");
                params.add(statusFilter);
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

    /**
     * 更新用户状态
     */
    public boolean updateUserStatus(int userId, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE users SET status = ? WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, status);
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

    /**
     * 根据ID获取用户
     */
    public User getUserById(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return resultSetToUser(rs);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return null;
    }

    /**
     * 更新用户角色
     */
    public boolean updateUserRole(int userId, String role) {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE users SET role = ? WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, role);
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


    /**
     * 获取指定日期的注册用户数
     */
    public int getNewUsersCount(String date) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM users WHERE DATE(createTime) = ?";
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
     * 获取总用户数
     */
    public int getTotalUsersCount() {
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT COUNT(*) FROM users");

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
     * 获取今日活跃用户数（今日有登录或操作的用户）
     */
    public int getTodayActiveUsersCount(String date) {
        String sql = "SELECT COUNT(DISTINCT userId) FROM ( " +
                "SELECT userId FROM users WHERE DATE(lastLogin) = ? " +
                "UNION " +
                "SELECT fromUserId AS userId FROM messages WHERE DATE(createTime) = ? " +
                "UNION " +
                "SELECT userId FROM items WHERE DATE(createTime) = ? " +
                ") AS active_users";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, date);
            pstmt.setString(2, date);
            pstmt.setString(3, date);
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
     * 根据手机号查找用户
     */
    public User findByPhone(String phone) {
        User user = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE phone = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, phone);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = resultSetToUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }

        return user;
    }

    /**
     * 验证安全问题答案
     */
    public boolean verifySecurityAnswer(int userId, String inputAnswer) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT securityAnswer FROM users WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                String storedAnswer = rs.getString("securityAnswer");
                if (storedAnswer != null) {
                    return BCrypt.checkpw(inputAnswer, storedAnswer);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return false;
    }

    /**
     * 根据用户名或邮箱查找用户（用于找回密码）
     */
    public User findByUsernameOrEmail(String input) {
        User user = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM users WHERE username = ? OR email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, input);
            pstmt.setString(2, input);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                user = resultSetToUser(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return user;
    }

}