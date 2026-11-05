package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AssessmentDAO;
import com.campus.model.User;
import com.campus.service.AssessmentCatalog;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@WebServlet("/student/assessment")
public class AssessmentServlet extends BaseServlet {
    private final AssessmentDAO assessmentDAO = new AssessmentDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String type = WebUtil.trim(request.getParameter("type"));
        AssessmentCatalog.Definition definition = AssessmentCatalog.find(type);
        if (definition == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        showForm(request, response, definition);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        String type = WebUtil.trim(request.getParameter("type"));
        AssessmentCatalog.Definition definition = AssessmentCatalog.find(type);
        if (definition == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        int[] answers = new int[definition.questions().length];
        Arrays.fill(answers, -1);
        String error = null;
        for (int index = 0; index < answers.length; index++) {
            String value = WebUtil.trim(request.getParameter("q" + (index + 1)));
            try {
                answers[index] = Integer.parseInt(value);
                if (answers[index] < 0 || answers[index] > 3) {
                    error = "请完成全部题目后再提交";
                    break;
                }
            } catch (NumberFormatException exception) {
                error = "请完成全部题目后再提交";
                break;
            }
        }
        if (request.getParameter("consent") == null) {
            error = "请先阅读并同意测评说明";
        }
        if (error != null) {
            List<Integer> selectedAnswers = new ArrayList<>();
            for (int answer : answers) {
                selectedAnswers.add(answer);
            }
            request.setAttribute("error", error);
            request.setAttribute("selectedAnswers", selectedAnswers);
            showForm(request, response, definition);
            return;
        }

        try {
            AssessmentCatalog.Evaluation evaluation = AssessmentCatalog.evaluate(type, answers);
            long assessmentId = assessmentDAO.create(
                    user.getId(), type, evaluation.score(), evaluation.riskLevel(),
                    evaluation.needsFollowUp(), answers);
            if (assessmentId < 0) {
                throw new SQLException("Assessment could not be created");
            }
            if ("HIGH".equals(evaluation.riskLevel()) || "SEVERE".equals(evaluation.riskLevel())) {
                notificationService.notifyRole(
                        "COUNSELOR",
                        "ASSESSMENT",
                        "高风险测评待关注",
                        user.getRealName() + " 完成了 " + definition.title()
                                + "，风险等级为" + riskLabel(evaluation.riskLevel()) + "。",
                        "/counselor/assessments?id=" + assessmentId);
                notificationService.notifyRole(
                        "ADMIN",
                        "ASSESSMENT",
                        "出现高风险心理测评",
                        user.getRealName() + " 的 " + definition.title() + " 结果需要关注。",
                        "/admin/dashboard");
                notificationService.notifyUser(
                        user.getId(),
                        "ASSESSMENT",
                        "请优先照顾自己的安全",
                        "本次测评显示你正在经历较明显的困扰。请联系心理中心或拨打心理援助热线。",
                        "/student/assessment/result?id=" + assessmentId);
            }
            redirect(request, response, "/student/assessment/result?id=" + assessmentId);
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response,
                          AssessmentCatalog.Definition definition) throws ServletException, IOException {
        request.setAttribute("definition", definition);
        request.setAttribute("options", AssessmentCatalog.OPTIONS);
        request.setAttribute("pageTitle", definition.title());
        request.setAttribute("pageKicker", "了解此刻的状态");
        request.setAttribute("activeNav", "assessments");
        view(request, response, "student/assessment-form");
    }

    private String riskLabel(String riskLevel) {
        return switch (riskLevel) {
            case "MODERATE" -> "中度";
            case "HIGH" -> "偏高";
            case "SEVERE" -> "严重";
            default -> "需要关注";
        };
    }
}
