@echo off
rem Publishes every song and photo waiting in media\inbox.
node "%~dp0src\cli.js" add
echo.
pause
