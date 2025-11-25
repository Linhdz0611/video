@echo off
echo.
echo ========================================
echo   TEST SERVER-ONLY MODE
echo ========================================
echo.
echo This will:
echo   1. Cleanup all workers
echo   2. Start server only
echo   3. Server will process videos itself
echo.

echo Step 1: Cleanup workers...
call cleanup-workers.bat

echo.
echo Step 2: Kill old Java processes...
taskkill /F /IM java.exe 2>nul

echo.
echo Step 3: Starting server...
echo.
echo ========================================
echo   SERVER STARTING (NO WORKERS)
echo ========================================
echo.
echo Upload a video to test server processing
echo Dashboard: http://localhost:8080/video-server/dashboard
echo Upload: http://localhost:8080/video-server/upload
echo.

cd video-server
call mvn jetty:run
cd ..

