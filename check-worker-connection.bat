@echo off
echo ============================================
echo WORKER CONNECTION CHECKER
echo ============================================
echo.

echo [1] Server IP Address:
echo ============================================
ipconfig | findstr /i "IPv4 Address"
echo.

echo [2] Connection Type:
echo ============================================
echo WiFi Adapter:
netsh wlan show interfaces | findstr /i "SSID State Signal"
echo.
echo Ethernet Adapter:
netsh interface show interface | findstr /i "Ethernet Connected"
echo.

echo [3] Active Network Connections to Port 9000:
echo ============================================
netstat -ano | findstr ":9000"
echo.

echo [4] Active Network Connections to Port 9001:
echo ============================================
netstat -ano | findstr ":9001"
echo.

echo ============================================
echo How to read the results:
echo ============================================
echo - IPv4 Address shows your server IPs
echo   * WiFi: Check "Wireless LAN adapter Wi-Fi"
echo   * Ethernet: Check "Ethernet adapter Ethernet"
echo.
echo - Connection Type shows which adapter is CONNECTED
echo   * WiFi: Look for "State: connected"
echo   * Ethernet: Look for "Ethernet Connected"
echo.
echo - Active connections show which workers are connected
echo   * LISTENING = Server is ready to accept connections
echo   * ESTABLISHED = Worker is actively connected
echo   * Remote Address shows worker's IP address
echo.
pause
