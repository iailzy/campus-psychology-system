package com.campus.model;

import java.util.ArrayList;
import java.util.List;

public class Assessment {
    private long id;
    private long studentId;
    private String studentName;
    private String type;
    private int score;
    private String riskLevel;
    private boolean needsFollowUp;
    private String followUpStatus;
    private String followUpNote;
    private Long assignedCounselorId;
    private String assignedCounselorName;
    private String createdAt;
    private List<Integer> answers = new ArrayList<>();

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getStudentId() {
        return studentId;
    }

    public void setStudentId(long studentId) {
        this.studentId = studentId;
    }

    public String getStudentName() {
        return studentName;
    }

    public void setStudentName(String studentName) {
        this.studentName = studentName;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    public String getRiskLevel() {
        return riskLevel;
    }

    public void setRiskLevel(String riskLevel) {
        this.riskLevel = riskLevel;
    }

    public boolean isNeedsFollowUp() {
        return needsFollowUp;
    }

    public void setNeedsFollowUp(boolean needsFollowUp) {
        this.needsFollowUp = needsFollowUp;
    }

    public String getFollowUpStatus() {
        return followUpStatus;
    }

    public void setFollowUpStatus(String followUpStatus) {
        this.followUpStatus = followUpStatus;
    }

    public String getFollowUpNote() {
        return followUpNote;
    }

    public void setFollowUpNote(String followUpNote) {
        this.followUpNote = followUpNote;
    }

    public Long getAssignedCounselorId() {
        return assignedCounselorId;
    }

    public void setAssignedCounselorId(Long assignedCounselorId) {
        this.assignedCounselorId = assignedCounselorId;
    }

    public String getAssignedCounselorName() {
        return assignedCounselorName;
    }

    public void setAssignedCounselorName(String assignedCounselorName) {
        this.assignedCounselorName = assignedCounselorName;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public List<Integer> getAnswers() {
        return answers;
    }

    public void setAnswers(List<Integer> answers) {
        this.answers = answers;
    }

    public String getTypeLabel() {
        return "GAD7".equals(type) ? "GAD-7 焦虑筛查" : "PHQ-9 情绪筛查";
    }

    public int getMaxScore() {
        return "GAD7".equals(type) ? 21 : 27;
    }

    public String getRiskLabel() {
        return switch (riskLevel == null ? "" : riskLevel) {
            case "MINIMAL" -> "无明显困扰";
            case "MILD" -> "轻度困扰";
            case "MODERATE" -> "中度困扰";
            case "HIGH" -> "偏高困扰";
            case "SEVERE" -> "严重困扰";
            default -> "待评估";
        };
    }

    public String getRiskCss() {
        return switch (riskLevel == null ? "" : riskLevel) {
            case "MINIMAL" -> "approved";
            case "MILD" -> "pending";
            case "MODERATE" -> "moderate";
            case "HIGH", "SEVERE" -> "rejected";
            default -> "pending";
        };
    }

    public boolean isHighRisk() {
        return "HIGH".equals(riskLevel) || "SEVERE".equals(riskLevel) || needsFollowUp;
    }

    public String getFollowUpLabel() {
        return switch (followUpStatus == null ? "PENDING" : followUpStatus) {
            case "CONTACTED" -> "已联系";
            case "BOOKED" -> "已预约";
            case "CLOSED" -> "已结案";
            default -> "待跟进";
        };
    }

    public String getFollowUpCss() {
        return switch (followUpStatus == null ? "PENDING" : followUpStatus) {
            case "CONTACTED" -> "pending";
            case "BOOKED" -> "approved";
            case "CLOSED" -> "completed";
            default -> "moderate";
        };
    }
}
