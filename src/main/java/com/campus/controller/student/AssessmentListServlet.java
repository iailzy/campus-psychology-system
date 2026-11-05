package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AssessmentDAO;
import com.campus.model.User;
import com.campus.service.AssessmentCatalog;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/assessments")
public class AssessmentListServlet extends BaseServlet {
    private final AssessmentDAO assessmentDAO = new AssessmentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("definitions", AssessmentCatalog.definitions().values());
            request.setAttribute("assessments", assessmentDAO.findByStudent(user.getId()));
            request.setAttribute("pageTitle", "了解此刻的状态");
            request.setAttribute("pageKicker", "心理测评");
            request.setAttribute("activeNav", "assessments");
            view(request, response, "student/assessments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
