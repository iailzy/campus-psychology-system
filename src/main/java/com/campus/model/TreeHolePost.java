package com.campus.model;

import java.util.ArrayList;
import java.util.List;

public class TreeHolePost {
    private long id;
    private String content;
    private String mood;
    private String status;
    private int supportCount;
    private int replyCount;
    private String createdAt;
    private String alias;
    private List<TreeHoleReply> replies = new ArrayList<>();

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getMood() {
        return mood;
    }

    public void setMood(String mood) {
        this.mood = mood;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getSupportCount() {
        return supportCount;
    }

    public void setSupportCount(int supportCount) {
        this.supportCount = supportCount;
    }

    public int getReplyCount() {
        return replyCount;
    }

    public void setReplyCount(int replyCount) {
        this.replyCount = replyCount;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getAlias() {
        return alias;
    }

    public void setAlias(String alias) {
        this.alias = alias;
    }

    public List<TreeHoleReply> getReplies() {
        return replies;
    }

    public void setReplies(List<TreeHoleReply> replies) {
        this.replies = replies;
    }

    public String getStatusLabel() {
        return switch (status == null ? "" : status) {
            case "PENDING" -> "待审核";
            case "APPROVED" -> "已发布";
            case "REJECTED" -> "未通过";
            default -> status;
        };
    }

    public String getStatusCss() {
        return switch (status == null ? "" : status) {
            case "PENDING" -> "pending";
            case "APPROVED" -> "approved";
            case "REJECTED" -> "rejected";
            default -> "pending";
        };
    }
}
