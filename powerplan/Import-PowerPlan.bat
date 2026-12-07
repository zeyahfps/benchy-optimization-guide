@echo off
:: Imports and activates the "Benchy" power plan (Benchy.pow must be in the same folder).

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "PLAN_GUID=140c6262-a6fb-4583-9e3a-a3b68735f659"
set "BALANCED=381b4222-f694-41f0-9685-ff5bb260df2e"

if not exist "%~dp0Benchy.pow" (
    echo Benchy.pow not found next to this script.
    pause
    exit /b 1
)

:: Remove an older copy so the import can reuse the same GUID
powercfg /setactive %BALANCED% >nul 2>&1
powercfg /delete %PLAN_GUID% >nul 2>&1

powercfg /import "%~dp0Benchy.pow" %PLAN_GUID%
if %errorlevel% neq 0 (
    echo Import failed.
    pause
    exit /b 1
)

powercfg /setactive %PLAN_GUID%
echo.
powercfg /getactivescheme
echo.
echo Done. To go back to default: powercfg /setactive %BALANCED%
pause
