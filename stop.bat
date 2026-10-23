@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

echo.
echo ========================================
echo    EShop - Stop Script
echo ========================================
echo.

set "BACKEND_PORT=8000"
set "FRONTEND_PORT=5173"

echo [1/2] Stopping backend - FastAPI...

set "found=0"
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":!BACKEND_PORT! " ^| findstr "LISTENING"') do (
    taskkill /PID %%a /F /T >nul 2>&1
    set "found=1"
)

if "!found!"=="1" (
    echo   V Backend stopped
) else (
    echo   ! Backend not running
)

timeout /t 2 /nobreak >nul
netstat -ano | findstr ":!BACKEND_PORT! " | findstr "LISTENING" >nul 2>&1
if !errorlevel! equ 0 (
    echo   X Port !BACKEND_PORT! still in use
) else (
    echo   V Port !BACKEND_PORT! released
)

echo.
echo [2/2] Stopping frontend - Vue 3 + Vite...

set "found=0"
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":!FRONTEND_PORT! " ^| findstr "LISTENING"') do (
    taskkill /PID %%a /F /T >nul 2>&1
    set "found=1"
)

if "!found!"=="1" (
    echo   V Frontend stopped
) else (
    echo   ! Frontend not running
)

timeout /t 2 /nobreak >nul
netstat -ano | findstr ":!FRONTEND_PORT! " | findstr "LISTENING" >nul 2>&1
if !errorlevel! equ 0 (
    echo   X Port !FRONTEND_PORT! still in use
) else (
    echo   V Port !FRONTEND_PORT! released
)

echo.
echo ========================================
echo    All services stopped
echo ========================================
echo.
echo   Restart: start.bat
echo.
pause
