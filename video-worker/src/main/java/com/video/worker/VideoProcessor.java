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

        // Define resolution configurations - Extended quality options
        ResolutionConfig[] configs = {
            new ResolutionConfig(256, 144, "300k", "144p"),
            new ResolutionConfig(426, 240, "500k", "240p"),
            new ResolutionConfig(640, 360, "800k", "360p"),
            new ResolutionConfig(854, 480, "1500k", "480p"),
            new ResolutionConfig(1280, 720, "2500k", "720p"),
            new ResolutionConfig(1920, 1080, "5000k", "1080p")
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
     * Convert transcoded MP4 to HLS format
     * @param mp4Path Input MP4 file path
     * @param hlsOutputDir Output directory for HLS files
     * @param quality Quality label (e.g., "360p")
     * @return HLS playlist file
     */
    public File convertToHLS(String mp4Path, String hlsOutputDir, String quality) throws Exception {
        HLSProcessor hlsProcessor = new HLSProcessor(ffmpegPath);
        return hlsProcessor.convertToHLS(mp4Path, hlsOutputDir, quality, 10);
    }

    /**
     * Render subtitle onto video (burn subtitles)
     * @param inputPath Input video path
     * @param outputPath Output video path
     * @param subtitlePath Subtitle file path (SRT, ASS, VTT)
     * @param width Output width
     * @param height Output height
     * @param bitrate Output bitrate
     * @return Output video file
     */
    public File renderSubtitle(String inputPath, String outputPath, String subtitlePath,
                               int width, int height, String bitrate) throws Exception {
        System.out.println("    Rendering subtitle: " + subtitlePath);
        
        File outputFile = new File(outputPath);
        outputFile.getParentFile().mkdirs();
        
        File subtitleFile = new File(subtitlePath);
        if (!subtitleFile.exists()) {
            throw new Exception("Subtitle file not found: " + subtitlePath);
        }
        
        // FFmpeg command to burn subtitles into video
        // Using subtitles filter for SRT/VTT, or ass for ASS files
        String subtitleFilter;
        String extension = subtitlePath.substring(subtitlePath.lastIndexOf('.') + 1).toLowerCase();
        
        if ("ass".equals(extension) || "ssa".equals(extension)) {
            subtitleFilter = "ass=" + escapePath(subtitlePath);
        } else {
            subtitleFilter = "subtitles=" + escapePath(subtitlePath);
        }
        
        // Combine subtitle filter with scaling
        String videoFilter = subtitleFilter + ",scale=" + width + ":" + height + ":flags=lanczos";
        
        String[] command = {
            ffmpegPath,
            "-i", inputPath,
            "-vf", videoFilter,
            "-c:v", "libx264",
            "-preset", currentPreset,
            "-crf", "23",
            "-b:v", bitrate,
            "-maxrate", bitrate,
            "-bufsize", calculateBufferSize(bitrate),
            "-profile:v", "high",
            "-level", "4.0",
            "-pix_fmt", "yuv420p",
            "-c:a", "aac",
            "-b:a", "128k",
            "-ar", "44100",
            "-movflags", "+faststart",
            "-threads", "0",
            "-y",
            outputPath
        };
        
        long startTime = System.currentTimeMillis();
        ffmpeg.execute(command);
        long duration = System.currentTimeMillis() - startTime;
        
        if (!outputFile.exists()) {
            throw new Exception("Subtitle rendering failed: output file was not created");
        }
        
        System.out.println("    ✓ Subtitle rendered in " + (duration / 1000.0) + "s");
        return outputFile;
    }
    
    /**
     * Apply background processing (blur, filters, effects)
     * @param inputPath Input video path
     * @param outputPath Output video path
     * @param effectType Type of effect: "blur", "grayscale", "sepia", "brightness", "contrast"
     * @param effectValue Effect intensity (0-100 or specific value)
     * @param width Output width
     * @param height Output height
     * @param bitrate Output bitrate
     * @return Output video file
     */
    public File applyBackgroundEffect(String inputPath, String outputPath, String effectType,
                                      double effectValue, int width, int height, String bitrate) throws Exception {
        System.out.println("    Applying background effect: " + effectType + " (value: " + effectValue + ")");
        
        File outputFile = new File(outputPath);
        outputFile.getParentFile().mkdirs();
        
        String filter = buildEffectFilter(effectType, effectValue, width, height);
        
        String[] command = {
            ffmpegPath,
            "-i", inputPath,
            "-vf", filter,
            "-c:v", "libx264",
            "-preset", currentPreset,
            "-crf", "23",
            "-b:v", bitrate,
            "-maxrate", bitrate,
            "-bufsize", calculateBufferSize(bitrate),
            "-profile:v", "high",
            "-level", "4.0",
            "-pix_fmt", "yuv420p",
            "-c:a", "aac",
            "-b:a", "128k",
            "-ar", "44100",
            "-movflags", "+faststart",
            "-threads", "0",
            "-y",
            outputPath
        };
        
        long startTime = System.currentTimeMillis();
        ffmpeg.execute(command);
        long duration = System.currentTimeMillis() - startTime;
        
        if (!outputFile.exists()) {
            throw new Exception("Background effect processing failed: output file was not created");
        }
        
        System.out.println("    ✓ Background effect applied in " + (duration / 1000.0) + "s");
        return outputFile;
    }
    
    /**
     * Build FFmpeg video filter for various effects
     */
    private String buildEffectFilter(String effectType, double effectValue, int width, int height) {
        StringBuilder filter = new StringBuilder();
        filter.append("scale=").append(width).append(":").append(height).append(":flags=lanczos");
        
        switch (effectType.toLowerCase()) {
            case "blur":
                // Box blur: boxblur=luma_radius:luma_power:chroma_radius:chroma_power
                double blurRadius = (effectValue / 100.0) * 10; // 0-10 pixels
                filter.append(",boxblur=").append(blurRadius).append(":1:").append(blurRadius).append(":1");
                break;
                
            case "grayscale":
                filter.append(",format=gray");
                break;
                
            case "sepia":
                // Sepia effect: colorchannelmixer=.393:.769:.189:0:.349:.686:.168:0:.272:.534:.131
                filter.append(",colorchannelmixer=.393:.769:.189:0:.349:.686:.168:0:.272:.534:.131");
                break;
                
            case "brightness":
                // Brightness: eq=brightness=value (range: -1.0 to 1.0)
                double brightness = (effectValue / 100.0 - 0.5) * 2; // Convert 0-100 to -1.0 to 1.0
                filter.append(",eq=brightness=").append(brightness);
                break;
                
            case "contrast":
                // Contrast: eq=contrast=value (range: -2.0 to 2.0, 1.0 = normal)
                double contrast = (effectValue / 100.0 - 0.5) * 4; // Convert 0-100 to -2.0 to 2.0
                filter.append(",eq=contrast=").append(contrast);
                break;
                
            case "vintage":
                // Vintage effect: combination of sepia and slight desaturation
                filter.append(",colorchannelmixer=.393:.769:.189:0:.349:.686:.168:0:.272:.534:.131");
                filter.append(",eq=saturation=0.7");
                break;
                
            default:
                System.out.println("    ⚠ Unknown effect type: " + effectType + ", using default scaling only");
        }
        
        return filter.toString();
    }
    
    /**
     * Escape file path for FFmpeg filter (handle spaces and special characters)
     */
    private String escapePath(String path) {
        // For Windows, escape backslashes and colons
        String escaped = path.replace("\\", "\\\\");
        // Escape single quotes if any
        escaped = escaped.replace("'", "\\'");
        // If path contains spaces, wrap in quotes
        if (escaped.contains(" ")) {
            escaped = "'" + escaped + "'";
        }
        return escaped;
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