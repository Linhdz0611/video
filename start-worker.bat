@echo off
echo ============================================
echo   VIDEO PROCESSING PLATFORM - WORKER
echo ============================================
echo.
cd video-worker
echo Building worker...
call mvn clean package -DskipTests
echo.
echo Starting worker...
java -jar target/video-worker-fat.jar
pause

