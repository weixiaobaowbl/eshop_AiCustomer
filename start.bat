@echo off
title EShop - Start
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\services.ps1" start
echo.
pause
