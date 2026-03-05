package com.example.findfind.util;

import java.sql.*;

public class DBUtil {
    // 数据库连接信息 - 根据你的实际情况修改！
    private static final String URL = "jdbc:mysql://localhost:3306/lost_and_found";
    private static final String USERNAME = "root";     // 你的MySQL用户名
    private static final String PASSWORD = "wsy040325";   // 你的MySQL密码

    // 静态代码块，加载驱动
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("✅ MySQL驱动加载成功");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ MySQL驱动加载失败: " + e.getMessage());
            throw new RuntimeException("数据库驱动加载失败", e);
        }
    }

    // 获取数据库连接
    public static Connection getConnection() {
        try {
            Connection conn = DriverManager.getConnection(URL, USERNAME, PASSWORD);
            System.out.println("✅ 数据库连接成功");
            return conn;
        } catch (SQLException e) {
            System.err.println("❌ 数据库连接失败: " + e.getMessage());
            throw new RuntimeException("数据库连接失败", e);
        }
    }

    // 关闭资源 - 三个参数（Statement版本）
    public static void close(Connection conn, Statement stmt, ResultSet rs) {
        try {
            if (rs != null) {
                rs.close();
            }
            if (stmt != null) {
                stmt.close();
            }
            if (conn != null) {
                conn.close();
            }
            System.out.println("✅ 数据库资源已关闭");
        } catch (SQLException e) {
            System.err.println("❌ 关闭数据库资源失败: " + e.getMessage());
        }
    }

    // 关闭资源 - 三个参数（PreparedStatement版本）
    public static void close(Connection conn, PreparedStatement pstmt, ResultSet rs) {
        close(conn, (Statement) pstmt, rs);
    }

    // 关闭资源 - 两个参数（Statement版本）
    public static void close(Connection conn, Statement stmt) {
        close(conn, stmt, null);
    }

    // 关闭资源 - 两个参数（PreparedStatement版本）
    public static void close(Connection conn, PreparedStatement pstmt) {
        close(conn, (Statement) pstmt, null);
    }

    // 关闭资源 - 一个参数
    public static void close(Connection conn) {
        close(conn, null, null);
    }

    // 测试连接的方法
    public static void testConnection() {
        Connection conn = null;
        try {
            conn = getConnection();
            System.out.println("🎉 数据库连接测试成功！");
            System.out.println("数据库URL: " + URL);
            System.out.println("用户名: " + USERNAME);
        } catch (Exception e) {
            System.err.println("💥 数据库连接测试失败: " + e.getMessage());
        } finally {
            close(conn);
        }
    }

    // 主方法，用于独立测试
    public static void main(String[] args) {
        testConnection();
    }
}