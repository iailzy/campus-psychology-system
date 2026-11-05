package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.AppointmentFeedbackDAO;
import com.campus.model.Appointment;
import com.campus.model.AppointmentFeedback;
import com.campus.model.User;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/feedback")
public class FeedbackServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final AppointmentFeedbackDAO feedbackDAO = new AppointmentFeedbackDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        try {
            Appointment appointment = appointmentDAO.findForStudent(appointmentId, user.getId());
            if (appointment == null || !appointment.isCompleted()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            AppointmentFeedback feedback = feedbackDAO.findByAppointment(appointmentId, user.getId());
            request.setAttribute("appointment", appointment);
            request.setAttribute("feedback", feedback);
            request.setAttribute("pageTitle", feedback == null ? "评价本次咨询" : "查看咨询评价");
            request.setAttribute("pageKicker", "服务反馈");
            request.setAttribute("activeNav", "appointments");
            view(request, response, "student/feedback");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        int rating;
        try {
            rating = Integer.parseInt(WebUtil.trim(request.getParameter("rating")));
        } catch (NumberFormatException exception) {
            rating = 0;
        }
        String comment = WebUtil.trim(request.getParameter("comment"));
        String returnUrl = "/student/feedback?appointmentId=" + appointmentId;

        if (rating < 1 || rating > 5) {
            flash(request, "Error", "请选择 1-5 星满意度");
            redirect(request, response, returnUrl);
            return;
        }
        if (comment.length() > 1000) {
            flash(request, "Error", "评价内容不能超过 1000 个字");
            redirect(request, response, returnUrl);
            return;
        }

        try {
            Appointment appointment = appointmentDAO.findForStudent(appointmentId, user.getId());
            if (appointment == null || !appointment.isCompleted()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            boolean saved = feedbackDAO.saveOrUpdate(appointmentId, user.getId(), rating, comment);
            if (saved) {
                notificationService.notifyUser(
                        appointment.getCounselorId(),
                        "FEEDBACK",
                        "收到新的咨询评价",
                        user.getRealName() + " 对 " + appointment.getAppointmentDate() + " 的咨询给出了 "
                                + rating + " 星评价。",
                        "/counselor/appointments");
            }
            flash(request, saved ? "Success" : "Error",
                    saved ? "感谢你的反馈，这会帮助我们持续改进服务" : "评价提交失败，请稍后重试");
            redirect(request, response, "/student/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
