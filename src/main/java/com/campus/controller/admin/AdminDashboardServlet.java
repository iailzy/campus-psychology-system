package com.campus.controller.admin;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.DashboardDAO;
import com.campus.dao.TreeHoleDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends BaseServlet {
    private final DashboardDAO dashboardDAO = new DashboardDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("stats", dashboardDAO.adminStats());
            request.setAttribute("recentAppointments", appointmentDAO.findRecent(6));
            request.setAttribute("pendingPosts", treeHoleDAO.findByStatus("PENDING"));
            request.setAttribute("todayLabel", LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy年M月d日")));
            request.setAttribute("pageTitle", "校园心理服务概览");
            request.setAttribute("pageKicker", "管理中心");
            request.setAttribute("activeNav", "dashboard");
            view(request, response, "admin/dashboard");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
