package com.video.worker;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;

/**
 * HLS (HTTP Live Streaming) Processor
 * Converts MP4 files to HLS format (.m3u8 playlists and .ts segments)
 */
public class HLSProcessor {
    private String ffmpegPath;
    private FFmpegExecutor ffmpeg;

    public HLSProcessor(String ffmpegPath) {
        this.ffmpegPath = ffmpegPath;
        this.ffmpeg = new FFmpegExecutor(ffmpegPath);
    }

    /**
     * Convert MP4 to HLS format
     * @param inputPath Input MP4 file path
     * @param outputDir Output directory for HLS files
     * @param quality Quality label (e.g., "360p")
     * @param segmentDuration Segment duration in seconds (default: 10)
     * @return Master playlist file
     */
    public File convertToHLS(String inputPath, String outputDir, String quality, int segmentDuration) throws Exception {
        System.out.println("    Converting to HLS: " + quality);
        
        File outputDirectory = new File(outputDir);
        outputDirectory.mkdirs();

        // Output paths
        String playlistPath = outputDir + File.separator + quality + ".m3u8";
        String segmentPattern = outputDir + File.separator + quality + "_%03d.ts";

        // FFmpeg command for HLS conversion
        String[] command = {
            ffmpegPath,
            "-i", inputPath,
            // HLS settings
            "-c:v", "libx264",
            "-c:a", "aac",
            "-hls_time", String.valueOf(segmentDuration),
            "-hls_list_size", "0", // Keep all segments
            "-hls_segment_filename", segmentPattern,
            "-hls_flags", "independent_segments",
            "-start_number", "0",
            // Video settings
            "-preset", "veryfast",
            "-crf", "23",
            "-sc_threshold", "0",
            "-g", String.valueOf(segmentDuration * 30), // GOP size
            "-keyint_min", String.valueOf(segmentDuration * 30),
            // Overwrite
            "-y",
            playlistPath
        };

        long startTime = System.currentTimeMillis();
        ffmpeg.execute(command);
        long duration = System.currentTimeMillis() - startTime;

        File playlistFile = new File(playlistPath);
        if (!playlistFile.exists()) {
            throw new Exception("HLS playlist was not created");
        }

        System.out.println("    ✓ HLS conversion completed in " + (duration / 1000.0) + "s");
        return playlistFile;
    }

    /**
     * Generate HLS playlist from MP4 file
     * @param inputPath Input MP4 file path
     * @param outputDir Output directory for HLS files
     * @param playlistName Name of the playlist file (e.g., "360p.m3u8")
     * @param segmentTime Segment duration in seconds
     */
    public void generateHLS(String inputPath, String outputDir, String playlistName, int segmentTime) throws Exception {
        File outputDirectory = new File(outputDir);
        outputDirectory.mkdirs();

        String playlistPath = outputDir + File.separator + playlistName;
        String segmentPattern = outputDir + File.separator + "segment_%03d.ts";

        String[] command = {
            ffmpegPath,
            "-i", inputPath,
            "-c", "copy",  // Copy codec (no re-encoding)
            "-start_number", "0",
            "-hls_time", String.valueOf(segmentTime),
            "-hls_list_size", "0",
            "-f", "hls",
            "-hls_segment_filename", segmentPattern,
            playlistPath
        };

        ffmpeg.execute(command);

        File playlistFile = new File(playlistPath);
        if (!playlistFile.exists()) {
            throw new Exception("HLS playlist was not created");
        }
        
        // Fix Windows path separators in playlist file
        normalizePlaylistPaths(playlistFile);
    }
    
    /**
     * Normalize paths in HLS playlist file (convert Windows backslashes to forward slashes)
     */
    private void normalizePlaylistPaths(File playlistFile) throws IOException {
        if (!File.separator.equals("/")) {
            // Read playlist content
            StringBuilder content = new StringBuilder();
            try (java.io.BufferedReader reader = new java.io.BufferedReader(new java.io.FileReader(playlistFile))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    // Replace backslashes with forward slashes in segment references
                    if (!line.startsWith("#") && line.contains(File.separator)) {
                        line = line.replace(File.separator, "/");
                    }
                    content.append(line).append("\n");
                }
            }
            
            // Write back normalized content
            try (java.io.FileWriter writer = new java.io.FileWriter(playlistFile)) {
                writer.write(content.toString());
            }
        }
    }

    /**
     * Create master playlist (.m3u8) that references all quality variants
     * @param outputPath Output path for master playlist
     * @param qualities Array of quality labels
     * @param playlistPaths Array of playlist paths for each quality
     * @param bandwidths Array of bandwidth values (in bits per second)
     * @param resolutions Array of resolution strings (e.g., "640x360")
     */
    public void createMasterPlaylist(String outputPath, String[] qualities, 
                                     String[] playlistPaths, int[] bandwidths, 
                                     String[] resolutions) throws IOException {
        File masterPlaylist = new File(outputPath);
        masterPlaylist.getParentFile().mkdirs();

        try (FileWriter writer = new FileWriter(masterPlaylist)) {
            writer.write("#EXTM3U\n");
            writer.write("#EXT-X-VERSION:3\n");
            writer.write("\n");

            for (int i = 0; i < qualities.length; i++) {
                // Calculate average bandwidth (video + audio)
                int videoBandwidth = bandwidths[i];
                int audioBandwidth = 128000; // 128kbps for audio
                int totalBandwidth = videoBandwidth + audioBandwidth;

                writer.write("#EXT-X-STREAM-INF:BANDWIDTH=" + totalBandwidth);
                writer.write(",RESOLUTION=" + resolutions[i]);
                writer.write(",NAME=\"" + qualities[i] + "\"\n");
                writer.write(playlistPaths[i] + "\n");
                writer.write("\n");
            }
        }

        System.out.println("    ✓ Master playlist created: " + outputPath);
    }
}

