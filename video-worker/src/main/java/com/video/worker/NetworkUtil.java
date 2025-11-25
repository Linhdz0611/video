package com.video.worker;

import java.net.InetAddress;
import java.net.NetworkInterface;
import java.net.SocketException;
import java.net.UnknownHostException;
import java.util.Enumeration;

/**
 * Network utility for detecting WiFi IPv4 address
 */
public class NetworkUtil {
    
    /**
     * Get IPv4 address from WiFi adapter (not Ethernet)
     * Priority: WiFi > WLAN > Wireless > First non-loopback
     */
    public static String getWiFiIPv4Address() {
        try {
            // Try to find WiFi/WLAN interface first
            String wifiIP = findInterfaceIP("Wi-Fi", "WLAN", "Wireless", "802.11");
            if (wifiIP != null) {
                return wifiIP;
            }
            
            // Fallback: get first non-loopback, non-Ethernet IPv4
            return getFirstNonLoopbackIPv4();
            
        } catch (Exception e) {
            System.err.println("Failed to detect WiFi IP: " + e.getMessage());
            // Ultimate fallback
            try {
                return InetAddress.getLocalHost().getHostAddress();
            } catch (Exception ex) {
                return "127.0.0.1";
            }
        }
    }
    
    /**
     * Find IP address from network interfaces matching given names
     */
    private static String findInterfaceIP(String... interfaceNames) throws SocketException {
        Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
        
        while (interfaces.hasMoreElements()) {
            NetworkInterface ni = interfaces.nextElement();
            String displayName = ni.getDisplayName().toLowerCase();
            String name = ni.getName().toLowerCase();
            
            // Check if this is a WiFi interface
            boolean isWiFi = false;
            for (String ifName : interfaceNames) {
                String lowerIfName = ifName.toLowerCase();
                if (displayName.contains(lowerIfName) || name.contains(lowerIfName)) {
                    isWiFi = true;
                    break;
                }
            }
            
            if (!isWiFi) {
                continue;
            }
            
            // Skip if interface is down or loopback
            if (!ni.isUp() || ni.isLoopback()) {
                continue;
            }
            
            // Get IPv4 address from this interface
            Enumeration<InetAddress> addresses = ni.getInetAddresses();
            while (addresses.hasMoreElements()) {
                InetAddress addr = addresses.nextElement();
                
                // Only IPv4, not loopback, not link-local
                if (addr.getAddress().length == 4 && 
                    !addr.isLoopbackAddress() && 
                    !addr.isLinkLocalAddress()) {
                    
                    String ip = addr.getHostAddress();
                    System.out.println("✓ Detected WiFi IP: " + ip + " (Interface: " + ni.getDisplayName() + ")");
                    return ip;
                }
            }
        }
        
        return null;
    }
    
    /**
     * Get first non-loopback IPv4 address (excluding Ethernet if possible)
     */
    private static String getFirstNonLoopbackIPv4() throws SocketException, UnknownHostException {
        Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
        String fallbackIP = null;

        while (interfaces.hasMoreElements()) {
            NetworkInterface ni = interfaces.nextElement();

            if (!ni.isUp() || ni.isLoopback()) {
                continue;
            }

            String displayName = ni.getDisplayName().toLowerCase();
            boolean isEthernet = displayName.contains("ethernet") || displayName.contains("eth");

            Enumeration<InetAddress> addresses = ni.getInetAddresses();
            while (addresses.hasMoreElements()) {
                InetAddress addr = addresses.nextElement();

                if (addr.getAddress().length == 4 &&
                    !addr.isLoopbackAddress() &&
                    !addr.isLinkLocalAddress()) {

                    String ip = addr.getHostAddress();

                    // Prefer non-Ethernet
                    if (!isEthernet) {
                        System.out.println("✓ Detected IP: " + ip + " (Interface: " + ni.getDisplayName() + ")");
                        return ip;
                    }

                    // Save as fallback
                    if (fallbackIP == null) {
                        fallbackIP = ip;
                    }
                }
            }
        }

        if (fallbackIP != null) {
            System.out.println("✓ Using fallback IP: " + fallbackIP);
            return fallbackIP;
        }

        // Last resort
        return InetAddress.getLocalHost().getHostAddress();
    }
    
    /**
     * Print all available network interfaces (for debugging)
     */
    public static void printAllInterfaces() {
        try {
            System.out.println("\n=== Available Network Interfaces ===");
            Enumeration<NetworkInterface> interfaces = NetworkInterface.getNetworkInterfaces();
            
            while (interfaces.hasMoreElements()) {
                NetworkInterface ni = interfaces.nextElement();
                System.out.println("\nInterface: " + ni.getDisplayName());
                System.out.println("  Name: " + ni.getName());
                System.out.println("  Up: " + ni.isUp());
                System.out.println("  Loopback: " + ni.isLoopback());
                
                Enumeration<InetAddress> addresses = ni.getInetAddresses();
                while (addresses.hasMoreElements()) {
                    InetAddress addr = addresses.nextElement();
                    System.out.println("  Address: " + addr.getHostAddress() + 
                                     " (IPv" + (addr.getAddress().length == 4 ? "4" : "6") + ")");
                }
            }
            System.out.println("=====================================\n");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

