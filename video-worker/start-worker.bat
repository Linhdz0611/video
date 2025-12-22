@echo off
REM ============================================
REM Video Worker Startup Script for Windows
REM ============================================

REM Default configuration
set SERVER_HOST=10.10.58.168
set SERVER_PORT=9000
set WORKER_NAME=worker-001
set WORKER_PORT=9002
set FFMPEG_PATH=C:/ffmpeg-2025-09-10-git-c1dc2e2b7c-full_build/bin/ffmpeg.exe
set JAR_FILE=video-worker-fat.jar

REM Parse command line arguments
if "%1"=="" goto use_defaults

REM User provided server host
set SERVER_HOST=%1

if not "%2"=="" (
    set WORKER_NAME=%2
)

if not "%3"=="" (
    set WORKER_PORT=%3
)

:use_defaults
echo.
echo ========================================
echo   VIDEO CONVERSION WORKER
echo ========================================
echo Server: %SERVER_HOST%:%SERVER_PORT%
echo Worker Name: %WORKER_NAME%
echo Worker Port: %WORKER_PORT%
echo Mode: TCP + UDP Heartbeat
echo ========================================
echo.

REM Check if JAR exists
if not exist target\%JAR_FILE% (
    echo [ERROR] %JAR_FILE% not found!
    echo Please build the project first:
    echo   mvn clean package -DskipTests
    echo.
    pause
    exit /b 1
)

REM Create temporary config
echo [INFO] Creating worker configuration...
(
echo server.host=%SERVER_HOST%
echo server.tcp.port=%SERVER_PORT%
echo server.udp.port=9001
echo worker.name=%WORKER_NAME%
echo worker.tcp.port=%WORKER_PORT%
echo worker.max.concurrent.jobs=3
echo ffmpeg.path=%FFMPEG_PATH%
) > config\worker.properties.temp

REM Backup original config
if exist config\worker.properties (
    copy /Y config\worker.properties config\worker.properties.backup >nul 2>&1
)

REM Use temporary config
copy /Y config\worker.properties.temp config\worker.properties >nul
del config\worker.properties.temp

REM Test connection (quick ping)
echo [INFO] Testing connection to %SERVER_HOST%...
ping -n 1 -w 1000 %SERVER_HOST% >nul 2>&1
if errorlevel 1 (
    echo [WARNING] Cannot ping %SERVER_HOST% - but will try to connect anyway
    echo.
) else (
    echo [OK] Server is reachable
    echo.
)

REM Start worker
echo [INFO] Starting worker...
echo Press Ctrl+C to stop
echo.

java -Xmx1024m -jar target\%JAR_FILE%

REM Cleanup on exit
echo.
echo [INFO] Restoring original configuration...
if exist config\worker.properties.backup (
    copy /Y config\worker.properties.backup config\worker.properties >nul 2>&1
    del config\worker.properties.backup >nul 2>&1
    echo [OK] Configuration restored
)

echo.
echo Worker stopped.
pause
