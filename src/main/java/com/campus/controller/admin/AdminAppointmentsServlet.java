package com.campus.controller.admin;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/appointments")
public class AdminAppointmentsServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("appointments", appointmentDAO.findAll());
            request.setAttribute("pageTitle", "预约总览");
            request.setAttribute("pageKicker", "服务运行");
            request.setAttribute("activeNav", "appointments");
            view(request, response, "admin/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
