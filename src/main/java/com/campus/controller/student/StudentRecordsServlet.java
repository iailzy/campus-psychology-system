package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.CounselingRecordDAO;
import com.campus.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/records")
public class StudentRecordsServlet extends BaseServlet {
    private final CounselingRecordDAO recordDAO = new CounselingRecordDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        try {
            request.setAttribute("records", recordDAO.findVisibleForStudent(user.getId()));
            request.setAttribute("pageTitle", "咨询记录");
            request.setAttribute("pageKicker", "被认真看见的时刻");
            request.setAttribute("activeNav", "records");
            view(request, response, "student/records");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
