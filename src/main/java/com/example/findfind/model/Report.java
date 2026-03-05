package com.example.findfind.model;

import java.time.LocalDateTime;

public class Report {
    private int reportId;
    private int reporterId;
    private String targetType;      // item, user, comment
    private int targetId;
    private String reportType;      // 举报类型
    private String description;     // 举报描述
    private String status;          // pending, investigating, resolved, rejected
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
    private User reporter;          // 举报人信息
    private String targetTitle;     // 被举报对象标题（如物品标题）
    private String reporterName;    // 举报人姓名

    // 构造方法
    public Report() {}

    public Report(int reporterId, String targetType, int targetId, String reportType, String description) {
        this.reporterId = reporterId;
        this.targetType = targetType;
        this.targetId = targetId;
        this.reportType = reportType;
        this.description = description;
        this.status = "pending";
    }

    // getter 和 setter
    public int getReportId() { return reportId; }
    public void setReportId(int reportId) { this.reportId = reportId; }

    public int getReporterId() { return reporterId; }
    public void setReporterId(int reporterId) { this.reporterId = reporterId; }

    public String getTargetType() { return targetType; }
    public void setTargetType(String targetType) { this.targetType = targetType; }

    public int getTargetId() { return targetId; }
    public void setTargetId(int targetId) { this.targetId = targetId; }

    public String getReportType() { return reportType; }
    public void setReportType(String reportType) { this.reportType = reportType; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public User getReporter() { return reporter; }
    public void setReporter(User reporter) { this.reporter = reporter; }

    public String getTargetTitle() { return targetTitle; }
    public void setTargetTitle(String targetTitle) { this.targetTitle = targetTitle; }

    public String getReporterName() { return reporterName; }
    public void setReporterName(String reporterName) { this.reporterName = reporterName; }

    // 获取举报类型的中文描述
    public String getReportTypeCN() {
        switch (reportType) {
            case "spam": return "垃圾信息";
            case "fraud": return "欺诈信息";
            case "inappropriate": return "不当内容";
            case "duplicate": return "重复发布";
            case "illegal": return "违法信息";
            case "other": return "其他";
            default: return reportType;
        }
    }

    // 获取状态的中文描述
    public String getStatusCN() {
        switch (status) {
            case "pending": return "待处理";
            case "investigating": return "调查中";
            case "resolved": return "已处理";
            case "rejected": return "已驳回";
            default: return status;
        }
    }
}