package com.video.bo;

import com.video.dao.UserDAO;
import com.video.model.User;
import com.video.util.PasswordUtil;

/**
 * Business Object for User operations
 * Contains business logic and validation for user management
 */
public class UserBO {
    private UserDAO userDAO;

    public UserBO() {
        this.userDAO = new UserDAO();
    }

    /**
     * Authenticate user with validation
     */
    public User authenticate(String username, String password) {
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("Username cannot be empty");
        }
        
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Password cannot be empty");
        }
        
        User user = userDAO.findByUsername(username);
        if (user == null) {
            return null;
        }
        
        if (!PasswordUtil.verifyPassword(password, user.getPassword())) {
            return null;
        }
        
        return user;
    }

    /**
     * Register new user with validation
     */
    public boolean registerUser(String username, String password, String role) {
        validateRegistration(username, password, role);
        
        // Check if username already exists
        if (userDAO.findByUsername(username) != null) {
            throw new IllegalArgumentException("Username already exists");
        }
        
        // Create user
        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(PasswordUtil.hashPassword(password));
        user.setRole(role != null && !role.isEmpty() ? role.toUpperCase() : "USER");
        
        return userDAO.create(user);
    }

    /**
     * Get user by ID
     */
    public User getUser(int userId) {
        if (userId <= 0) {
            throw new IllegalArgumentException("Invalid user ID");
        }
        return userDAO.findById(userId);
    }

    /**
     * Get user by username
     */
    public User getUserByUsername(String username) {
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("Username cannot be empty");
        }
        return userDAO.findByUsername(username);
    }

    /**
     * Update user password
     */
    public boolean updatePassword(int userId, String oldPassword, String newPassword) {
        if (userId <= 0) {
            throw new IllegalArgumentException("Invalid user ID");
        }
        
        if (newPassword == null || newPassword.isEmpty()) {
            throw new IllegalArgumentException("New password cannot be empty");
        }
        
        if (!PasswordUtil.isStrongPassword(newPassword)) {
            throw new IllegalArgumentException("Password must be at least 8 characters with letters and numbers");
        }
        
        User user = userDAO.findById(userId);
        if (user == null) {
            throw new IllegalArgumentException("User not found");
        }
        
        // Verify old password if provided
        if (oldPassword != null && !oldPassword.isEmpty()) {
            if (!PasswordUtil.verifyPassword(oldPassword, user.getPassword())) {
                throw new SecurityException("Old password is incorrect");
            }
        }
        
        // Update password using DAO method
        String passwordHash = PasswordUtil.hashPassword(newPassword);
        return userDAO.updatePassword(userId, passwordHash);
    }

    /**
     * Update user role (admin only)
     * Note: UserDAO doesn't have update method, so this is a placeholder
     * In production, you would need to add update method to UserDAO
     */
    public boolean updateUserRole(int userId, String newRole, String adminRole) {
        if (!"ADMIN".equals(adminRole)) {
            throw new SecurityException("Only admins can update user roles");
        }
        
        if (userId <= 0) {
            throw new IllegalArgumentException("Invalid user ID");
        }
        
        if (newRole == null || newRole.isEmpty()) {
            throw new IllegalArgumentException("Role cannot be empty");
        }
        
        // Validate role
        String[] validRoles = {"USER", "ADMIN"};
        boolean isValid = false;
        for (String validRole : validRoles) {
            if (validRole.equals(newRole.toUpperCase())) {
                isValid = true;
                break;
            }
        }
        
        if (!isValid) {
            throw new IllegalArgumentException("Invalid role: " + newRole);
        }
        
        User user = userDAO.findById(userId);
        if (user == null) {
            throw new IllegalArgumentException("User not found");
        }
        
        // TODO: Add update method to UserDAO to support role updates
        throw new UnsupportedOperationException("Role update not yet implemented in DAO layer");
    }

    /**
     * Check if user is admin
     */
    public boolean isAdmin(int userId) {
        User user = getUser(userId);
        return user != null && "ADMIN".equals(user.getRole());
    }

    /**
     * Validate registration data
     */
    private void validateRegistration(String username, String password, String role) {
        if (username == null || username.trim().isEmpty()) {
            throw new IllegalArgumentException("Username cannot be empty");
        }
        
        if (username.length() < 3) {
            throw new IllegalArgumentException("Username must be at least 3 characters");
        }
        
        if (username.length() > 50) {
            throw new IllegalArgumentException("Username must be at most 50 characters");
        }
        
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Password cannot be empty");
        }
        
        if (!PasswordUtil.isStrongPassword(password)) {
            throw new IllegalArgumentException("Password must be at least 8 characters with letters and numbers");
        }
        
        // Validate role if provided
        if (role != null && !role.isEmpty()) {
            String[] validRoles = {"USER", "ADMIN"};
            boolean isValid = false;
            for (String validRole : validRoles) {
                if (validRole.equals(role.toUpperCase())) {
                    isValid = true;
                    break;
                }
            }
            if (!isValid) {
                throw new IllegalArgumentException("Invalid role: " + role);
            }
        }
    }
}

