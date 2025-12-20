@echo off
echo ============================================
echo NETWORK TROUBLESHOOTING - WORKER TO SERVER
echo ============================================
echo.

echo [STEP 1] Check Server IP Address
echo ============================================
echo Looking for WiFi IP address...
echo.
ipconfig | findstr /i "Wireless" /a
ipconfig | findstr /i "IPv4 Address" /a
echo.
echo ⚠ Make sure Worker is using the CORRECT IP from above
echo.
pause

echo.
echo [STEP 2] Check WiFi Connection
echo ============================================
netsh wlan show interfaces
echo.
echo ⚠ Make sure Server is connected to WiFi
echo.
pause

echo.
echo [STEP 3] Check Firewall for ICMP (Ping)
echo ============================================
echo Checking if Windows Firewall blocks ping...
netsh advfirewall firewall show rule name="File and Printer Sharing (Echo Request - ICMPv4-In)" | findstr /i "Enabled Action"
echo.
echo If you see "Enabled: No", ping is blocked by firewall
echo.
pause

echo.
echo [STEP 4] Enable Ping on Server (Optional)
echo ============================================
set /p enableping="Do you want to enable ping on this server? (Y/N): "
if /i "%enableping%"=="Y" (
    echo Enabling ping...
    netsh advfirewall firewall set rule name="File and Printer Sharing (Echo Request - ICMPv4-In)" new enable=yes
    if %errorlevel% equ 0 (
        echo ✅ Ping enabled successfully
    ) else (
        echo ❌ Failed - Please run as Administrator
    )
) else (
    echo Skipped
)
echo.
pause

echo.
echo [STEP 5] Test Ping Locally
echo ============================================
echo Testing if server can ping itself...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4 Address" ^| findstr "172.21"') do (
    set SERVER_IP=%%a
    set SERVER_IP=!SERVER_IP: =!
)
echo Server IP: %SERVER_IP%
echo.
ping %SERVER_IP% -n 2
echo.
if %errorlevel% equ 0 (
    echo ✅ Server can ping itself - Network adapter is OK
) else (
    echo ❌ Server cannot ping itself - Network problem
)
echo.
pause

echo.
echo [STEP 6] Check Router AP Isolation
echo ============================================
echo AP Isolation (Client Isolation) prevents devices from seeing each other
echo.
echo To check:
echo 1. Open Router admin page (usually 192.168.1.1 or 172.21.0.1)
echo 2. Look for settings:
echo    - "AP Isolation" - Should be DISABLED
echo    - "Client Isolation" - Should be DISABLED  
echo    - "Wireless Isolation" - Should be DISABLED
echo 3. If enabled, DISABLE it and restart router
echo.
echo Common router URLs:
echo - TP-Link: http://tplinkwifi.net or http://192.168.0.1
echo - Asus: http://router.asus.com or http://192.168.1.1
echo - Netgear: http://www.routerlogin.net or http://192.168.1.1
echo - D-Link: http://192.168.0.1
echo.
pause

echo.
echo [STEP 7] Network Discovery Settings
echo ============================================
echo Checking network profile...
echo.
Get-NetConnectionProfile | Format-Table
echo.
echo If NetworkCategory is "Public":
echo - Windows blocks network discovery
echo - Change to "Private" for better connectivity
echo.
set /p changenetwork="Change network to Private? (Y/N): "
if /i "%changenetwork%"=="Y" (
    powershell -Command "Set-NetConnectionProfile -NetworkCategory Private"
    echo ✅ Changed to Private network
) else (
    echo Skipped
)
echo.
pause

echo.
echo ============================================
echo TROUBLESHOOTING SUMMARY
echo ============================================
echo.
echo ✅ Things to check on WORKER machine:
echo    1. Connected to same WiFi: Zone Six-19PNX-5G
echo    2. IP should be: 172.21.x.x (same subnet)
echo    3. Try ping: ping 172.21.0.163
echo    4. If ping fails but telnet works: OK, Worker will still connect!
echo.
echo ⚠ Common issues:
echo    1. AP Isolation ON in router → Turn it OFF
echo    2. Public network profile → Change to Private
echo    3. Different WiFi network → Connect to same WiFi
echo    4. Firewall blocks ports → Run open-firewall-admin.bat
echo.
echo 💡 Pro tip: Even if ping fails, Worker might still connect!
echo    Ping uses ICMP, but Worker uses TCP/UDP
echo    Try running Worker anyway and check the logs
echo.
pause
