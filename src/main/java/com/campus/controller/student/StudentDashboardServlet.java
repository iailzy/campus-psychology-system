package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.CounselorDAO;
import com.campus.dao.DashboardDAO;
import com.campus.dao.TreeHoleDAO;
import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/dashboard")
public class StudentDashboardServlet extends BaseServlet {
    private final DashboardDAO dashboardDAO = new DashboardDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final CounselorDAO counselorDAO = new CounselorDAO();
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("stats", dashboardDAO.studentStats(user.getId()));
            request.setAttribute("upcoming", appointmentDAO.findUpcomingForStudent(user.getId()));
            request.setAttribute("counselors", counselorDAO.findActive());
            request.setAttribute("recentPosts", treeHoleDAO.findRecentApproved(2));
            request.setAttribute("pageTitle", "今天，也照顾好自己");
            request.setAttribute("pageKicker", "学生空间");
            request.setAttribute("activeNav", "dashboard");
            view(request, response, "student/dashboard");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
