@echo off
powershell.exe -NoLogo -NoProfile -File "%~dp0OpenGame.ps1" Start
if errorlevel 1 pause
