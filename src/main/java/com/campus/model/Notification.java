package com.campus.model;

public class Notification {
    private long id;
    private String type;
    private String title;
    private String content;
    private String link;
    private boolean read;
    private String createdAt;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getLink() {
        return link;
    }

    public void setLink(String link) {
        this.link = link;
    }

    public boolean isRead() {
        return read;
    }

    public void setRead(boolean read) {
        this.read = read;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getTypeLabel() {
        return switch (type == null ? "" : type) {
            case "APPOINTMENT" -> "预约";
            case "REVIEW" -> "审核";
            case "RECORD" -> "咨询记录";
            case "FEEDBACK" -> "服务评价";
            case "TREEHOLE" -> "树洞";
            case "ASSESSMENT" -> "心理测评";
            case "WELCOME" -> "欢迎";
            default -> "系统";
        };
    }

    public String getIcon() {
        return switch (type == null ? "" : type) {
            case "APPOINTMENT" -> "calendar-check";
            case "REVIEW" -> "clipboard-check";
            case "RECORD" -> "notebook-pen";
            case "FEEDBACK" -> "star";
            case "TREEHOLE" -> "trees";
            case "ASSESSMENT" -> "clipboard-heart";
            case "WELCOME" -> "sprout";
            default -> "bell";
        };
    }
}
