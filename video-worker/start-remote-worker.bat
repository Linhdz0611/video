@echo off
REM ==============================================
REM Quick Start Script for Remote Worker
REM ==============================================

echo.
echo ============================================
echo   VIDEO WORKER - REMOTE MACHINE SETUP
echo ============================================
echo.

REM Check if running from correct directory
if not exist "target\video-worker-fat.jar" (
    echo [ERROR] video-worker-fat.jar not found!
    echo Please build the project first:
    echo   mvn clean package -DskipTests
    echo.
    pause
    exit /b 1
)

REM Check config file
if not exist "config\worker.properties" (
    echo [ERROR] config/worker.properties not found!
    echo Please create it from the example:
    echo   copy config\worker.properties.remote-example config\worker.properties
    echo Then edit it with your server IP address.
    echo.
    pause
    exit /b 1
)

REM Display current configuration
echo Current Configuration:
echo ----------------------------------------
type config\worker.properties | findstr /v "^#" | findstr /v "^$"
echo ----------------------------------------
echo.

REM Confirm before starting
echo IMPORTANT: Make sure server.host is set to the correct Server IP!
echo.
set /p confirm="Start worker with above configuration? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo Worker start cancelled.
    pause
    exit /b 0
)

echo.
echo Starting worker...
echo.
java -jar target/video-worker-fat.jar

pause
