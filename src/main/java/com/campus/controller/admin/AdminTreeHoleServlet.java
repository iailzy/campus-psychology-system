package com.campus.controller.admin;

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
import java.util.Set;

@WebServlet("/admin/treehole")
public class AdminTreeHoleServlet extends BaseServlet {
    private static final Set<String> STATUSES = Set.of("PENDING", "APPROVED", "REJECTED", "ALL");
    private final TreeHoleDAO treeHoleDAO = new TreeHoleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String status = WebUtil.trim(request.getParameter("status"));
        if (!STATUSES.contains(status)) {
            status = "PENDING";
        }
        try {
            request.setAttribute("status", status);
            request.setAttribute("posts", treeHoleDAO.findByStatus(status));
            request.setAttribute("pendingCount", treeHoleDAO.countByStatus("PENDING"));
            request.setAttribute("approvedCount", treeHoleDAO.countByStatus("APPROVED"));
            request.setAttribute("rejectedCount", treeHoleDAO.countByStatus("REJECTED"));
            request.setAttribute("allCount", treeHoleDAO.countByStatus("ALL"));
            request.setAttribute("pageTitle", "树洞内容审核");
            request.setAttribute("pageKicker", "安全与守护");
            request.setAttribute("activeNav", "treehole");
            view(request, response, "admin/treehole");
        } catch (SQLException exception) {
            throw databaseError(exception);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        long postId = WebUtil.longParam(request, "postId");
        String action = WebUtil.trim(request.getParameter("action"));
        String status = "approve".equals(action) ? "APPROVED" : "REJECTED";
        if (!"approve".equals(action) && !"reject".equals(action)) {
            flash(request, "Error", "无效的审核操作");
        } else {
            try {
                boolean moderated = treeHoleDAO.moderate(postId, status, user.getId());
                flash(request, moderated ? "Success" : "Error",
                        moderated ? ("approve".equals(action) ? "树洞已发布" : "树洞已驳回")
                                : "该内容已被处理，请刷新后查看");
            } catch (SQLException exception) {
                throw databaseError(exception);
            }
        }
        redirect(request, response, "/admin/treehole");
    }
}
