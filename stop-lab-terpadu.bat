@echo off
title Stop Lab Terpadu Server
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop-lab-terpadu.ps1"
echo.
pause
