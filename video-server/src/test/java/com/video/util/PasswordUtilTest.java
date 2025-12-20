package com.video.util;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit tests for PasswordUtil
 */
public class PasswordUtilTest {

    @Test
    public void testHashPassword() {
        String password = "testPassword123";
        String hash = PasswordUtil.hashPassword(password);
        
        assertNotNull(hash);
        assertNotEquals(password, hash);
        assertTrue(hash.startsWith("$2a$"));
    }

    @Test
    public void testVerifyPassword_Correct() {
        String password = "testPassword123";
        String hash = PasswordUtil.hashPassword(password);
        
        assertTrue(PasswordUtil.verifyPassword(password, hash));
    }

    @Test
    public void testVerifyPassword_Incorrect() {
        String password = "testPassword123";
        String hash = PasswordUtil.hashPassword(password);
        
        assertFalse(PasswordUtil.verifyPassword("wrongPassword", hash));
    }

    @Test
    public void testIsStrongPassword_Valid() {
        assertTrue(PasswordUtil.isStrongPassword("password123"));
        assertTrue(PasswordUtil.isStrongPassword("Test1234"));
        assertTrue(PasswordUtil.isStrongPassword("MyP@ssw0rd"));
    }

    @Test
    public void testIsStrongPassword_TooShort() {
        assertFalse(PasswordUtil.isStrongPassword("short1"));
    }

    @Test
    public void testIsStrongPassword_NoNumbers() {
        assertFalse(PasswordUtil.isStrongPassword("password"));
    }

    @Test
    public void testIsStrongPassword_NoLetters() {
        assertFalse(PasswordUtil.isStrongPassword("12345678"));
    }

    @Test
    public void testIsStrongPassword_Null() {
        assertFalse(PasswordUtil.isStrongPassword(null));
    }

    @Test
    public void testIsStrongPassword_Empty() {
        assertFalse(PasswordUtil.isStrongPassword(""));
    }
}

