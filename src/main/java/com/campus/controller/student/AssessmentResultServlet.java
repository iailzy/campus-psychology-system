package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AssessmentDAO;
import com.campus.model.Assessment;
import com.campus.model.User;
import com.campus.service.AssessmentCatalog;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/assessment/result")
public class AssessmentResultServlet extends BaseServlet {
    private final AssessmentDAO assessmentDAO = new AssessmentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long assessmentId = WebUtil.longParam(request, "id");
        try {
            Assessment assessment = assessmentDAO.findForStudent(assessmentId, user.getId());
            if (assessment == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("assessment", assessment);
            request.setAttribute("definition", AssessmentCatalog.find(assessment.getType()));
            request.setAttribute("options", AssessmentCatalog.OPTIONS);
            request.setAttribute("pageTitle", "测评结果");
            request.setAttribute("pageKicker", "了解此刻的状态");
            request.setAttribute("activeNav", "assessments");
            view(request, response, "student/assessment-result");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
