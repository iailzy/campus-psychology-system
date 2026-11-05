package com.campus.controller.counselor;

import com.campus.controller.BaseServlet;
import com.campus.dao.AssessmentDAO;
import com.campus.model.Assessment;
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
import java.util.Set;

@WebServlet("/counselor/assessments")
public class CounselorAssessmentsServlet extends BaseServlet {
    private final AssessmentDAO assessmentDAO = new AssessmentDAO();
    private final NotificationService notificationService = new NotificationService();
    private static final Set<String> FOLLOW_UP_STATUSES = Set.of(
            "PENDING", "CONTACTED", "BOOKED", "CLOSED"
    );

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        long assessmentId = WebUtil.longParam(request, "id");
        try {
            Assessment selected = assessmentId > 0
                    ? assessmentDAO.findForCounselor(assessmentId)
                    : null;
            request.setAttribute("assessments", assessmentDAO.findAllForCounselor());
            request.setAttribute("selected", selected);
            if (selected != null) {
                request.setAttribute("definition", AssessmentCatalog.find(selected.getType()));
                request.setAttribute("options", AssessmentCatalog.OPTIONS);
            }
            request.setAttribute("pageTitle", "测评风险关注");
            request.setAttribute("pageKicker", "学生心理测评");
            request.setAttribute("activeNav", "assessments");
            view(request, response, "counselor/assessments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long assessmentId = WebUtil.longParam(request, "assessmentId");
        String followUpStatus = WebUtil.trim(request.getParameter("followUpStatus"));
        String followUpNote = WebUtil.trim(request.getParameter("followUpNote"));

        if (!FOLLOW_UP_STATUSES.contains(followUpStatus)) {
            flash(request, "Error", "无效的跟进状态");
        } else if (followUpNote.length() > 600) {
            flash(request, "Error", "跟进备注不能超过 600 个字");
        } else {
            try {
                Assessment assessment = assessmentDAO.findForCounselor(assessmentId);
                boolean updated = assessment != null && assessmentDAO.updateFollowUp(
                        assessmentId, user.getId(), followUpStatus, followUpNote);
                if (updated && assessment != null) {
                    notificationService.notifyUser(
                            assessment.getStudentId(),
                            "ASSESSMENT",
                            "心理中心已更新你的测评跟进",
                            user.getRealName() + " 咨询师已将跟进状态更新为"
                                    + followUpLabel(followUpStatus) + "。",
                            "/student/assessment/result?id=" + assessmentId);
                    flash(request, "Success", "测评跟进状态已更新");
                } else {
                    flash(request, "Error", "测评记录不存在或更新失败");
                }
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/counselor/assessments?id=" + assessmentId);
    }

    private String followUpLabel(String status) {
        return switch (status) {
            case "CONTACTED" -> "已联系";
            case "BOOKED" -> "已预约";
            case "CLOSED" -> "已结案";
            default -> "待跟进";
        };
    }
}
