// src/main/java/com/example/findfind/model/Log.java
package com.example.findfind.model;

import java.util.Date;

public class Log {
    private int logId;
    private int userId;
    private String username;
    private String action;
    private String module;
    private String ipAddress;
    private String userAgent;
    private String logLevel;
    private String details;
    private Date createdAt;  // 使用 createdAt 保持统一

    // 构造函数
    public Log() {}

    public Log(int userId, String username, String action, String module,
               String ipAddress, String userAgent, String logLevel, String details) {
        this.userId = userId;
        this.username = username;
        this.action = action;
        this.module = module;
        this.ipAddress = ipAddress;
        this.userAgent = userAgent;
        this.logLevel = logLevel;
        this.details = details;
        this.createdAt = new Date();
    }

    // Getter和Setter方法
    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }

    public String getModule() { return module; }
    public void setModule(String module) { this.module = module; }

    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }

    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }

    public String getLogLevel() { return logLevel; }
    public void setLogLevel(String logLevel) { this.logLevel = logLevel; }

    public String getDetails() { return details; }
    public void setDetails(String details) { this.details = details; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    @Override
    public String toString() {
        return "Log{" +
                "logId=" + logId +
                ", userId=" + userId +
                ", username='" + username + '\'' +
                ", action='" + action + '\'' +
                ", module='" + module + '\'' +
                ", ipAddress='" + ipAddress + '\'' +
                ", logLevel='" + logLevel + '\'' +
                ", createdAt=" + createdAt +
                '}';
    }
}