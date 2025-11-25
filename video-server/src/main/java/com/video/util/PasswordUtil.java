package com.video.util;

import org.mindrot.jbcrypt.BCrypt;

public class PasswordUtil {
    /**
     * Hash a password using BCrypt
     * @param password Plain text password
     * @return Hashed password
     */
    public static String hashPassword(String password) {
        return BCrypt.hashpw(password, BCrypt.gensalt(12));
    }

    /**
     * Verify a password against its hash
     * @param password Plain text password
     * @param hash Hashed password
     * @return true if password matches hash
     */
    public static boolean verifyPassword(String password, String hash) {
        return BCrypt.checkpw(password, hash);
    }

    /**
     * Check if a password is strong (at least 8 chars, contains letters and numbers)
     * @param password Password to check
     * @return true if password is strong
     */
    public static boolean isStrongPassword(String password) {
        return password != null && password.length() >= 8 &&
                password.matches(".*[a-zA-Z].*") &&
                password.matches(".*\\d.*");
    }
}
