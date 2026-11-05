package com.campus.model;

import com.campus.util.GenderUtil;

import java.io.Serializable;

public class User implements Serializable {
    private long id;
    private String username;
    private String realName;
    private String role;
    private String studentNo;
    private String college;
    private String phone;
    private String gender;
    private String bio;
    private String status;
    private int sessionVersion;
    private String createdAt;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getStudentNo() {
        return studentNo;
    }

    public void setStudentNo(String studentNo) {
        this.studentNo = studentNo;
    }

    public String getCollege() {
        return college;
    }

    public void setCollege(String college) {
        this.college = college;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getGenderLabel() {
        return GenderUtil.label(gender);
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getSessionVersion() {
        return sessionVersion;
    }

    public void setSessionVersion(int sessionVersion) {
        this.sessionVersion = sessionVersion;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getRoleLabel() {
        return switch (role == null ? "" : role) {
            case "STUDENT" -> "学生";
            case "COUNSELOR" -> "咨询师";
            case "ADMIN" -> "管理员";
            default -> role;
        };
    }

    public String getDisplayInitial() {
        return realName == null || realName.isBlank() ? "心" : realName.substring(0, 1);
    }

    public String getAvatarTone() {
        return switch (role == null ? "" : role) {
            case "COUNSELOR" -> "apricot";
            case "ADMIN" -> "sky";
            default -> "sage";
        };
    }

    public boolean isStudent() {
        return "STUDENT".equals(role);
    }

    public boolean isCounselor() {
        return "COUNSELOR".equals(role);
    }

    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }
}
