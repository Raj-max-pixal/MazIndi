@echo off
cd /d "%~dp0"
title MAZINDI - measure FPS
echo.
echo  Measures how fast the game runs on this PC. It plays by itself for about 25 minutes.
echo  Close other programs, plug in the charger, and do not touch mouse or keyboard.
echo  Your saved game and settings are not changed.
echo.
pause
del "MAZINDI-FPS.txt" 2>nul
start "" /wait MAZINDI.exe -- --script=fps "--out=%~dp0."
if exist "MAZINDI-FPS.txt" (start "" notepad.exe "MAZINDI-FPS.txt") else (echo  No report was written. Is this file next to MAZINDI.exe? & pause)
