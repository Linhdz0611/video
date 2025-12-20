@echo off
echo ============================================
echo OPEN FIREWALL FOR VIDEO SERVER
echo ============================================
echo.
echo This script will open firewall ports for:
echo - TCP Port 9000 (Server communication)
echo - UDP Port 9001 (Worker heartbeat)
echo.
echo NOTE: This requires ADMINISTRATOR privileges
echo       Right-click this file and select "Run as administrator"
echo.
pause

echo.
echo [1] Checking current firewall rules...
echo ============================================
netsh advfirewall firewall show rule name="Video Server TCP" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ TCP rule already exists
    netsh advfirewall firewall delete rule name="Video Server TCP"
    echo   Old rule deleted, creating new one...
) else (
    echo ✗ TCP rule not found, creating...
)

netsh advfirewall firewall show rule name="Video Server UDP" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ UDP rule already exists
    netsh advfirewall firewall delete rule name="Video Server UDP"
    echo   Old rule deleted, creating new one...
) else (
    echo ✗ UDP rule not found, creating...
)

echo.
echo [2] Creating firewall rules...
echo ============================================
netsh advfirewall firewall add rule name="Video Server TCP" dir=in action=allow protocol=TCP localport=9000
if %errorlevel% equ 0 (
    echo ✅ TCP Port 9000 opened successfully
) else (
    echo ❌ Failed to open TCP Port 9000
    echo    Please run this script as Administrator
    pause
    exit /b 1
)

netsh advfirewall firewall add rule name="Video Server UDP" dir=in action=allow protocol=UDP localport=9001
if %errorlevel% equ 0 (
    echo ✅ UDP Port 9001 opened successfully
) else (
    echo ❌ Failed to open UDP Port 9001
    echo    Please run this script as Administrator
    pause
    exit /b 1
)

echo.
echo [3] Verifying firewall rules...
echo ============================================
netsh advfirewall firewall show rule name="Video Server TCP"
echo.
netsh advfirewall firewall show rule name="Video Server UDP"

echo.
echo ============================================
echo ✅ FIREWALL CONFIGURATION COMPLETED
echo ============================================
echo.
echo Your server is now ready to accept connections from remote workers!
echo Server IP: Check with "ipconfig" command
echo.
pause
