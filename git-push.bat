@echo off
echo.
echo ========================================
echo   GIT PUSH TO GITHUB
echo ========================================
echo.

REM Check if git is initialized
if not exist .git (
    echo Git not initialized. Initializing...
    git init
    echo.
)

REM Check if remote exists
git remote -v | findstr origin >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Remote 'origin' not found!
    echo.
    set /p REPO_URL="Enter GitHub repository URL: "
    git remote add origin %REPO_URL%
    echo Remote added: %REPO_URL%
    echo.
)

REM Show status
echo Current status:
echo ----------------------------------------
git status
echo ----------------------------------------
echo.

REM Confirm
set /p CONFIRM="Do you want to commit and push? (y/n): "
if /i not "%CONFIRM%"=="y" (
    echo Cancelled.
    pause
    exit /b
)

REM Get commit message
echo.
set /p COMMIT_MSG="Enter commit message: "
if "%COMMIT_MSG%"=="" (
    set COMMIT_MSG=Update code
)

REM Add all files
echo.
echo Adding files...
git add .

REM Commit
echo.
echo Committing...
git commit -m "%COMMIT_MSG%"

REM Push
echo.
echo Pushing to GitHub...
git branch -M main
git push -u origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo   PUSH SUCCESS!
    echo ========================================
    echo.
    echo Your code is now on GitHub!
    echo.
) else (
    echo.
    echo ========================================
    echo   PUSH FAILED!
    echo ========================================
    echo.
    echo Check your credentials or network.
    echo.
)

pause

