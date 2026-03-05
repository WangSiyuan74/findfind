package com.example.findfind.model;
import java.text.SimpleDateFormat;
import java.util.Date;

public class User {
    // 用户ID
    private Integer userId;

    // 用户名
    private String username;

    // 密码（BCrypt加密后的）
    private String password;

    // 邮箱
    private String email;

    // 电话
    private String phone;

    // 头像路径
    private String avatar;

    // 角色：user 或 admin
    private String role;

    // 状态：active, inactive, banned
    private String status;

    // 创建时间
    private Date createTime;

    // 最后登录时间
    private Date lastLogin;

    private String securityQuestion;
    private String securityAnswer;


    // Getter 和 Setter 方法
    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getAvatar() {
        return avatar;
    }

    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getLastLogin() {
        return lastLogin;
    }

    public void setLastLogin(Date lastLogin) {
        this.lastLogin = lastLogin;
    }

    public String getSecurityQuestion() {
        return securityQuestion;
    }

    public void setSecurityQuestion(String securityQuestion) {
        this.securityQuestion = securityQuestion;
    }

    public String getSecurityAnswer() {
        return securityAnswer;
    }

    public void setSecurityAnswer(String securityAnswer) {
        this.securityAnswer = securityAnswer;
    }

    @Override
    public String toString() {
        return "User{" +
                "userId=" + userId +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", role='" + role + '\'' +
                ", status='" + status + '\'' +
                '}';
    }

    // 构造方法
    public User() {
        // 设置默认值
        this.avatar = "uploads/avatars/1.png";
        this.role = "user";
        this.status = "active";
        this.createTime = new Date();
    }

    public User(String username, String password, String email) {
        this();
        this.username = username;
        this.password = password;
        this.email = email;
    }


    public String getFormattedCreateTime() {
        if (createTime == null) return "未记录";
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(createTime);
    }

    public String getFormattedLastLogin() {
        if (lastLogin == null) return "从未登录";
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(lastLogin);
    }




}