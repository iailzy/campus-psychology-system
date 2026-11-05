package com.campus.controller.counselor;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.CounselingRecordDAO;
import com.campus.model.Appointment;
import com.campus.model.CounselingRecord;
import com.campus.model.User;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/counselor/record")
public class CounselingRecordServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final CounselingRecordDAO recordDAO = new CounselingRecordDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        try {
            Appointment appointment = appointmentDAO.findForRecord(appointmentId, user.getId());
            if (appointment == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            CounselingRecord record = recordDAO.findByAppointment(appointmentId, user.getId());
            request.setAttribute("appointment", appointment);
            request.setAttribute("record", record);
            request.setAttribute("pageTitle", record == null ? "填写咨询记录" : "完善咨询记录");
            request.setAttribute("pageKicker", "仅咨询师可见的完整记录");
            request.setAttribute("activeNav", "appointments");
            view(request, response, "counselor/record");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long appointmentId = WebUtil.longParam(request, "appointmentId");
        String summary = WebUtil.trim(request.getParameter("summary"));
        String assessment = WebUtil.trim(request.getParameter("assessment"));
        String suggestion = WebUtil.trim(request.getParameter("suggestion"));
        String followUp = WebUtil.trim(request.getParameter("followUp"));
        boolean visibleToStudent = request.getParameter("visibleToStudent") != null;

        if (summary.length() < 10 || summary.length() > 1200
                || assessment.length() > 1200 || suggestion.length() > 1200 || followUp.length() > 600) {
            flash(request, "Error", "请检查咨询记录内容，摘要至少 10 个字");
            redirect(request, response, "/counselor/record?appointmentId=" + appointmentId);
            return;
        }

        try {
            boolean saved = recordDAO.saveAndComplete(
                    appointmentId, user.getId(), summary, assessment, suggestion, followUp, visibleToStudent);
            if (!saved) {
                flash(request, "Error", "该预约无法填写记录，请确认状态后重试");
            } else {
                Appointment appointment = appointmentDAO.findDetailsById(appointmentId);
                if (appointment != null) {
                    notificationService.notifyUser(
                            appointment.getStudentId(),
                            "RECORD",
                            "咨询记录已更新",
                            "你的咨询记录已由 " + user.getRealName() + " 咨询师更新。",
                            "/student/records");
                }
                flash(request, "Success", "咨询记录已保存，本次咨询已完成");
            }
            redirect(request, response, "/counselor/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
