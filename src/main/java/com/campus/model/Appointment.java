package com.campus.model;

public class Appointment {
    private long id;
    private long studentId;
    private String studentName;
    private String studentNo;
    private long counselorId;
    private String counselorName;
    private String appointmentDate;
    private String timeSlot;
    private String reason;
    private String status;
    private String reviewNote;
    private String createdAt;
    private Long recordId;
    private Long feedbackId;
    private Integer feedbackRating;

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

    public String getStudentNo() {
        return studentNo;
    }

    public void setStudentNo(String studentNo) {
        this.studentNo = studentNo;
    }

    public long getCounselorId() {
        return counselorId;
    }

    public void setCounselorId(long counselorId) {
        this.counselorId = counselorId;
    }

    public String getCounselorName() {
        return counselorName;
    }

    public void setCounselorName(String counselorName) {
        this.counselorName = counselorName;
    }

    public String getAppointmentDate() {
        return appointmentDate;
    }

    public void setAppointmentDate(String appointmentDate) {
        this.appointmentDate = appointmentDate;
    }

    public String getTimeSlot() {
        return timeSlot;
    }

    public void setTimeSlot(String timeSlot) {
        this.timeSlot = timeSlot;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getReviewNote() {
        return reviewNote;
    }

    public void setReviewNote(String reviewNote) {
        this.reviewNote = reviewNote;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public Long getRecordId() {
        return recordId;
    }

    public void setRecordId(Long recordId) {
        this.recordId = recordId;
    }

    public Long getFeedbackId() {
        return feedbackId;
    }

    public void setFeedbackId(Long feedbackId) {
        this.feedbackId = feedbackId;
    }

    public Integer getFeedbackRating() {
        return feedbackRating;
    }

    public void setFeedbackRating(Integer feedbackRating) {
        this.feedbackRating = feedbackRating;
    }

    public String getStatusLabel() {
        return switch (status == null ? "" : status) {
            case "PENDING" -> "待审核";
            case "APPROVED" -> "已确认";
            case "REJECTED" -> "未通过";
            case "COMPLETED" -> "已完成";
            case "CANCELLED" -> "已取消";
            default -> status;
        };
    }

    public String getStatusCss() {
        return switch (status == null ? "" : status) {
            case "PENDING" -> "pending";
            case "APPROVED" -> "approved";
            case "REJECTED" -> "rejected";
            case "COMPLETED" -> "completed";
            case "CANCELLED" -> "cancelled";
            default -> "pending";
        };
    }

    public String getDateLabel() {
        if (appointmentDate == null || appointmentDate.length() < 10) {
            return appointmentDate;
        }
        String month = appointmentDate.substring(5, 7);
        String day = appointmentDate.substring(8, 10);
        return month + "月" + day + "日";
    }

    public String getDateIso() {
        return appointmentDate;
    }

    public boolean isActive() {
        return "PENDING".equals(status) || "APPROVED".equals(status);
    }

    public boolean isCompleted() {
        return "COMPLETED".equals(status);
    }

    public boolean isHasFeedback() {
        return feedbackId != null;
    }
}
