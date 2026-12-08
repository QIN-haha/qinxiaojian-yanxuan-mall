@echo off
chcp 65001 >nul
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1"
set BUILD_EXIT=%errorlevel%
if not "%1"=="nopause" pause
exit /b %BUILD_EXIT%
