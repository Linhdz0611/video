package com.video.controller;

import java.io.IOException;
import java.io.PrintWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.video.bo.UserBO;

/**
 * Register Servlet - Handles user registration
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private UserBO userBO = new UserBO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // If already logged in, redirect
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("userId") != null) {
            resp.sendRedirect(req.getContextPath() + "/home");
            return;
        }
        
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        
        // Check if AJAX request
        boolean isAjax = "XMLHttpRequest".equals(req.getHeader("X-Requested-With")) ||
                        req.getHeader("Accept") != null && req.getHeader("Accept").contains("application/json");
        
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        // Email is optional for now
        
        // Validate input
        if (username == null || username.trim().isEmpty()) {
            sendResponse(resp, isAjax, false, "Tên đăng nhập không được để trống", null);
            return;
        }
        
        if (password == null || password.isEmpty()) {
            sendResponse(resp, isAjax, false, "Mật khẩu không được để trống", null);
            return;
        }
        
        if (!password.equals(confirmPassword)) {
            sendResponse(resp, isAjax, false, "Mật khẩu xác nhận không khớp", null);
            return;
        }
        
        // Register user
        try {
            boolean success = userBO.registerUser(username.trim(), password, "USER");
            
            if (success) {
                if (isAjax) {
                    sendResponse(resp, true, true, "Đăng ký thành công! Vui lòng đăng nhập.", null);
                } else {
                    req.setAttribute("success", "Đăng ký thành công! Vui lòng đăng nhập.");
                    req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
                }
            } else {
                sendResponse(resp, isAjax, false, "Đăng ký thất bại. Vui lòng thử lại.", null);
            }
        } catch (IllegalArgumentException e) {
            sendResponse(resp, isAjax, false, e.getMessage(), null);
        } catch (Exception e) {
            e.printStackTrace();
            sendResponse(resp, isAjax, false, "Lỗi hệ thống: " + e.getMessage(), null);
        }
    }
    
    private void sendResponse(HttpServletResponse resp, boolean isAjax, boolean success, String message, JsonObject data) throws IOException {
        if (isAjax) {
            resp.setContentType("application/json");
            resp.setCharacterEncoding("UTF-8");
            
            JsonObject response = new JsonObject();
            response.addProperty("success", success);
            response.addProperty("message", message);
            if (data != null) {
                response.add("data", data);
            }
            
            try (PrintWriter out = resp.getWriter()) {
                out.print(gson.toJson(response));
            }
        } else {
            // For non-AJAX, we'll handle in doPost
        }
    }
}

