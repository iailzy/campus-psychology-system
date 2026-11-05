package com.campus.service;

import java.util.LinkedHashMap;
import java.util.Map;

public final class AssessmentCatalog {
    public record Definition(String type, String title, String subtitle, String description,
                             int maxScore, String[] questions) {
    }

    public record Evaluation(int score, String riskLevel, boolean needsFollowUp) {
    }

    public static final String[] OPTIONS = {
            "完全没有", "有几天", "一半以上时间", "几乎每天"
    };

    private static final Map<String, Definition> DEFINITIONS = new LinkedHashMap<>();

    static {
        DEFINITIONS.put("PHQ9", new Definition(
                "PHQ9",
                "PHQ-9 情绪筛查",
                "过去两周的感受",
                "用于初步了解低落、兴趣减退、睡眠和精力等状态。结果不构成医学诊断。",
                27,
                new String[]{
                        "做事时提不起劲或没有兴趣",
                        "感到心情低落、沮丧或绝望",
                        "入睡困难、睡不安稳或睡眠过多",
                        "感觉疲倦或没有活力",
                        "食欲不振或吃得太多",
                        "对自己感到失望，或觉得自己很失败",
                        "难以集中注意力，例如阅读或学习时",
                        "动作或说话明显迟缓，或烦躁不安、动来动去",
                        "有不如死掉或用某种方式伤害自己的念头"
                }
        ));
        DEFINITIONS.put("GAD7", new Definition(
                "GAD7",
                "GAD-7 焦虑筛查",
                "过去两周的感受",
                "用于初步了解紧张、担忧、难以放松和烦躁等状态。结果不构成医学诊断。",
                21,
                new String[]{
                        "感到紧张、焦虑或急切",
                        "不能停止或控制担忧",
                        "对各种各样的事情担忧过多",
                        "很难放松下来",
                        "由于不安而难以静坐",
                        "容易烦恼或急躁",
                        "感到似乎将有可怕的事情发生而害怕"
                }
        ));
    }

    private AssessmentCatalog() {
    }

    public static Map<String, Definition> definitions() {
        return DEFINITIONS;
    }

    public static Definition find(String type) {
        return DEFINITIONS.get(type);
    }

    public static Evaluation evaluate(String type, int[] answers) {
        Definition definition = find(type);
        if (definition == null || answers == null || answers.length != definition.questions().length) {
            throw new IllegalArgumentException("Invalid assessment answers");
        }
        int score = 0;
        for (int answer : answers) {
            if (answer < 0 || answer > 3) {
                throw new IllegalArgumentException("Assessment answer out of range");
            }
            score += answer;
        }

        boolean needsFollowUp = "PHQ9".equals(type) && answers[8] > 0;
        String risk;
        if ("PHQ9".equals(type)) {
            if (score <= 4) {
                risk = "MINIMAL";
            } else if (score <= 9) {
                risk = "MILD";
            } else if (score <= 14) {
                risk = "MODERATE";
            } else if (score <= 19) {
                risk = "HIGH";
            } else {
                risk = "SEVERE";
            }
        } else {
            if (score <= 4) {
                risk = "MINIMAL";
            } else if (score <= 9) {
                risk = "MILD";
            } else if (score <= 14) {
                risk = "MODERATE";
            } else {
                risk = "SEVERE";
            }
        }
        if (needsFollowUp) {
            risk = "SEVERE";
        }
        return new Evaluation(score, risk, needsFollowUp);
    }
}
