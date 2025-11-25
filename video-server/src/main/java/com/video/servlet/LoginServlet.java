package com.video.servlet;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

import com.video.dao.UserDAO;
import com.video.model.User;

// ================================================
// LoginServlet.java
// ================================================
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        System.out.println("=== LOGIN ATTEMPT ===");
        System.out.println("Username: " + username);
        System.out.println("Password: [" + password + "]");
        System.out.println("Password length: " + (password != null ? password.length() : 0));

        User user = userDAO.findByUsername(username);
        
        if (user == null) {
            System.out.println("User not found in database");
            req.setAttribute("error", "Invalid username or password");
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            return;
        }

        System.out.println("User found: " + user.getUsername() + ", Role: " + user.getRole());
        System.out.println("Stored password hash: " + user.getPassword());
        System.out.println("Hash length: " + (user.getPassword() != null ? user.getPassword().length() : 0));

        // Debug: Try manual hash verification
        if (password != null && user.getPassword() != null) {
            try {
                boolean matches = BCrypt.checkpw(password, user.getPassword());
                System.out.println("BCrypt.checkpw() returned: " + matches);
                
                // Generate hash from input to compare structure
                String testHash = BCrypt.hashpw(password, BCrypt.gensalt(12));
                System.out.println("Test hash for debugging: " + testHash);
                
                if (matches) {
                    System.out.println("✅ Password verified successfully");
                    HttpSession session = req.getSession();
                    session.setAttribute("user", user);
                    session.setAttribute("userId", user.getId());
                    session.setAttribute("username", user.getUsername());
                    session.setAttribute("role", user.getRole());

                    System.out.println("Session created, redirecting to /videos");
                    resp.sendRedirect(req.getContextPath() + "/videos");
                    return;
                }
            } catch (IllegalArgumentException | ArrayIndexOutOfBoundsException e) {
                System.out.println("Exception during BCrypt verification: " + e.getMessage());
                System.out.println("BCrypt hash may be corrupted. Details: " + e.toString());
            }
        }
        
        System.out.println("❌ Password verification failed");
        req.setAttribute("error", "Invalid username or password");
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }
}