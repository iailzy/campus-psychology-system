package com.campus.controller.student;

import com.campus.controller.BaseServlet;
import com.campus.dao.TreeHoleDAO;
import com.campus.service.NotificationService;
import com.campus.util.WebUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Set;

@WebServlet("/student/treehole")
public class TreeHoleServlet extends BaseServlet {
    private static final Set<String> MOODS = Set.of("平静", "开心", "焦虑", "低落", "孤单", "疲惫");
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();
    private final NotificationService notificationService = new NotificationService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("posts", treeHoleDAO.findApprovedWithReplies());
            request.setAttribute("selectedMood", WebUtil.trim(request.getParameter("mood")));
            request.setAttribute("pageTitle", "把心事轻轻放在这里");
            request.setAttribute("pageKicker", "匿名树洞");
            request.setAttribute("activeNav", "treehole");
            view(request, response, "student/treehole");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String content = WebUtil.trim(request.getParameter("content"));
        String mood = WebUtil.trim(request.getParameter("mood"));
        if (content.length() < 5 || content.length() > 1500) {
            flash(request, "Error", "请用 5-1500 个字写下此刻想说的话");
        } else if (!MOODS.contains(mood)) {
            flash(request, "Error", "请选择此刻的心情");
        } else {
            try {
                treeHoleDAO.createPost(content, mood);
                notificationService.notifyRole(
                        "ADMIN",
                        "TREEHOLE",
                        "新的树洞内容待审核",
                        "匿名树洞中有一条新内容等待安全审核。",
                        "/admin/treehole");
                flash(request, "Success", "已匿名投递。内容审核通过后会出现在树洞里");
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/student/treehole");
    }
}
