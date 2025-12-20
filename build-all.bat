@echo off
echo ============================================
echo   Building All Projects
echo ============================================
echo.

echo [1/2] Building Worker...
cd video-worker
call mvn clean package -DskipTests
if errorlevel 1 (
    echo.
    echo ❌ Worker build failed!
    pause
    exit /b 1
)
echo ✓ Worker build successful
echo.

echo [2/2] Building Server...
cd ../video-server
call mvn clean package -DskipTests
if errorlevel 1 (
    echo.
    echo ❌ Server build failed!
    pause
    exit /b 1
)
echo ✓ Server build successful
echo.

echo ============================================
echo   ✅ All builds successful!
echo ============================================
echo.
echo Next steps:
echo 1. Start server: cd video-server && mvn jetty:run
echo 2. Start worker: cd video-worker && java -jar target/video-worker-fat.jar
echo.
pause

