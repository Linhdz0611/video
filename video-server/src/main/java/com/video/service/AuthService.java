package com.video.service;

import com.video.bo.UserBO;
import com.video.model.User;

/**
 * Service for authentication and user management
 * Uses UserBO for business logic
 */
public class AuthService {
    private UserBO userBO;

    public AuthService() {
        this.userBO = new UserBO();
    }

    /**
     * Authenticate user by username and password
     */
    public User authenticate(String username, String password) {
        try {
            return userBO.authenticate(username, password);
        } catch (IllegalArgumentException e) {
            // Return null for invalid input instead of throwing
            return null;
        }
    }

    /**
     * Register new user
     */
    public boolean registerUser(String username, String password, String role) {
        try {
            return userBO.registerUser(username, password, role);
        } catch (IllegalArgumentException e) {
            // Log error and return false
            System.err.println("Registration failed: " + e.getMessage());
            return false;
        }
    }

    /**
     * Get user by ID
     */
    public User getUser(int userId) {
        return userBO.getUser(userId);
    }

    /**
     * Get user by username
     */
    public User getUserByUsername(String username) {
        return userBO.getUserByUsername(username);
    }

    /**
     * Update user password
     */
    public boolean updatePassword(int userId, String oldPassword, String newPassword) {
        try {
            return userBO.updatePassword(userId, oldPassword, newPassword);
        } catch (Exception e) {
            System.err.println("Password update failed: " + e.getMessage());
            return false;
        }
    }

    /**
     * Check if user is admin
     */
    public boolean isAdmin(int userId) {
        return userBO.isAdmin(userId);
    }
}
