@echo off
rem Starts the AutoHotkey helper that maps F8 / mouse side buttons to a double middle-click.
rem Close it from the tray icon when you are done playing.
cd /d "%~dp0"

if exist "%~dp0AutoHotkey64.exe" (
    start "" "%~dp0AutoHotkey64.exe" "%~dp0NoSplitScreenHotkey.ahk"
    exit /b
)

for %%P in ("%ProgramFiles%\AutoHotkey\v2\AutoHotkey64.exe" "%ProgramFiles%\AutoHotkey\AutoHotkey64.exe") do (
    if exist %%P (
        start "" %%P "%~dp0NoSplitScreenHotkey.ahk"
        exit /b
    )
)

echo AutoHotkey v2 was not found.
echo Install it from https://www.autohotkey.com/ , or put AutoHotkey64.exe next to this file,
echo then run this script again. The mod itself works without it (double middle-click).
pause
