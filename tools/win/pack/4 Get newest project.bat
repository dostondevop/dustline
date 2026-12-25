@echo off
title Dustline: get the newest project
cd /d "%~dp0project"
where git >nul 2>nul
if errorlevel 1 (echo  Git is missing. Get it here: https://git-scm.com/download/win& pause& exit /b)
echo  Getting the newest project files from GitHub. The first time, a window asks you to sign in to GitHub.
git pull --rebase origin master
if errorlevel 1 (echo.& echo  That did not work. Nothing was lost. Ask Claude to look at it.& pause& exit /b)
"..\godot\Godot_v4.8-stable_win64_console.exe" --headless --path . --import >nul 2>&1
echo.
echo  Done. New unit models are built by Claude or with tools/setup.sh.
pause
