@echo off
echo.
echo ========================================
echo   GIT INITIALIZATION
echo ========================================
echo.

REM Check if git is installed
git --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Git is not installed!
    echo.
    echo Download Git from: https://git-scm.com/downloads
    echo.
    pause
    exit /b 1
)

echo Git version:
git --version
echo.

REM Check if already initialized
if exist .git (
    echo Git already initialized!
    echo.
    git remote -v
    echo.
    set /p REINIT="Do you want to reinitialize? (y/n): "
    if /i not "%REINIT%"=="y" (
        echo Cancelled.
        pause
        exit /b
    )
    rmdir /s /q .git
)

REM Initialize
echo Initializing Git repository...
git init
echo.

REM Configure user (if not set)
git config user.name >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Git user not configured.
    set /p GIT_NAME="Enter your name: "
    set /p GIT_EMAIL="Enter your email: "
    git config --global user.name "%GIT_NAME%"
    git config --global user.email "%GIT_EMAIL%"
    echo.
    echo Git user configured!
)

echo Current Git user:
git config user.name
git config user.email
echo.

REM Add remote
echo.
set /p REPO_URL="Enter GitHub repository URL (or press Enter to skip): "
if not "%REPO_URL%"=="" (
    git remote add origin %REPO_URL%
    echo Remote added: %REPO_URL%
    echo.
)

REM Show status
echo.
echo ========================================
echo   INITIALIZATION COMPLETE!
echo ========================================
echo.
echo Next steps:
echo   1. Review files: git status
echo   2. Add files: git add .
echo   3. Commit: git commit -m "Initial commit"
echo   4. Push: git push -u origin main
echo.
echo Or use: git-push.bat
echo.

pause

