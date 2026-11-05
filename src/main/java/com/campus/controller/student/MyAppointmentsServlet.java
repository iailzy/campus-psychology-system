package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/appointments")
public class MyAppointmentsServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("appointments", appointmentDAO.findForStudent(user.getId()));
            request.setAttribute("pageTitle", "我的预约");
            request.setAttribute("pageKicker", "预约记录");
            request.setAttribute("activeNav", "appointments");
            view(request, response, "student/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
