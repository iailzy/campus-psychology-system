package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.TreeHoleDAO;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/treehole/support")
public class SupportTreeHoleServlet extends BaseServlet {
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        long postId = WebUtil.longParam(request, "postId");
        try {
            if (treeHoleDAO.support(postId) < 0) {
                flash(request, "Error", "这条树洞暂时无法回应");
                redirect(request, response, "/student/treehole");
                return;
            }
            redirect(request, response, "/student/treehole#post-" + postId);
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }
}
