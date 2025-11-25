package com.video.worker;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.file.Files;
import java.nio.file.Paths;

public class FFmpegExecutor {
    private String ffmpegPath;

    public FFmpegExecutor(String ffmpegPath) {
        this.ffmpegPath = ffmpegPath;
    }

    public static boolean isInstalled(String ffmpegPath) {
        try {
            ProcessBuilder pb = new ProcessBuilder(ffmpegPath, "-version");
            Process process = pb.start();
            int exitCode = process.waitFor();
            return exitCode == 0;
        } catch (Exception e) {
            return false;
        }
    }

    public void execute(String[] command) throws Exception {
        // Verify input file exists if present
        for (int i = 0; i < command.length - 1; i++) {
            if ("-i".equals(command[i])) {
                String inputFile = command[i + 1];
                if (!Files.exists(Paths.get(inputFile))) {
                    throw new Exception("Input file not found: " + inputFile);
                }
                System.out.println("    ✓ Input file: " + inputFile);
                break;
            }
        }

        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);

        Process process = pb.start();

        // Capture FFmpeg output
        StringBuilder output = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                output.append(line).append("\n");
                // Print errors from FFmpeg
                if (line.contains("Error") || line.contains("error") || 
                    line.contains("not found") || line.contains("No such")) {
                    System.out.println("    FFmpeg: " + line);
                }
            }
        }

        int exitCode = process.waitFor();

        if (exitCode != 0) {
            System.out.println("    FFmpeg output: " + output.toString().substring(0, Math.min(200, output.length())));
            throw new Exception("FFmpeg process exited with code " + exitCode);
        }
    }
}