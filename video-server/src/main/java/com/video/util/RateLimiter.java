package com.video.util;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

/**
 * Simple rate limiter to prevent brute force attacks
 * Thread-safe implementation using ConcurrentHashMap
 */
public class RateLimiter {
    
    private static final Map<String, LoginAttempt> attempts = new ConcurrentHashMap<>();
    private static final int MAX_ATTEMPTS = 5;
    private static final long LOCKOUT_DURATION_MS = TimeUnit.MINUTES.toMillis(15);
    private static final long CLEANUP_INTERVAL_MS = TimeUnit.MINUTES.toMillis(5);
    
    private static long lastCleanup = System.currentTimeMillis();
    
    /**
     * Record a failed login attempt
     */
    public static void recordFailedAttempt(String identifier) {
        cleanupIfNeeded();
        
        attempts.compute(identifier, (key, attempt) -> {
            if (attempt == null) {
                return new LoginAttempt();
            }
            attempt.increment();
            return attempt;
        });
        
        LogUtil.warn("RateLimiter", "Failed login attempt for: " + identifier);
    }
    
    /**
     * Check if identifier is locked out
     */
    public static boolean isLockedOut(String identifier) {
        cleanupIfNeeded();
        
        LoginAttempt attempt = attempts.get(identifier);
        if (attempt == null) {
            return false;
        }
        
        if (attempt.isLockedOut()) {
            LogUtil.warn("RateLimiter", "Account locked out: " + identifier);
            return true;
        }
        
        return false;
    }
    
    /**
     * Clear attempts for identifier (on successful login)
     */
    public static void clearAttempts(String identifier) {
        attempts.remove(identifier);
        LogUtil.info("RateLimiter", "Cleared attempts for: " + identifier);
    }
    
    /**
     * Get remaining attempts before lockout
     */
    public static int getRemainingAttempts(String identifier) {
        LoginAttempt attempt = attempts.get(identifier);
        if (attempt == null) {
            return MAX_ATTEMPTS;
        }
        return Math.max(0, MAX_ATTEMPTS - attempt.getCount());
    }
    
    /**
     * Get lockout time remaining in milliseconds
     */
    public static long getLockoutTimeRemaining(String identifier) {
        LoginAttempt attempt = attempts.get(identifier);
        if (attempt == null || !attempt.isLockedOut()) {
            return 0;
        }
        
        long elapsed = System.currentTimeMillis() - attempt.getFirstAttemptTime();
        return Math.max(0, LOCKOUT_DURATION_MS - elapsed);
    }
    
    /**
     * Cleanup old entries
     */
    private static void cleanupIfNeeded() {
        long now = System.currentTimeMillis();
        if (now - lastCleanup > CLEANUP_INTERVAL_MS) {
            attempts.entrySet().removeIf(entry -> 
                now - entry.getValue().getFirstAttemptTime() > LOCKOUT_DURATION_MS
            );
            lastCleanup = now;
            LogUtil.debug("RateLimiter", "Cleaned up old entries, current size: " + attempts.size());
        }
    }
    
    /**
     * Inner class to track login attempts
     */
    private static class LoginAttempt {
        private int count;
        private final long firstAttemptTime;
        
        public LoginAttempt() {
            this.count = 1;
            this.firstAttemptTime = System.currentTimeMillis();
        }
        
        public void increment() {
            count++;
        }
        
        public int getCount() {
            return count;
        }
        
        public long getFirstAttemptTime() {
            return firstAttemptTime;
        }
        
        public boolean isLockedOut() {
            if (count < MAX_ATTEMPTS) {
                return false;
            }
            
            long elapsed = System.currentTimeMillis() - firstAttemptTime;
            return elapsed < LOCKOUT_DURATION_MS;
        }
    }
}
