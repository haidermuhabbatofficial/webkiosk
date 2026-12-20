@echo off
setlocal
rem Kiosk - double-click setup for Windows.
rem Optional: SETUP-WINDOWS.cmd -Site "https://example.com" -Pin 1234
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\setup-windows.ps1" %* -PauseAtEnd
endlocal
