package com.video.worker;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * Multi-Quality HLS Processor
 * Creates HLS streams for multiple qualities in one FFmpeg command
 * Generates master.m3u8 with all quality variants
 */
public class MultiQualityHLSProcessor {
    private String ffmpegPath;
    private FFmpegExecutor ffmpeg;

    public MultiQualityHLSProcessor(String ffmpegPath) {
        this.ffmpegPath = ffmpegPath;
        this.ffmpeg = new FFmpegExecutor(ffmpegPath);
    }

    /**
     * Create multi-quality HLS from single input video
     * Generates: master.m3u8 + v0/index.m3u8 (240p) + v1/index.m3u8 (360p) + ...
     * 
     * @param inputPath Input video file
     * @param outputDir Output directory (will contain master.m3u8 and v0/, v1/, ... folders)
     * @return Master playlist file
     */
    public File createMultiQualityHLS(String inputPath, String outputDir) throws Exception {
        System.out.println("    Creating multi-quality HLS streams...");
        
        File outputDirectory = new File(outputDir);
        outputDirectory.mkdirs();

        // Quality configurations: 240p, 360p, 480p, 720p, 1080p
        QualityConfig[] qualities = {
            new QualityConfig(426, 240, 300000, 400000, 600000, "240p"),  // 300k video + 96k audio
            new QualityConfig(640, 360, 800000, 900000, 1200000, "360p"),  // 800k video + 96k audio
            new QualityConfig(854, 480, 1200000, 1400000, 2000000, "480p"), // 1200k video + 96k audio
            new QualityConfig(1280, 720, 2500000, 3000000, 4000000, "720p"), // 2500k video + 128k audio
            new QualityConfig(1920, 1080, 5000000, 6000000, 8000000, "1080p") // 5000k video + 128k audio
        };

        // Build FFmpeg command for multi-quality HLS
        List<String> commandList = new ArrayList<>();
        commandList.add(ffmpegPath);
        commandList.add("-i");
        commandList.add(inputPath);

        // Global encoding settings (apply to all streams)
        commandList.add("-preset");
        commandList.add("veryfast");
        commandList.add("-crf");
        commandList.add("23");
        commandList.add("-g");
        commandList.add("180"); // GOP size for 6s segments @ 30fps
        commandList.add("-keyint_min");
        commandList.add("180");
        commandList.add("-sc_threshold");
        commandList.add("0"); // Disable scene change detection for consistent segments

        // Add video and audio filters for each quality
        // Note: -map must come before filters, so we map once per quality
        for (int i = 0; i < qualities.length; i++) {
            QualityConfig q = qualities[i];
            
            // Map input streams for this output variant
            commandList.add("-map");
            commandList.add("0:v:0"); // Map input video stream 0
            commandList.add("-map");
            commandList.add("0:a:0"); // Map input audio stream 0
            
            // Video filter for this quality
            commandList.add("-filter:v:" + i);
            commandList.add("scale=w=" + q.width + ":h=" + q.height + ":flags=lanczos");
            
            // Video codec settings for this stream
            commandList.add("-c:v:" + i);
            commandList.add("libx264");
            commandList.add("-b:v:" + i);
            commandList.add(String.valueOf(q.bitrate));
            commandList.add("-maxrate:v:" + i);
            commandList.add(String.valueOf(q.maxrate));
            commandList.add("-bufsize:v:" + i);
            commandList.add(String.valueOf(q.bufsize));
            commandList.add("-profile:v:" + i);
            commandList.add("high");
            commandList.add("-level:v:" + i);
            commandList.add("4.0");
            
            // Audio for this quality
            commandList.add("-c:a:" + i);
            commandList.add("aac");
            commandList.add("-ar:a:" + i);
            commandList.add("48000");
            commandList.add("-b:a:" + i);
            commandList.add(i < 3 ? "96k" : "128k"); // 96k for lower, 128k for higher
        }

        // HLS output settings
        commandList.add("-var_stream_map");
        StringBuilder varStreamMap = new StringBuilder();
        for (int i = 0; i < qualities.length; i++) {
            if (i > 0) varStreamMap.append(" ");
            varStreamMap.append("v:").append(i).append(",a:").append(i);
        }
        commandList.add(varStreamMap.toString());

        commandList.add("-master_pl_name");
        commandList.add("master.m3u8");

        commandList.add("-hls_time");
        commandList.add("6"); // 6 second segments

        commandList.add("-hls_list_size");
        commandList.add("0"); // Keep all segments

        commandList.add("-hls_segment_filename");
        // Use forward slash for HLS paths (works on Windows too)
        String hlsSegmentPath = outputDir.replace("\\", "/") + "/v%v/seg_%03d.ts";
        commandList.add(hlsSegmentPath);

        commandList.add("-hls_flags");
        commandList.add("independent_segments+delete_segments");

        commandList.add("-f");
        commandList.add("hls");

        commandList.add("-y"); // Overwrite

        // Output playlists - use forward slash for HLS
        String hlsOutputPath = outputDir.replace("\\", "/") + "/v%v/index.m3u8";
        commandList.add(hlsOutputPath);

        String[] command = commandList.toArray(new String[0]);

        System.out.println("    Running FFmpeg for multi-quality HLS...");
        long startTime = System.currentTimeMillis();
        ffmpeg.execute(command);
        long duration = System.currentTimeMillis() - startTime;

        // Verify master playlist was created
        File masterPlaylist = new File(outputDir, "master.m3u8");
        if (!masterPlaylist.exists()) {
            // FFmpeg should create master.m3u8, but if not, create it manually
            System.out.println("    ⚠ Master playlist not found, creating manually...");
            createMasterPlaylistManually(outputDir, qualities);
        } else {
            System.out.println("    ✓ Master playlist found: " + masterPlaylist.getAbsolutePath());
        }
        
        // Verify all quality playlists exist
        for (int i = 0; i < qualities.length; i++) {
            File qualityPlaylist = new File(outputDir, "v" + i + File.separator + "index.m3u8");
            if (!qualityPlaylist.exists()) {
                System.err.println("    ⚠ Quality playlist not found: v" + i + "/index.m3u8");
            } else {
                System.out.println("    ✓ Quality playlist found: v" + i + "/index.m3u8");
            }
        }

        System.out.println("    ✓ Multi-quality HLS completed in " + (duration / 1000.0) + "s");
        return masterPlaylist;
    }

    /**
     * Create master playlist manually if FFmpeg didn't create it
     */
    private void createMasterPlaylistManually(String outputDir, QualityConfig[] qualities) throws IOException {
        File masterPlaylist = new File(outputDir, "master.m3u8");
        
        try (FileWriter writer = new FileWriter(masterPlaylist)) {
            writer.write("#EXTM3U\n");
            writer.write("#EXT-X-VERSION:3\n");
            writer.write("\n");

            for (int i = 0; i < qualities.length; i++) {
                QualityConfig q = qualities[i];
                int audioBitrate = i < 3 ? 96000 : 128000;
                int totalBandwidth = q.bitrate + audioBitrate;

                writer.write("#EXT-X-STREAM-INF:BANDWIDTH=" + totalBandwidth);
                writer.write(",RESOLUTION=" + q.width + "x" + q.height);
                writer.write(",NAME=\"" + q.label + "\"\n");
                writer.write("v" + i + "/index.m3u8\n");
                writer.write("\n");
            }
        }

        System.out.println("    ✓ Master playlist created manually");
    }

    /**
     * Quality configuration
     */
    private static class QualityConfig {
        int width;
        int height;
        int bitrate;      // Video bitrate in bps
        int maxrate;      // Max bitrate in bps
        int bufsize;      // Buffer size in bps
        String label;     // Quality label (e.g., "720p")

        QualityConfig(int width, int height, int bitrate, int maxrate, int bufsize, String label) {
            this.width = width;
            this.height = height;
            this.bitrate = bitrate;
            this.maxrate = maxrate;
            this.bufsize = bufsize;
            this.label = label;
        }
    }
}

