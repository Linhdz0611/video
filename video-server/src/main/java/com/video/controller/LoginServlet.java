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
import com.video.model.User;

/**
 * Login Servlet - Handles user authentication (supports both form and AJAX)
 */
@WebServlet("/login")
@javax.servlet.annotation.MultipartConfig
public class LoginServlet extends HttpServlet {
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
        
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // Set character encoding BEFORE reading parameters
        req.setCharacterEncoding("UTF-8");
        
        // Check if AJAX request
        boolean isAjax = "XMLHttpRequest".equals(req.getHeader("X-Requested-With")) ||
                        req.getHeader("Accept") != null && req.getHeader("Accept").contains("application/json");
        
        // Read parameters
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Validate input
        if (username == null || username.trim().isEmpty() || 
            password == null || password.trim().isEmpty()) {
            if (isAjax) {
                sendJsonResponse(resp, false, "Tên đăng nhập và mật khẩu không được để trống", null);
            } else {
                req.setAttribute("error", "Username and password are required");
                req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            }
            return;
        }

        // Authenticate using BO
        User user;
        try {
            user = userBO.authenticate(username.trim(), password);
        } catch (IllegalArgumentException e) {
            user = null;
        }
        
        if (user != null) {
            // Create session
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("username", user.getUsername());
            session.setAttribute("role", user.getRole());
            session.setMaxInactiveInterval(30 * 60); // 30 minutes

            if (isAjax) {
                // AJAX response
                JsonObject userObj = new JsonObject();
                userObj.addProperty("id", user.getId());
                userObj.addProperty("username", user.getUsername());
                userObj.addProperty("role", user.getRole());
                sendJsonResponse(resp, true, "Đăng nhập thành công", userObj);
            } else {
                // Always redirect to home after login
                resp.sendRedirect(req.getContextPath() + "/home");
            }
        } else {
            // Login failed
            String errorMessage = "Tên đăng nhập hoặc mật khẩu không đúng.";
            
            if (isAjax) {
                sendJsonResponse(resp, false, errorMessage, null);
            } else {
                req.setAttribute("error", errorMessage);
                req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            }
        }
    }
    
    private void sendJsonResponse(HttpServletResponse resp, boolean success, String message, JsonObject user) throws IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        
        JsonObject response = new JsonObject();
        response.addProperty("success", success);
        response.addProperty("message", message);
        if (user != null) {
            response.add("user", user);
        }
        
        try (PrintWriter out = resp.getWriter()) {
            out.print(gson.toJson(response));
        }
    }
}

