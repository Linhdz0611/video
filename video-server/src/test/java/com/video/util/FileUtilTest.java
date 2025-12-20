package com.video.util;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit tests for FileUtil
 */
public class FileUtilTest {

    @Test
    public void testGetExtension() {
        assertEquals("mp4", FileUtil.getExtension("video.mp4"));
        assertEquals("avi", FileUtil.getExtension("test.avi"));
        assertEquals("", FileUtil.getExtension("noextension"));
        assertEquals("", FileUtil.getExtension(""));
        assertEquals("", FileUtil.getExtension(null));
    }

    @Test
    public void testIsValidVideoFile() {
        assertTrue(FileUtil.isValidVideoFile("video.mp4"));
        assertTrue(FileUtil.isValidVideoFile("test.MP4"));
        assertTrue(FileUtil.isValidVideoFile("test.Video.Mp4"));
        assertFalse(FileUtil.isValidVideoFile("video.avi"));
        assertFalse(FileUtil.isValidVideoFile("video.txt"));
        assertFalse(FileUtil.isValidVideoFile(""));
        assertFalse(FileUtil.isValidVideoFile(null));
    }

    @Test
    public void testFormatFileSize() {
        assertEquals("0 B", FileUtil.formatFileSize(0));
        assertTrue(FileUtil.formatFileSize(1024).contains("KB"));
        assertTrue(FileUtil.formatFileSize(1024 * 1024).contains("MB"));
        assertTrue(FileUtil.formatFileSize(1024L * 1024 * 1024).contains("GB"));
        assertTrue(FileUtil.formatFileSize(500).contains("B"));
    }

    @Test
    public void testEnsureDirectoryExists() {
        // Test with a temporary directory path
        String tempDir = System.getProperty("java.io.tmpdir") + "/test-dir-" + System.currentTimeMillis();
        assertTrue(FileUtil.ensureDirectoryExists(tempDir));
        assertTrue(FileUtil.ensureDirectoryExists(tempDir)); // Should work on second call too
        
        // Cleanup
        new java.io.File(tempDir).delete();
    }
}

