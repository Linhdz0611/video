@echo off
echo.
echo ========================================
echo   CLEANUP ALL WORKERS
echo ========================================
echo.
echo This will remove all workers from database
echo Server will process videos itself
echo.

mysql -u root -p video_processing < cleanup-workers.sql

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo   CLEANUP SUCCESS!
    echo ========================================
    echo.
    echo All workers removed.
    echo Server will now process videos itself.
    echo.
) else (
    echo.
    echo ========================================
    echo   CLEANUP FAILED!
    echo ========================================
    echo.
)

pause

