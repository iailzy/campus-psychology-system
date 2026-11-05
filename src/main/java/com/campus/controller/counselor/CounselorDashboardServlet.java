package com.campus.controller.counselor;

import com.campus.controller.BaseServlet;
import com.campus.dao.AppointmentDAO;
import com.campus.dao.DashboardDAO;
import com.campus.dao.TreeHoleDAO;
import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;

@WebServlet("/counselor/dashboard")
public class CounselorDashboardServlet extends BaseServlet {
    private final DashboardDAO dashboardDAO = new DashboardDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("stats", dashboardDAO.counselorStats(user.getId()));
            request.setAttribute("pendingAppointments", appointmentDAO.findPendingForCounselor(user.getId()));
            request.setAttribute("upcoming", appointmentDAO.findUpcomingForCounselor(user.getId()));
            request.setAttribute("recentPosts", treeHoleDAO.findRecentApproved(2));
            request.setAttribute("todayLabel", LocalDate.now().format(DateTimeFormatter.ofPattern("M月d日")));
            request.setAttribute("todayWeekday", LocalDate.now().getDayOfWeek().getDisplayName(
                    java.time.format.TextStyle.FULL, java.util.Locale.CHINA));
            request.setAttribute("pageTitle", greeting() + "，愿今天的每次倾听都有温度");
            request.setAttribute("pageKicker", "咨询师工作台");
            request.setAttribute("activeNav", "dashboard");
            view(request, response, "counselor/dashboard");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    private String greeting() {
        int hour = LocalTime.now().getHour();
        if (hour >= 5 && hour < 11) {
            return "早上好";
        }
        if (hour < 13) {
            return "中午好";
        }
        if (hour < 18) {
            return "下午好";
        }
        if (hour < 23) {
            return "晚上好";
        }
        return "夜深了";
    }
}
