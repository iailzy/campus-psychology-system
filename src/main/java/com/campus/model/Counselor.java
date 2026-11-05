package com.campus.model;

public class Counselor {
    private long id;
    private String realName;
    private String title;
    private String specialties;
    private String introduction;
    private String office;
    private int experienceYears;
    private String avatarTone;
    private String availableWeekdays;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getSpecialties() {
        return specialties;
    }

    public void setSpecialties(String specialties) {
        this.specialties = specialties;
    }

    public String getIntroduction() {
        return introduction;
    }

    public void setIntroduction(String introduction) {
        this.introduction = introduction;
    }

    public String getOffice() {
        return office;
    }

    public void setOffice(String office) {
        this.office = office;
    }

    public int getExperienceYears() {
        return experienceYears;
    }

    public void setExperienceYears(int experienceYears) {
        this.experienceYears = experienceYears;
    }

    public String getAvatarTone() {
        return avatarTone;
    }

    public void setAvatarTone(String avatarTone) {
        this.avatarTone = avatarTone;
    }

    public String getAvailableWeekdays() {
        return availableWeekdays;
    }

    public void setAvailableWeekdays(String availableWeekdays) {
        this.availableWeekdays = availableWeekdays;
    }

    public String getDisplayInitial() {
        return realName == null || realName.isBlank() ? "心" : realName.substring(0, 1);
    }

    public String[] getSpecialtyTags() {
        if (specialties == null || specialties.isBlank()) {
            return new String[0];
        }
        return specialties.split("\\s*·\\s*");
    }
}
