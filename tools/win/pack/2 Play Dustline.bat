@echo off
cd /d "%~dp0"
if exist "app\Dustline.exe" goto app
start "" "godot\Godot_v4.8-stable_win64.exe" --path "project"
exit /b
:app
cd app
start "" "Dustline.exe"
