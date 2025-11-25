package com.video.service;

import com.video.dao.UserDAO;
import com.video.model.User;
import com.video.util.PasswordUtil;

/**
 * Service for authentication and user management
 */
public class AuthService {
    private UserDAO userDAO = new UserDAO();

    /**
     * Authenticate user by username and password
     */
    public User authenticate(String username, String password) {
        if (username == null || password == null) {
            return null;
        }

        User user = userDAO.findByUsername(username);
        if (user != null && PasswordUtil.verifyPassword(password, user.getPassword())) {
            return user;
        }
        return null;
    }

    /**
     * Register new user
     */
    public boolean registerUser(String username, String password, String role) {
        if (username == null || username.trim().isEmpty()) {
            System.err.println("Username cannot be empty");
            return false;
        }

        if (!PasswordUtil.isStrongPassword(password)) {
            System.err.println("Password must be at least 8 characters with letters and numbers");
            return false;
        }

        if (userDAO.findByUsername(username) != null) {
            System.err.println("Username already exists");
            return false;
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(PasswordUtil.hashPassword(password));
        user.setRole(role != null ? role : "USER");

        return userDAO.create(user);
    }
}
