package com.example.findfind.util;

import com.example.findfind.dao.LogDAO;
import com.example.findfind.model.Log;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

public class LogUtil {

    private static LogDAO logDAO = new LogDAO();

    /**
     * 记录用户操作日志（简化版，返回是否成功）
     */
    public static boolean logUserAction(HttpServletRequest request, String action, String module, String details) {
        try {
            HttpSession session = request.getSession(false);
            int userId = 0;
            String username = "未登录用户";

            if (session != null && session.getAttribute("userId") != null) {
                userId = (Integer) session.getAttribute("userId");
                username = (String) session.getAttribute("username");
                if (username == null) {
                    username = "用户ID:" + userId;
                }
            }

            Log log = new Log();
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setModule(module);
            log.setDetails(details);
            log.setLogLevel("INFO");

            // 获取客户端信息
            log.setIpAddress(getClientIp(request));
            log.setUserAgent(request.getHeader("User-Agent"));

            return logDAO.addLog(log);
        } catch (Exception e) {
            System.err.println("记录用户操作日志失败: " + e.getMessage());
            return false;
        }
    }

    /**
     * 记录管理员操作日志
     */
    public static boolean logAdminAction(HttpServletRequest request, String action, String details) {
        try {
            HttpSession session = request.getSession(false);
            int userId = 0;
            String username = "未知管理员";

            if (session != null && session.getAttribute("userId") != null) {
                userId = (Integer) session.getAttribute("userId");
                username = (String) session.getAttribute("username");
                if (username == null) {
                    username = "管理员ID:" + userId;
                }
            }

            Log log = new Log();
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setModule("管理员操作");
            log.setDetails(details);
            log.setLogLevel("INFO");

            log.setIpAddress(getClientIp(request));
            log.setUserAgent(request.getHeader("User-Agent"));

            return logDAO.addLog(log);
        } catch (Exception e) {
            System.err.println("记录管理员操作日志失败: " + e.getMessage());
            return false;
        }
    }

    /**
     * 记录错误日志
     */
    public static boolean logError(HttpServletRequest request, String action, String module, String details) {
        try {
            HttpSession session = request.getSession(false);
            int userId = 0;
            String username = "系统";

            if (session != null && session.getAttribute("userId") != null) {
                userId = (Integer) session.getAttribute("userId");
                username = (String) session.getAttribute("username");
                if (username == null) {
                    username = "用户ID:" + userId;
                }
            }

            Log log = new Log();
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setModule(module);
            log.setDetails(details);
            log.setLogLevel("ERROR");

            log.setIpAddress(getClientIp(request));
            log.setUserAgent(request.getHeader("User-Agent"));

            return logDAO.addLog(log);
        } catch (Exception e) {
            System.err.println("记录错误日志失败: " + e.getMessage());
            return false;
        }
    }

    /**
     * 记录用户登录日志
     */
    public static boolean logLogin(HttpServletRequest request, int userId, String username, boolean success, String message) {
        try {
            Log log = new Log();
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(success ? "登录成功" : "登录失败");
            log.setModule("用户认证");
            log.setDetails(message);
            log.setLogLevel(success ? "INFO" : "WARN");

            log.setIpAddress(getClientIp(request));
            log.setUserAgent(request.getHeader("User-Agent"));

            return logDAO.addLog(log);
        } catch (Exception e) {
            System.err.println("记录登录日志失败: " + e.getMessage());
            return false;
        }
    }

    /**
     * 记录物品操作日志
     */
    public static boolean logItemAction(HttpServletRequest request, String action, int itemId, String itemTitle, String details) {
        try {
            HttpSession session = request.getSession(false);
            int userId = 0;
            String username = "未登录用户";

            if (session != null && session.getAttribute("userId") != null) {
                userId = (Integer) session.getAttribute("userId");
                username = (String) session.getAttribute("username");
                if (username == null) {
                    username = "用户ID:" + userId;
                }
            }

            String fullDetails = "物品ID: " + itemId + ", 物品标题: " + itemTitle + ", " + details;

            Log log = new Log();
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setModule("物品管理");
            log.setDetails(fullDetails);
            log.setLogLevel("INFO");

            log.setIpAddress(getClientIp(request));
            log.setUserAgent(request.getHeader("User-Agent"));

            return logDAO.addLog(log);
        } catch (Exception e) {
            System.err.println("记录物品操作日志失败: " + e.getMessage());
            return false;
        }
    }

    /**
     * 获取客户端IP地址
     */
    private static String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");

        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("HTTP_CLIENT_IP");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("HTTP_X_FORWARDED_FOR");
        }
        if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }

        // 对于通过多个代理的情况，第一个IP为客户端真实IP
        if (ip != null && ip.length() > 15) {
            if (ip.indexOf(",") > 0) {
                ip = ip.substring(0, ip.indexOf(","));
            }
        }

        return ip;
    }
}