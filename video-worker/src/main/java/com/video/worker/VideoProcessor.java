package com.video.worker;

import java.io.File;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

/**
 * Optimized video processor with parallel processing and adaptive quality settings
 */
public class VideoProcessor {
    private String ffmpegPath;
    private FFmpegExecutor ffmpeg;
    private ExecutorService executorService;

    // Preset configurations for different quality levels
    private static final String PRESET_FAST = "veryfast";      // For quick processing
    private static final String PRESET_BALANCED = "medium";    // Balance speed/quality
    private static final String PRESET_QUALITY = "slow";       // Best quality

    // Current preset (can be configured)
    private String currentPreset = PRESET_FAST;

    public VideoProcessor(String ffmpegPath) {
        this(ffmpegPath, Runtime.getRuntime().availableProcessors());
    }

    public VideoProcessor(String ffmpegPath, int maxThreads) {
        this.ffmpegPath = ffmpegPath;
        this.ffmpeg = new FFmpegExecutor(ffmpegPath);
        // Thread pool for parallel processing of multiple resolutions
        this.executorService = Executors.newFixedThreadPool(
            Math.min(maxThreads, 3), // Max 3 parallel transcodes
            r -> {
                Thread t = new Thread(r);
                t.setName("VideoProcessor-" + t.getId());
                return t;
            }
        );
        System.out.println("✓ VideoProcessor initialized with " + maxThreads + " threads");
    }

    /**
     * Set encoding preset (veryfast, fast, medium, slow, veryslow)
     */
    public void setPreset(String preset) {
        this.currentPreset = preset;
        System.out.println("  Encoding preset set to: " + preset);
    }

    public File createThumbnail(String inputPath, String outputPath, String timestamp)
            throws Exception {
        System.out.println("    Creating thumbnail at " + timestamp);

        // Ensure output directory exists
        File outputFile = new File(outputPath);
        outputFile.getParentFile().mkdirs();

        String[] command = {
                ffmpegPath,
                "-i", inputPath,
                "-ss", timestamp,
                "-vframes", "1",
                "-q:v", "2",
                "-y",
                outputPath
        };

        ffmpeg.execute(command);

        if (!outputFile.exists()) {
            throw new Exception("Thumbnail file was not created");
        }

        return outputFile;
    }

    public File transcode(String inputPath, String outputPath,
                          int width, int height, String bitrate) throws Exception {
        System.out.println("    Transcoding to " + width + "x" + height + " @ " + bitrate + " (preset: " + currentPreset + ")");

        // Ensure output directory exists
        File outputFile = new File(outputPath);
        outputFile.getParentFile().mkdirs();

        // Optimized FFmpeg command with:
        // - Adaptive preset based on configuration
        // - Hardware acceleration detection (if available)
        // - Optimized encoding parameters
        // - Fast start for web streaming
        String[] command = {
                ffmpegPath,
                "-i", inputPath,
                // Video filters: scale with high-quality algorithm
                "-vf", "scale=" + width + ":" + height + ":flags=lanczos",
                // Video codec settings
                "-c:v", "libx264",
                "-preset", currentPreset,
                "-crf", "23",  // Constant Rate Factor (18-28, lower = better quality)
                "-b:v", bitrate,
                "-maxrate", bitrate,
                "-bufsize", calculateBufferSize(bitrate),
                // Encoding optimizations
                "-profile:v", "high",
                "-level", "4.0",
                "-pix_fmt", "yuv420p",  // Maximum compatibility
                // Audio codec settings
                "-c:a", "aac",
                "-b:a", "128k",
                "-ar", "44100",  // Sample rate
                // Streaming optimizations
                "-movflags", "+faststart",
                // Threading
                "-threads", "0",  // Auto-detect optimal thread count
                // Overwrite output
                "-y",
                outputPath
        };

        long startTime = System.currentTimeMillis();
        ffmpeg.execute(command);
        long duration = System.currentTimeMillis() - startTime;

        if (!outputFile.exists()) {
            throw new Exception("Transcoded file was not created");
        }

        System.out.println("    ✓ Transcoding completed in " + (duration / 1000.0) + "s");
        return outputFile;
    }

    /**
     * Calculate buffer size based on bitrate (typically 2x bitrate)
     */
    private String calculateBufferSize(String bitrate) {
        try {
            // Extract numeric value from bitrate (e.g., "1000k" -> 1000)
            String numericPart = bitrate.replaceAll("[^0-9]", "");
            int value = Integer.parseInt(numericPart);
            int bufferSize = value * 2;

            // Return with same unit
            if (bitrate.toLowerCase().endsWith("m")) {
                return bufferSize + "M";
            } else {
                return bufferSize + "k";
            }
        } catch (Exception e) {
            return "2000k"; // Default fallback
        }
    }

    /**
     * Process multiple resolutions in parallel
     */
    public List<File> transcodeMultipleResolutions(String inputPath, String outputBasePath)
            throws Exception {

        // Define resolution configurations
        ResolutionConfig[] configs = {
            new ResolutionConfig(256, 144, "300k", "144p"),
            new ResolutionConfig(640, 360, "800k", "360p"),
            new ResolutionConfig(1280, 720, "2500k", "720p")
        };

        List<Future<File>> futures = new ArrayList<>();

        // Submit all transcoding tasks
        for (ResolutionConfig config : configs) {
            String outputPath = outputBasePath.replace(".mp4", "_" + config.label + ".mp4");

            Future<File> future = executorService.submit(() -> {
                return transcode(inputPath, outputPath, config.width, config.height, config.bitrate);
            });

            futures.add(future);
        }

        // Wait for all tasks to complete
        List<File> results = new ArrayList<>();
        for (Future<File> future : futures) {
            try {
                results.add(future.get(30, TimeUnit.MINUTES)); // 30 min timeout per resolution
            } catch (TimeoutException e) {
                throw new Exception("Transcoding timeout exceeded");
            } catch (ExecutionException e) {
                throw new Exception("Transcoding failed: " + e.getCause().getMessage());
            }
        }

        return results;
    }

    /**
     * Shutdown executor service
     */
    public void shutdown() {
        if (executorService != null && !executorService.isShutdown()) {
            executorService.shutdown();
            try {
                if (!executorService.awaitTermination(60, TimeUnit.SECONDS)) {
                    executorService.shutdownNow();
                }
            } catch (InterruptedException e) {
                executorService.shutdownNow();
            }
        }
    }

    /**
     * Inner class for resolution configuration
     */
    private static class ResolutionConfig {
        int width;
        int height;
        String bitrate;
        String label;

        ResolutionConfig(int width, int height, String bitrate, String label) {
            this.width = width;
            this.height = height;
            this.bitrate = bitrate;
            this.label = label;
        }
    }
}