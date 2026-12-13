@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process cmd.exe -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)
set /p ONAY="Zapret TR klasoru ve tum servisler tamamen silinecek. Emin misiniz? (E/H): "
if /i not "%ONAY%"=="E" exit /b
cd /d C:\
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\uninstall_all.ps1"
