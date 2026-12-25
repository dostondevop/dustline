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
call :find "%DL%"
call :find "%~dp0.."
call :find "."
if not defined APP goto noapp
if not exist app mkdir app
echo        unpacking "%APP%"
call :unzip "%APP%" app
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
call :try "%~dp0Dustline-laptop-2.zip"
call :try "%~dp0..\Dustline-laptop-2.zip"
call :try "%DL%\Dustline-laptop-2.zip"
exit /b
:try
if not exist "%~1" exit /b
if exist "project\models\green" if exist "%G%" exit /b
echo        unpacking "%~1", please wait
call :unzip "%~1" ".."
exit /b
:find
for /f "delims=" %%Z in ('dir /b /o:d "%~1\Dustline-v*.zip" 2^>nul') do set "APP=%~1\%%Z"
exit /b
:unzip
if not exist "%SystemRoot%\System32\tar.exe" goto oldzip
"%SystemRoot%\System32\tar.exe" -xf "%~1" -C "%~2"
exit /b
:oldzip
powershell -NoProfile -Command "Expand-Archive -LiteralPath '%~1' -DestinationPath '%~2' -Force"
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
