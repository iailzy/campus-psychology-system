package com.campus.model;

public class DashboardStats {
    private int totalStudents;
    private int totalCounselors;
    private int totalAppointments;
    private int pendingAppointments;
    private int completedAppointments;
    private int postedTreeHoles;
    private int pendingTreeHoles;
    private int activeToday;
    private int upcomingAppointments;
    private int todayAppointments;
    private int treeHoleReplies;
    private int supportCount;
    private double averageRating;
    private int highRiskAssessments;

    public int getTotalStudents() {
        return totalStudents;
    }

    public void setTotalStudents(int totalStudents) {
        this.totalStudents = totalStudents;
    }

    public int getTotalCounselors() {
        return totalCounselors;
    }

    public void setTotalCounselors(int totalCounselors) {
        this.totalCounselors = totalCounselors;
    }

    public int getTotalAppointments() {
        return totalAppointments;
    }

    public void setTotalAppointments(int totalAppointments) {
        this.totalAppointments = totalAppointments;
    }

    public int getPendingAppointments() {
        return pendingAppointments;
    }

    public void setPendingAppointments(int pendingAppointments) {
        this.pendingAppointments = pendingAppointments;
    }

    public int getCompletedAppointments() {
        return completedAppointments;
    }

    public void setCompletedAppointments(int completedAppointments) {
        this.completedAppointments = completedAppointments;
    }

    public int getPostedTreeHoles() {
        return postedTreeHoles;
    }

    public void setPostedTreeHoles(int postedTreeHoles) {
        this.postedTreeHoles = postedTreeHoles;
    }

    public int getPendingTreeHoles() {
        return pendingTreeHoles;
    }

    public void setPendingTreeHoles(int pendingTreeHoles) {
        this.pendingTreeHoles = pendingTreeHoles;
    }

    public int getActiveToday() {
        return activeToday;
    }

    public void setActiveToday(int activeToday) {
        this.activeToday = activeToday;
    }

    public int getUpcomingAppointments() {
        return upcomingAppointments;
    }

    public void setUpcomingAppointments(int upcomingAppointments) {
        this.upcomingAppointments = upcomingAppointments;
    }

    public int getTodayAppointments() {
        return todayAppointments;
    }

    public void setTodayAppointments(int todayAppointments) {
        this.todayAppointments = todayAppointments;
    }

    public int getTreeHoleReplies() {
        return treeHoleReplies;
    }

    public void setTreeHoleReplies(int treeHoleReplies) {
        this.treeHoleReplies = treeHoleReplies;
    }

    public int getSupportCount() {
        return supportCount;
    }

    public void setSupportCount(int supportCount) {
        this.supportCount = supportCount;
    }

    public double getAverageRating() {
        return averageRating;
    }

    public void setAverageRating(double averageRating) {
        this.averageRating = averageRating;
    }

    public String getAverageRatingText() {
        return averageRating <= 0 ? "暂无" : String.format(java.util.Locale.ROOT, "%.1f", averageRating);
    }

    public int getHighRiskAssessments() {
        return highRiskAssessments;
    }

    public void setHighRiskAssessments(int highRiskAssessments) {
        this.highRiskAssessments = highRiskAssessments;
    }
}
