package com.example.findfind.controller.admin;

import com.example.findfind.dao.LogDAO;
import com.example.findfind.model.Log;
import com.example.findfind.util.LogUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Calendar;

@WebServlet("/admin/logs")
public class AdminLogServlet extends HttpServlet {

    private LogDAO logDAO;
    private static final int PAGE_SIZE = 20;

    @Override
    public void init() throws ServletException {
        super.init();
        logDAO = new LogDAO();
    }

    /**
     * 工具方法：将 null 或 "null" 转为空字符串
     */
    private String sanitizeParameter(String param) {
        if (param == null || "null".equalsIgnoreCase(param.trim())) {
            return "";
        }
        return param.trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();

        // 检查用户是否已登录
        Integer userId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        if (!"admin".equals(role)) {
            request.setAttribute("error", "您没有权限访问系统日志页面");
            request.getRequestDispatcher("/jsp/error/403.jsp").forward(request, response);
            return;
        }

        try {
            // 记录访问日志
            String adminUsername = (String) session.getAttribute("username");
            LogUtil.logAdminAction(request, "访问系统日志", "管理员访问系统日志管理页面");

            // 获取并清理搜索参数
            String searchUsername = sanitizeParameter(request.getParameter("username"));
            String searchModule = sanitizeParameter(request.getParameter("module"));
            String searchLogLevel = sanitizeParameter(request.getParameter("logLevel"));
            String startDateStr = sanitizeParameter(request.getParameter("startDate"));
            String endDateStr = sanitizeParameter(request.getParameter("endDate"));

            // 解析页码
            int page = 1;
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.trim().isEmpty()) {
                try {
                    page = Integer.parseInt(pageParam);
                    if (page < 1) page = 1;
                } catch (NumberFormatException e) {
                    page = 1;
                }
            }

            // 解析日期
            Date startDate = null;
            Date endDate = null;
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

            if (!startDateStr.isEmpty()) {
                try {
                    startDate = sdf.parse(startDateStr);
                } catch (ParseException e) {
                    request.setAttribute("dateError", "开始日期格式错误");
                }
            }

            if (endDateStr != null && !endDateStr.trim().isEmpty()) {
                try {
                    // 解析日期
                    endDate = sdf.parse(endDateStr);

                    // 将结束日期设置为当天的 23:59:59
                    Calendar calendar = Calendar.getInstance();
                    calendar.setTime(endDate);
                    calendar.set(Calendar.HOUR_OF_DAY, 23);
                    calendar.set(Calendar.MINUTE, 59);
                    calendar.set(Calendar.SECOND, 59);
                    calendar.set(Calendar.MILLISECOND, 999);
                    endDate = calendar.getTime();

                    System.out.println("调整后的结束日期: " + endDate);

                } catch (ParseException e) {
                    // 如果日期格式错误，忽略这个参数
                    request.setAttribute("dateError", "结束日期格式错误");
                    System.out.println("结束日期解析错误: " + endDateStr);
                }
            }

            // 判断是否有搜索条件
            boolean hasSearchCondition = !searchUsername.isEmpty() ||
                    !searchModule.isEmpty() ||
                    !searchLogLevel.isEmpty() ||
                    startDate != null || endDate != null;

            List<Log> logs;
            int totalLogs;

            if (hasSearchCondition) {
                logs = logDAO.searchLogs(
                        searchUsername.isEmpty() ? null : searchUsername,
                        searchModule.isEmpty() ? null : searchModule,
                        searchLogLevel.isEmpty() ? null : searchLogLevel,
                        startDate, endDate, page, PAGE_SIZE
                );
                totalLogs = logDAO.getSearchLogCount(
                        searchUsername.isEmpty() ? null : searchUsername,
                        searchModule.isEmpty() ? null : searchModule,
                        searchLogLevel.isEmpty() ? null : searchLogLevel,
                        startDate, endDate
                );
            } else {
                logs = logDAO.getAllLogs(page, PAGE_SIZE);
                totalLogs = logDAO.getLogCount();
            }

            // 获取所有模块用于下拉框
            List<String> modules = logDAO.getAllModules();

            // 计算总页数
            int totalPages = (int) Math.ceil((double) totalLogs / PAGE_SIZE);
            if (totalPages < 1) totalPages = 1;

            // 如果当前页超出范围，重新获取最后一页数据
            if (page > totalPages && totalPages > 0) {
                page = totalPages;
                if (hasSearchCondition) {
                    logs = logDAO.searchLogs(
                            searchUsername.isEmpty() ? null : searchUsername,
                            searchModule.isEmpty() ? null : searchModule,
                            searchLogLevel.isEmpty() ? null : searchLogLevel,
                            startDate, endDate, page, PAGE_SIZE
                    );
                } else {
                    logs = logDAO.getAllLogs(page, PAGE_SIZE);
                }
            }

            // 设置请求属性
            request.setAttribute("logs", logs);
            request.setAttribute("currentPage", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("totalLogs", totalLogs);
            request.setAttribute("pageSize", PAGE_SIZE);
            request.setAttribute("modules", modules);

            // 保留搜索条件（传回原始字符串，用于 JSP 回显）
            request.setAttribute("searchUsername", searchUsername);
            request.setAttribute("searchModule", searchModule);
            request.setAttribute("searchLogLevel", searchLogLevel);
            request.setAttribute("startDate", startDateStr);
            request.setAttribute("endDate", endDateStr);

            request.getRequestDispatcher("/jsp/admin/logs.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            LogUtil.logError(request, "获取日志数据失败", "系统日志", "数据库错误: " + e.getMessage());
            request.setAttribute("error", "获取日志数据失败，请稍后重试");
            request.getRequestDispatcher("/jsp/admin/logs.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            LogUtil.logError(request, "系统日志页面异常", "系统日志", "未知错误: " + e.getMessage());
            request.setAttribute("error", "系统异常，请稍后重试");
            request.getRequestDispatcher("/jsp/error/500.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();

        Integer userId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/user/login.jsp");
            return;
        }

        if (!"admin".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/jsp/error/403.jsp");
            return;
        }

        String action = request.getParameter("action");
        String username = (String) session.getAttribute("username");

        if ("clear".equals(action)) {
            String daysParam = request.getParameter("days");
            try {
                if (daysParam == null || daysParam.trim().isEmpty()) {
                    session.setAttribute("error", "请指定要清除的天数");
                    response.sendRedirect(request.getContextPath() + "/admin/logs");
                    return;
                }

                int days = Integer.parseInt(daysParam);
                if (days <= 0) {
                    session.setAttribute("error", "天数必须大于0");
                    response.sendRedirect(request.getContextPath() + "/admin/logs");
                    return;
                }

                if (days > 365) {
                    session.setAttribute("error", "天数不能超过365天");
                    response.sendRedirect(request.getContextPath() + "/admin/logs");
                    return;
                }

                int deletedCount = logDAO.clearOldLogs(days);

                LogUtil.logAdminAction(request, "清除系统日志",
                        "清除了" + deletedCount + "条" + days + "天前的日志记录");

                session.setAttribute("message", "成功清除" + deletedCount + "条" + days + "天前的日志记录");

            } catch (NumberFormatException e) {
                session.setAttribute("error", "天数参数格式错误，请输入有效的数字");
            } catch (SQLException e) {
                e.printStackTrace();
                LogUtil.logError(request, "清除日志失败", "系统日志", "数据库错误: " + e.getMessage());
                session.setAttribute("error", "清除日志失败: " + e.getMessage());
            }
        } else if ("export".equals(action)) {
            session.setAttribute("message", "导出功能正在开发中");
        }

        response.sendRedirect(request.getContextPath() + "/admin/logs");
    }

    /**
     * 处理搜索请求的重定向（优化用户体验）
     */
    private void redirectWithSearchParams(HttpServletRequest request, HttpServletResponse response,
                                          String username, String module, String logLevel,
                                          String startDate, String endDate) throws IOException {

        StringBuilder redirectUrl = new StringBuilder(request.getContextPath() + "/admin/logs?");
        boolean firstParam = true;

        if (username != null && !username.trim().isEmpty()) {
            redirectUrl.append("username=").append(username);
            firstParam = false;
        }

        if (module != null && !module.trim().isEmpty()) {
            if (!firstParam) redirectUrl.append("&");
            redirectUrl.append("module=").append(module);
            firstParam = false;
        }

        if (logLevel != null && !logLevel.trim().isEmpty()) {
            if (!firstParam) redirectUrl.append("&");
            redirectUrl.append("logLevel=").append(logLevel);
            firstParam = false;
        }

        if (startDate != null && !startDate.trim().isEmpty()) {
            if (!firstParam) redirectUrl.append("&");
            redirectUrl.append("startDate=").append(startDate);
            firstParam = false;
        }

        if (endDate != null && !endDate.trim().isEmpty()) {
            if (!firstParam) redirectUrl.append("&");
            redirectUrl.append("endDate=").append(endDate);
        }

        response.sendRedirect(redirectUrl.toString());
    }

    /**
     * 获取客户端真实IP地址（增强版）
     */
    private String getClientRealIp(HttpServletRequest request) {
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

        if (ip != null && ip.indexOf(",") > 0) {
            ip = ip.substring(0, ip.indexOf(",")).trim();
        }

        return ip;
    }
}