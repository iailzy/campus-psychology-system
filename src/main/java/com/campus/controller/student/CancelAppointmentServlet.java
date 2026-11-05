package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.model.Appointment;
import com.campus.model.User;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/appointment/cancel")
public class CancelAppointmentServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        try {
            Appointment appointment = appointmentDAO.findDetailsById(appointmentId);
            boolean cancelled = appointmentDAO.cancel(appointmentId, user.getId());
            if (cancelled && appointment != null) {
                notificationService.notifyUser(
                        appointment.getCounselorId(),
                        "APPOINTMENT",
                        "学生取消了预约",
                        user.getRealName() + " 取消了 " + appointment.getAppointmentDate()
                                + " " + appointment.getTimeSlot() + " 的咨询预约。",
                        "/counselor/appointments");
            }
            flash(request, cancelled ? "Success" : "Error",
                    cancelled ? "预约已取消" : "该预约当前无法取消");
            redirect(request, response, "/student/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
