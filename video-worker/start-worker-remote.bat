@echo off
REM ============================================
REM QUICK START WORKER - REMOTE CONNECTION
REM ============================================
echo.
echo ============================================
echo   VIDEO WORKER - REMOTE QUICK START
echo ============================================
echo.

REM ============================================
REM CONFIGURATION - EDIT THESE VALUES
REM ============================================

REM Server IP (IP cua may Server)
SET SERVER_IP=10.10.58.168

REM Worker Name (dat ten khac cho moi worker)
SET WORKER_NAME=worker-remote-001

REM Worker TCP Port (moi worker dung port khac: 9002, 9003, 9004...)
SET WORKER_PORT=9002

REM FFmpeg Path (duong dan FFmpeg tren may Worker)
SET FFMPEG_PATH=C:/ffmpeg-2025-09-10-git-c1dc2e2b7c-full_build/bin/ffmpeg.exe

REM ============================================

echo [CONFIG] Server IP: %SERVER_IP%
echo [CONFIG] Worker Name: %WORKER_NAME%
echo [CONFIG] Worker Port: %WORKER_PORT%
echo [CONFIG] FFmpeg: %FFMPEG_PATH%
echo.

REM Create temporary config file
echo [1] Creating temporary worker configuration...
echo server.host=%SERVER_IP%> config\worker.properties.temp
echo server.tcp.port=9000>> config\worker.properties.temp
echo server.udp.port=9001>> config\worker.properties.temp
echo worker.name=%WORKER_NAME%>> config\worker.properties.temp
echo worker.tcp.port=%WORKER_PORT%>> config\worker.properties.temp
echo worker.max.concurrent.jobs=3>> config\worker.properties.temp
echo ffmpeg.path=%FFMPEG_PATH%>> config\worker.properties.temp
echo.

REM Backup original config
if exist config\worker.properties (
    echo [2] Backing up original worker.properties...
    copy /Y config\worker.properties config\worker.properties.backup >nul
)

REM Use temporary config
echo [3] Applying temporary configuration...
copy /Y config\worker.properties.temp config\worker.properties >nul
del config\worker.properties.temp
echo.

REM Check if JAR exists
if not exist target\video-worker-1.0-SNAPSHOT-jar-with-dependencies.jar (
    echo [4] JAR file not found! Building project...
    call mvn clean package -DskipTests
    if errorlevel 1 (
        echo.
        echo ============================================
        echo   BUILD FAILED!
        echo ============================================
        echo Please check Maven output above for errors.
        pause
        exit /b 1
    )
) else (
    echo [4] JAR file found, skipping build...
)
echo.

REM Test connection to server
echo [5] Testing connection to server...
echo    Pinging %SERVER_IP%...
ping -n 1 %SERVER_IP% >nul
if errorlevel 1 (
    echo.
    echo ============================================
    echo   WARNING: Cannot ping server!
    echo ============================================
    echo Server IP: %SERVER_IP%
    echo.
    echo Possible issues:
    echo - Server is not running
    echo - Not on same network
    echo - Firewall blocking ping
    echo.
    echo Continue anyway? (Y/N)
    set /p continue=
    if /i not "%continue%"=="Y" (
        goto restore
    )
) else (
    echo    [OK] Server is reachable
)
echo.

REM Start worker
echo ============================================
echo   STARTING WORKER
echo ============================================
echo Worker will connect to: %SERVER_IP%:9000
echo Press Ctrl+C to stop worker
echo.
pause

java -jar target\video-worker-1.0-SNAPSHOT-jar-with-dependencies.jar

REM Restore original config on exit
:restore
echo.
echo ============================================
echo   RESTORING ORIGINAL CONFIGURATION
echo ============================================
if exist config\worker.properties.backup (
    copy /Y config\worker.properties.backup config\worker.properties >nul
    del config\worker.properties.backup
    echo [OK] Original configuration restored
) else (
    echo [INFO] No backup found
)
echo.
echo Worker stopped.
pause
