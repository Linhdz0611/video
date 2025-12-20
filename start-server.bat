@echo off
echo ============================================
echo   VIDEO PROCESSING PLATFORM - SERVER
echo ============================================
echo.
cd video-server
echo Starting server...
mvn jetty:run
pause

