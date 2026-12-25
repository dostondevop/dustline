@echo off
setlocal
title Dustline: set up
cd /d "%~dp0"
set "G=godot\Godot_v4.8-stable_win64_console.exe"
set "DL=%USERPROFILE%\Downloads"
echo.
echo  Dustline: setting up on this computer. Nothing outside this folder is changed.
echo.
echo  [1/4] Files
if not exist "%G%" call :part2
if not exist "project\models\green" call :part2
if not exist "%G%" goto missing
if not exist "project\models\green" goto missing
echo        project, models and Godot: ok
echo  [2/4] The game as an app
if exist "app\Dustline.exe" goto appok
for %%Z in ("%~dp0Dustline-v*.zip" "%~dp0..\Dustline-v*.zip" "%DL%\Dustline-v*.zip") do if exist "%%~fZ" set "APP=%%~fZ"
if not defined APP goto noapp
if not exist app mkdir app
echo        unpacking "%APP%"
tar -xf "%APP%" -C app
if not exist "app\Dustline.exe" goto noapp
:appok
echo        app: ok
goto git
:noapp
echo        no Dustline-v....zip found in Downloads. Not a problem:
echo        "2 Play Dustline" then starts the game from the project.
:git
echo  [3/4] Git
where git >nul 2>nul
if errorlevel 1 (echo        Git is MISSING. The game works without it, but changes cannot be fetched or sent.& echo        Get it here: https://git-scm.com/download/win) else (echo        Git: ok)
echo  [4/4] Checking the project, about a minute...
"%G%" --headless --path project --import >setup-log.txt 2>&1
"%G%" --headless --path project -s res://tests/check.gd >>setup-log.txt 2>&1
findstr /c:"bad=0" setup-log.txt >nul
if errorlevel 1 goto bad
echo        project: ok
echo.
echo  READY. Next: double click "2 Play Dustline".
goto done
:part2
for %%Z in ("%~dp0Dustline-laptop-2.zip" "%~dp0..\Dustline-laptop-2.zip" "%DL%\Dustline-laptop-2.zip") do if exist "%%~fZ" (
	echo        unpacking "%%~fZ", please wait
	tar -xf "%%~fZ" -C "%~dp0.."
	exit /b
)
exit /b
:missing
echo.
echo  The second file is missing. Put Dustline-laptop-2.zip into your Downloads folder
echo  and start this again.
goto done
:bad
echo.
echo  Something is wrong with the project. Please send me the file setup-log.txt
:done
echo.
if not "%1"=="quiet" pause
