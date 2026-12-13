@echo off
title 3D Portfolio - Local Preview
echo.
echo   Starting local preview server...
echo   Browser will open http://localhost:8080/
echo   Keep this window open. Closing it stops the server.
echo.
start "" http://localhost:8080/
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1"
pause
