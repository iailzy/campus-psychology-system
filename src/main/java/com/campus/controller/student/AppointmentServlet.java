package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.CounselorDAO;
import com.campus.model.User;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Set;

@WebServlet("/student/appointment")
public class AppointmentServlet extends BaseServlet {
    private static final Set<String> TIME_SLOTS = Set.of("09:00", "10:30", "14:00", "15:30", "19:00");

    private final CounselorDAO counselorDAO = new CounselorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("counselors", counselorDAO.findActive());
            request.setAttribute("timeSlots", TIME_SLOTS);
            request.setAttribute("pageTitle", "预约一次认真倾听");
            request.setAttribute("pageKicker", "心理咨询预约");
            request.setAttribute("activeNav", "appointment");
            view(request, response, "student/appointment");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long counselorId = WebUtil.longParam(request, "counselorId");
        String dateText = WebUtil.trim(request.getParameter("appointmentDate"));
        String timeSlot = WebUtil.trim(request.getParameter("timeSlot"));
        String reason = WebUtil.trim(request.getParameter("reason"));

        String error = validate(counselorId, dateText, timeSlot, reason);
        if (error != null) {
            flash(request, "Error", error);
            redirect(request, response, "/student/appointment");
            return;
        }

        try {
            if (counselorDAO.findActiveById(counselorId) == null) {
                flash(request, "Error", "该咨询师当前不可预约");
                redirect(request, response, "/student/appointment");
                return;
            }
            boolean created = appointmentDAO.create(
                    user.getId(), counselorId, LocalDate.parse(dateText), timeSlot, reason);
            if (!created) {
                flash(request, "Error", "这个时间刚刚被预约了，请选择其他时段");
            } else {
                notificationService.notifyUser(
                        counselorId,
                        "APPOINTMENT",
                        "新的预约申请",
                        user.getRealName() + " 提交了 " + dateText + " " + timeSlot + " 的咨询预约。",
                        "/counselor/appointments");
                flash(request, "Success", "预约已提交，请耐心等待咨询师确认");
            }
            redirect(request, response, "/student/appointments");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    private String validate(long counselorId, String dateText, String timeSlot, String reason) {
        if (counselorId <= 0) {
            return "请选择一位咨询师";
        }
        if (!TIME_SLOTS.contains(timeSlot)) {
            return "请选择有效的咨询时段";
        }
        LocalDate date;
        try {
            date = LocalDate.parse(dateText);
        } catch (DateTimeParseException exception) {
            return "请选择预约日期";
        }
        LocalDate tomorrow = LocalDate.now().plusDays(1);
        if (date.isBefore(tomorrow) || date.isAfter(LocalDate.now().plusDays(60))) {
            return "预约日期需在明天至未来 60 天内";
        }
        if (reason.length() < 5 || reason.length() > 600) {
            return "请用 5-600 个字简单描述想聊的内容";
        }
        return null;
    }
}
