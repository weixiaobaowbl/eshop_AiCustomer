@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

echo.
echo ========================================
echo    EShop - Start Script
echo ========================================
echo.

set "BASE=%~dp0"
set "BACKEND_PORT=8000"
set "FRONTEND_PORT=5173"

REM Check backend port
netstat -ano | findstr ":!BACKEND_PORT! " | findstr "LISTENING" >nul 2>&1
if !errorlevel! equ 0 (
    echo [1/2] Backend already running on port !BACKEND_PORT!
    goto :start_frontend
)

echo [1/2] Starting backend - FastAPI...

if not exist "!BASE!backend\.env" (
    echo   X backend\.env not found
    echo     Run: copy backend\.env.example backend\.env
    pause
    exit /b 1
)

cd /d "!BASE!backend"
start "eshop-backend" /B cmd /c uvicorn app.main:app --reload --host 0.0.0.0 --port !BACKEND_PORT!
echo   V Backend started on port !BACKEND_PORT!

:start_frontend
echo.

netstat -ano | findstr ":!FRONTEND_PORT! " | findstr "LISTENING" >nul 2>&1
if !errorlevel! equ 0 (
    echo [2/2] Frontend already running on port !FRONTEND_PORT!
    goto :done
)

echo [2/2] Starting frontend - Vue 3 + Vite...

if not exist "!BASE!frontend\node_modules" (
    echo   Installing frontend dependencies...
    cd /d "!BASE!frontend"
    call npm install
)

cd /d "!BASE!frontend"
start "eshop-frontend" /B cmd /c npm run dev
echo   V Frontend started on port !FRONTEND_PORT!

:done
cd /d "!BASE!"
echo.
echo ========================================
echo    Started!
echo ========================================
echo.
echo   Frontend:  http://localhost:!FRONTEND_PORT!
echo   Backend:   http://localhost:!BACKEND_PORT!
echo   API Docs:  http://localhost:!BACKEND_PORT!/docs
echo.
echo   Stop:      stop.bat
echo.
pause
