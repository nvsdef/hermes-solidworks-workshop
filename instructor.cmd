@echo off
REM Double-click on the instructor/demo laptop: updates the kit and installs everything, including the example design standards.
cd /d "%~dp0"
git pull
powershell -ExecutionPolicy Bypass -File "%~dp0setup.ps1" -Instructor %*
pause
