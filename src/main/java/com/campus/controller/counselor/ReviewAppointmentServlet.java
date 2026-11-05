package com.campus.controller.counselor;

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

@WebServlet("/counselor/appointment/review")
public class ReviewAppointmentServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        String action = WebUtil.trim(request.getParameter("action"));
        String note = WebUtil.trim(request.getParameter("reviewNote"));
        String status = "approve".equals(action) ? "APPROVED" : "REJECTED";

        if (!"approve".equals(action) && !"reject".equals(action)) {
            flash(request, "Error", "无效的审核操作");
        } else if (note.length() > 500) {
            flash(request, "Error", "审核说明不能超过 500 个字");
        } else {
            try {
                Appointment appointment = appointmentDAO.findDetailsById(appointmentId);
                boolean reviewed = appointmentDAO.review(appointmentId, user.getId(), status, note);
                if (reviewed && appointment != null) {
                    notificationService.notifyUser(
                            appointment.getStudentId(),
                            "REVIEW",
                            "approve".equals(action) ? "预约已确认" : "预约未通过",
                            user.getRealName() + " 已" + ("approve".equals(action) ? "确认" : "退回")
                                    + "你 " + appointment.getAppointmentDate() + " " + appointment.getTimeSlot() + " 的预约。",
                            "/student/appointments");
                }
                flash(request, reviewed ? "Success" : "Error",
                        reviewed ? ("approve".equals(action) ? "预约已确认" : "预约已退回")
                                : "该预约状态已变化，请刷新后重试");
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/counselor/appointments");
    }
}
