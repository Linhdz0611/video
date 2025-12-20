package com.video.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.video.bo.UserBO;
import com.video.dao.UserDAO;
import com.video.model.User;

/**
 * User Management Servlet - Admin only
 */
@WebServlet("/users")
public class UserManagementServlet extends HttpServlet {
    private UserBO userBO = new UserBO();
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("role");
        if (!"ADMIN".equals(userRole)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required");
            return;
        }

        // Get all users
        List<User> users = userDAO.findAll();
        
        req.setAttribute("users", users);
        req.getRequestDispatcher("/WEB-INF/views/user-management.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String userRole = (String) session.getAttribute("role");
        if (!"ADMIN".equals(userRole)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required");
            return;
        }

        String action = req.getParameter("action");
        
        if ("delete".equals(action)) {
            String userIdStr = req.getParameter("userId");
            if (userIdStr != null) {
                try {
                    int userId = Integer.parseInt(userIdStr);
                    Integer currentUserId = (Integer) session.getAttribute("userId");
                    if (userId == currentUserId) {
                        req.setAttribute("error", "Không thể xóa chính tài khoản của bạn");
                    } else {
                        boolean deleted = userDAO.delete(userId);
                        if (deleted) {
                            req.setAttribute("message", "Đã xóa người dùng thành công");
                        } else {
                            req.setAttribute("error", "Xóa người dùng thất bại");
                        }
                    }
                } catch (NumberFormatException e) {
                    req.setAttribute("error", "Invalid user ID");
                }
            }
        } else if ("updateRole".equals(action)) {
            String userIdStr = req.getParameter("userId");
            String newRole = req.getParameter("role");
            if (userIdStr != null && newRole != null) {
                try {
                    int userId = Integer.parseInt(userIdStr);
                    Integer currentUserId = (Integer) session.getAttribute("userId");
                    if (userId == currentUserId && !"ADMIN".equals(newRole)) {
                        req.setAttribute("error", "Không thể thay đổi quyền của chính bạn");
                    } else {
                        boolean updated = userDAO.updateRole(userId, newRole.toUpperCase());
                        if (updated) {
                            req.setAttribute("message", "Đã cập nhật quyền thành công");
                        } else {
                            req.setAttribute("error", "Cập nhật quyền thất bại");
                        }
                    }
                } catch (NumberFormatException e) {
                    req.setAttribute("error", "Invalid user ID");
                }
            }
        }

        doGet(req, resp);
    }
}

