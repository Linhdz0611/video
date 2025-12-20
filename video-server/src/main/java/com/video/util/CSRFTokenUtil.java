package com.video.util;

import java.security.SecureRandom;
import java.util.Base64;

/**
 * CSRF Token Generator - Generates cryptographically secure tokens
 */
public class CSRFTokenUtil {
    
    private static final SecureRandom secureRandom = new SecureRandom();
    private static final int TOKEN_LENGTH = 32; // 32 bytes = 256 bits
    
    /**
     * Generate a new CSRF token
     */
    public static String generateToken() {
        byte[] tokenBytes = new byte[TOKEN_LENGTH];
        secureRandom.nextBytes(tokenBytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(tokenBytes);
    }
    
    /**
     * Validate CSRF token
     */
    public static boolean validateToken(String sessionToken, String requestToken) {
        if (sessionToken == null || requestToken == null) {
            return false;
        }
        
        // Constant-time comparison to prevent timing attacks
        return slowEquals(sessionToken, requestToken);
    }
    
    /**
     * Constant-time string comparison
     */
    private static boolean slowEquals(String a, String b) {
        if (a.length() != b.length()) {
            return false;
        }
        
        int diff = 0;
        for (int i = 0; i < a.length(); i++) {
            diff |= a.charAt(i) ^ b.charAt(i);
        }
        
        return diff == 0;
    }
}
