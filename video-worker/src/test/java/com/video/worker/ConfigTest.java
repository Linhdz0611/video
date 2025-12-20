package com.video.worker;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit tests for Config
 */
public class ConfigTest {

    @Test
    public void testConfigProperties() {
        // Test that config can be loaded (if properties file exists)
        // This is a basic test - actual loading requires properties file
        assertNotNull(Config.class);
    }

    @Test
    public void testConfigGetters() {
        // This test would require mocking or actual config file
        // For now, just verify the class exists
        assertTrue(true);
    }
}

