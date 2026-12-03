@echo off
REM Double-click on an attendee laptop: updates the kit and installs everything except the example design standards.
cd /d "%~dp0"
git pull
powershell -ExecutionPolicy Bypass -File "%~dp0setup.ps1" %*
pause
