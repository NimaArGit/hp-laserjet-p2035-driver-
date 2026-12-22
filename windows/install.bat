@echo off
:: ============================================================================
:: HP LaserJet P2035 / P2035n - Windows (7 / 8 / 8.1 / 10 / 11 x64) Installer
:: ============================================================================
setlocal
chcp 65001 >nul
title HP LaserJet P2035 - Driver Installer

:: Check Administrator privileges and self-elevate if needed
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs"
    exit /b %errorlevel%
)

cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
set "EXIT_CODE=%errorlevel%"

echo.
if %EXIT_CODE% neq 0 (
    echo [ERROR] Installation exited with code %EXIT_CODE%.
) else (
    echo [OK] Setup finished.
)
pause
exit /b %EXIT_CODE%
