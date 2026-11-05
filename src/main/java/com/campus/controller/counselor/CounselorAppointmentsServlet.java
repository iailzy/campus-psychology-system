package com.campus.controller.counselor;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.CounselingRecordDAO;
import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/counselor/appointments")
public class CounselorAppointmentsServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final CounselingRecordDAO recordDAO = new CounselingRecordDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("appointments", appointmentDAO.findForCounselor(user.getId()));
            request.setAttribute("records", recordDAO.findForCounselor(user.getId()));
            request.setAttribute("pageTitle", "预约与日程");
            request.setAttribute("pageKicker", "咨询工作台");
            request.setAttribute("activeNav", "appointments");
            view(request, response, "counselor/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
