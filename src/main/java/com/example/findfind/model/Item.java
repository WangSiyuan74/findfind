package com.example.findfind.model;

import java.util.Date;
import java.text.SimpleDateFormat;
import java.util.*;

public class Item {
    // 物品ID
    private Integer itemId;

    // 发布者ID
    private Integer userId;

    // 标题
    private String title;

    // 类型：lost 或 found
    private String type;

    // 分类
    private String category;

    // 地点
    private String location;

    // 丢失日期
    private Date lostDate;

    // 捡到日期
    private Date foundDate;

    // 详细描述
    private String description;

    // 图片路径
    private String imageUrl;

    // 状态：pending, claimed, found, searching
    private String status;

    // 浏览次数
    private Integer viewCount;

    // 发布时间
    private Date createTime;

    // 更新时间
    private Date updateTime;

    // 关联的用户信息（用于显示发布者用户名，非数据库字段）
    private String username;
    private String userAvatar;

    // 状态常量（4个状态）
    public static final String STATUS_PENDING = "pending";    // 待认领
    public static final String STATUS_CLAIMED = "claimed";    // 已认领
    public static final String STATUS_FOUND = "found";        // 已找回（原来是lost）
    public static final String STATUS_SEARCHING = "searching";// 寻找中

    // 状态列表（用于前端渲染）- 删除STATUS_COMPLETED，修改STATUS_LOST为STATUS_FOUND
    public static List<Map<String, String>> getStatusList() {
        List<Map<String, String>> statusList = new ArrayList<>();
        statusList.add(createStatusMap(STATUS_PENDING, "待认领"));
        statusList.add(createStatusMap(STATUS_CLAIMED, "已认领"));
        statusList.add(createStatusMap(STATUS_FOUND, "已找回"));       // 修改这里
        statusList.add(createStatusMap(STATUS_SEARCHING, "寻找中"));
        return statusList;
    }

    private static Map<String, String> createStatusMap(String code, String name) {
        Map<String, String> map = new HashMap<>();
        map.put("code", code);
        map.put("name", name);
        return map;
    }

    // Getter 和 Setter 方法（保持原样）
    public Integer getItemId() {
        return itemId;
    }

    public void setItemId(Integer itemId) {
        this.itemId = itemId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public Date getLostDate() {
        return lostDate;
    }

    public void setLostDate(Date lostDate) {
        this.lostDate = lostDate;
    }

    public Date getFoundDate() {
        return foundDate;
    }

    public void setFoundDate(Date foundDate) {
        this.foundDate = foundDate;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Integer getViewCount() {
        return viewCount;
    }

    public void setViewCount(Integer viewCount) {
        this.viewCount = viewCount;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getUserAvatar() {
        return userAvatar;
    }

    public void setUserAvatar(String userAvatar) {
        this.userAvatar = userAvatar;
    }

    @Override
    public String toString() {
        return "Item{" +
                "itemId=" + itemId +
                ", title='" + title + '\'' +
                ", type='" + type + '\'' +
                ", location='" + location + '\'' +
                ", status='" + status + '\'' +
                '}';
    }

    //便捷方法
    public String getTypeChinese() {
        return "lost".equals(type) ? "失物" : "招领";
    }
}