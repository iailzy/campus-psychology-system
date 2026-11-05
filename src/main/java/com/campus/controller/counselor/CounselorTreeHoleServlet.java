package com.campus.controller.counselor;

import com.campus.controller.BaseServlet;
import com.campus.dao.TreeHoleDAO;
import com.campus.model.User;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/counselor/treehole")
public class CounselorTreeHoleServlet extends BaseServlet {
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("posts", treeHoleDAO.findForCounselor());
            request.setAttribute("pageTitle", "树洞里的温柔回应");
            request.setAttribute("pageKicker", "匿名树洞");
            request.setAttribute("activeNav", "treehole");
            view(request, response, "counselor/treehole");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long postId = WebUtil.longParam(request, "postId");
        String content = WebUtil.trim(request.getParameter("content"));
        if (content.length() < 5 || content.length() > 1000) {
            flash(request, "Error", "回应请控制在 5-1000 个字");
        } else {
            try {
                boolean replied = treeHoleDAO.addReply(postId, user.getId(), content);
                flash(request, replied ? "Success" : "Error",
                        replied ? "回应已送达这条树洞" : "该树洞当前无法回应");
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/counselor/treehole#post-" + postId);
    }
}
