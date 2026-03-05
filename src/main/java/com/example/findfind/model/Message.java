package com.example.findfind.model;
import java.text.SimpleDateFormat;
import java.util.Date;

public class Message {
    private int messageId;       // 消息ID
    private int fromUserId;      // 发送者ID
    private int toUserId;        // 接收者ID
    private String fromUserName; // 发送者用户名
    private String toUserName;   // 接收者用户名
    private int itemId;          // 相关物品ID
    private String itemTitle;    // 物品标题
    private String title;        // 消息标题
    private String content;      // 消息内容
    private int isRead;          // 是否已读（0=未读，1=已读）保持为int类型
    private Date createTime;     // 发送时间

    // 构造器
    public Message() {}

    public Message(int fromUserId, int toUserId, String title, String content) {
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.title = title;
        this.content = content;
        this.isRead = 0; // 默认未读
        this.createTime = new Date();
    }

    // getter和setter
    public int getMessageId() { return messageId; }
    public void setMessageId(int messageId) { this.messageId = messageId; }

    public int getFromUserId() { return fromUserId; }
    public void setFromUserId(int fromUserId) { this.fromUserId = fromUserId; }

    public int getToUserId() { return toUserId; }
    public void setToUserId(int toUserId) { this.toUserId = toUserId; }

    public String getFromUserName() { return fromUserName; }
    public void setFromUserName(String fromUserName) { this.fromUserName = fromUserName; }

    public String getToUserName() { return toUserName; }
    public void setToUserName(String toUserName) { this.toUserName = toUserName; }

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }

    public String getItemTitle() { return itemTitle; }
    public void setItemTitle(String itemTitle) { this.itemTitle = itemTitle; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }

    public void setContent(String content) { this.content = content; }

    // 统一的 getter 方法 - 返回 int 类型
    public int getIsRead() {
        return isRead;
    }
    // 统一的 setter 方法 - 接受 int 类型
    public void setIsRead(int isRead) {
        this.isRead = isRead;
    }
    // 为了兼容之前可能存在的 boolean 参数调用，保留这个方法
    public void setIsRead(boolean isRead) {
        this.isRead = isRead ? 1 : 0;
    }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public String getFormattedCreateTime() {
        if (createTime == null) return "";

        // 使用 SimpleDateFormat 格式化日期
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        return sdf.format(createTime);
    }

    // 判断是否已读，返回 boolean 类型
    public boolean isRead() {
        return isRead == 1;
    }


    // 状态文本
    public String getStatusText() {
        return isRead == 0 ? "未读" : "已读";
    }


    public String toString() {
        return "Message{" +
                "messageId=" + messageId +
                ", fromUserId=" + fromUserId +
                ", toUserId=" + toUserId +
                ", fromUserName='" + fromUserName + '\'' +
                ", toUserName='" + toUserName + '\'' +
                ", itemId=" + itemId +
                ", itemTitle='" + itemTitle + '\'' +
                ", title='" + title + '\'' +
                ", content='" + content + '\'' +
                ", isRead=" + isRead +
                ", createTime=" + createTime +
                '}';
    }


}