package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.util.WebUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;

@WebServlet("/student/appointment/availability")
public class AvailabilityServlet extends BaseServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        long counselorId = WebUtil.longParam(request, "counselorId");
        String dateText = WebUtil.trim(request.getParameter("date"));

        LocalDate date;
        try {
            date = LocalDate.parse(dateText);
        } catch (DateTimeParseException exception) {
            writeError(response, HttpServletResponse.SC_BAD_REQUEST, "预约日期格式不正确");
            return;
        }
        if (counselorId <= 0) {
            writeError(response, HttpServletResponse.SC_BAD_REQUEST, "请选择咨询师");
            return;
        }
        if (date.isBefore(LocalDate.now().plusDays(1)) || date.isAfter(LocalDate.now().plusDays(60))) {
            writeError(response, HttpServletResponse.SC_BAD_REQUEST, "预约日期需在明天至未来 60 天内");
            return;
        }

        try {
            List<String> takenSlots = appointmentDAO.findTakenSlots(counselorId, date);
            StringBuilder json = new StringBuilder("{\"taken\":[");
            for (int i = 0; i < takenSlots.size(); i++) {
                if (i > 0) {
                    json.append(',');
                }
                json.append('"').append(escapeJson(takenSlots.get(i))).append('"');
            }
            json.append("]}");
            response.getWriter().write(json.toString());
        } catch (SQLException exception) {
            writeError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "暂时无法获取可预约时段");
        }
    }

    private void writeError(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.getWriter().write("{\"error\":\"" + escapeJson(message) + "\"}");
    }

    private String escapeJson(String value) {
        return value.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
