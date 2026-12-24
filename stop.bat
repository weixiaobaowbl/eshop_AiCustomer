@echo off
title EShop - Stop
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\services.ps1" stop
echo.
pause
