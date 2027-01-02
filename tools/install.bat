@echo off
setlocal EnableExtensions
title MAZINDI @VER@ - find and fix
rem Finds the downloads and every copy of the game, installs the new one, writes a report. Deletes nothing without a Y.
set "VER=@VER@"
set "S1=@S1@"
set "S2=@S2@"
set "S3=@S3@"
set "S4=@S4@"
set "SX=@SX@"
set "WHERE=%USERPROFILE%\Games"
if exist "D:\" set "WHERE=D:\indie"
set "GAME=%WHERE%\MAZINDI"
set "WAS=%WHERE%\INDIAVERSE"
set "HERE=%~dp0"
set "REP=%HERE%MAZINDI-REPORT.txt"
set "ZIP1="
set "ZIP2="
set "ZIP3="
set "ZIP4="
set "FROM="
set "OLD="
set "RESULT=not finished"
echo.
echo  MAZINDI %VER% will be put in  %GAME%
echo  If the old game is open it will be closed now. Your saved game is kept.
echo.
pause
echo MAZINDI %VER% report > "%REP%"
ver >> "%REP%"
set "RUNS="
for %%E in (MAZINDI INDIAVERSE) do taskkill /im %%E.exe >nul 2>nul && set "RUNS=1"
if defined RUNS (
  echo The old game was running and was asked to close.>> "%REP%"
  ping -n 7 127.0.0.1 >nul
)

echo  1 of 4  Looking for the downloads...
for %%D in ("%HERE%" "%USERPROFILE%\Downloads\" "%USERPROFILE%\Desktop\" "%USERPROFILE%\OneDrive\Desktop\" "D:\" "D:\Downloads\" "D:\indie\" "D:\indie\MAZINDI\" "D:\indie\INDIAVERSE\") do call :look "%%~D"
rem Parts 2 and 3 did not change since 0.18.0. When they are not here, the webcam files and the old towns come from the installed game.
if exist "%GAME%\vision-ai\runtime\python.exe" if exist "%GAME%\world_maker\python\python.exe" if exist "%GAME%\places\mumbai.place" if exist "%GAME%\places\warangal.place" set "FROM=%GAME%"
if not defined ZIP1 goto :nozip
if not defined ZIP4 goto :nozip
if not defined ZIP2 if not defined FROM goto :nozip
if not defined ZIP3 if not defined FROM goto :nozip

echo  2 of 4  Unpacking. This takes a minute...
if not exist "%WHERE%\" mkdir "%WHERE%"
set /a N=0
:newname
set /a N+=1
set "NEW=%WHERE%\MAZINDI_new_%N%"
if exist "%NEW%\" goto :newname
mkdir "%NEW%"
tar.exe -xf "%ZIP1%" -C "%NEW%" 2>> "%REP%"
if defined ZIP2 tar.exe -xf "%ZIP2%" -C "%NEW%" 2>> "%REP%"
if defined ZIP3 tar.exe -xf "%ZIP3%" -C "%NEW%" 2>> "%REP%"
if not defined ZIP2 call :take vision-ai
if not defined ZIP2 call :take world_maker
if not defined ZIP3 call :take places
tar.exe -xf "%ZIP4%" -C "%NEW%" 2>> "%REP%"
call :isnew "%NEW%\MAZINDI\MAZINDI.exe"
if not defined GOOD goto :noroom
if not exist "%NEW%\MAZINDI\vision-ai\runtime\python.exe" goto :noroom
if not exist "%NEW%\MAZINDI\world_maker\maker.py" goto :noroom
if not exist "%NEW%\MAZINDI\places\mumbai.place" goto :noroom
if not exist "%NEW%\MAZINDI\places\@LAST4@" goto :noroom
if not exist "%NEW%\MAZINDI\people.pck" goto :noroom

echo  3 of 4  Changing old for new...
if exist "%GAME%\" call :setaside
if exist "%GAME%\" goto :locked
move "%NEW%\MAZINDI" "%GAME%" >nul
if not exist "%GAME%\MAZINDI.exe" goto :locked
if not defined OLD if exist "%WAS%\INDIAVERSE.exe" set "OLD=INDIAVERSE"
rmdir "%NEW%" 2>nul
goto :installed
:locked
set "GAME=%NEW%\MAZINDI"
set "OLD="
echo The old folder is locked, so the new game stays in %GAME%>> "%REP%"
:installed
call :isnew "%GAME%\MAZINDI.exe"
if not defined GOOD goto :noroom
set "RESULT=version %VER% is installed in %GAME%"
set "DESK=%USERPROFILE%\Desktop"
if exist "%USERPROFILE%\OneDrive\Desktop\" set "DESK=%USERPROFILE%\OneDrive\Desktop"
if not exist "%DESK%\" set "DESK=%WHERE%"
set "LINK=%DESK%\Play MAZINDI %VER%.bat"
rem MAZINDI was called INDIAVERSE up to 0.11.0. The old folder is only removed after a Y.
echo @start "" /D "%GAME%" "%GAME%\MAZINDI.exe"> "%LINK%"
echo Start it with: %LINK%>> "%REP%"
rem The same start with the picture of the game. When Windows does not allow it, the file above is enough.
set "PICT=%DESK%\MAZINDI.lnk"
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:PICT); $s.TargetPath=$env:GAME+'\MAZINDI.exe'; $s.WorkingDirectory=$env:GAME; $s.IconLocation=$env:GAME+'\MAZINDI.exe,0'; $s.Save()" >nul 2>nul

echo  4 of 4  Looking for old copies on drive D and in your folders. This can take a few minutes...
call :copies
echo.
echo  ==========================================================
echo   DONE. %RESULT%
echo   From now on start it with  "Play MAZINDI %VER%"  on your desktop.
echo   The menu must say  v%VER%  at the bottom right.
echo  ==========================================================
if defined OLD call :askold
call :finish
start "" /D "%GAME%" "%GAME%\MAZINDI.exe"
exit /b 0

:look
if not exist "%~1" exit /b
pushd "%~1"
for %%F in (MAZINDI*part1*.zip) do call :zip 1 "%%~fF"
for %%F in (MAZINDI*part2*.zip) do call :zip 2 "%%~fF"
for %%F in (MAZINDI*part3*.zip) do call :zip 3 "%%~fF"
for %%F in (MAZINDI*part4*.zip) do call :zip 4 "%%~fF"
popd
exit /b
:zip
if not exist "%~2" exit /b
set "OK=wrong size, incomplete or another version"
if "%1%~z2"=="1%S1%" set "ZIP1=%~2"
if "%1%~z2"=="1%S1%" set "OK=good"
if "%1%~z2"=="2%S2%" set "ZIP2=%~2"
if "%1%~z2"=="2%S2%" set "OK=good"
if "%1%~z2"=="3%S3%" set "ZIP3=%~2"
if "%1%~z2"=="3%S3%" set "OK=good"
if "%1%~z2"=="4%S4%" set "ZIP4=%~2"
if "%1%~z2"=="4%S4%" set "OK=good"
echo Download part %1: %~2  %~z2 bytes  %OK%>> "%REP%"
exit /b
:take
rem Copies a folder of the installed game. The installed one stays as it is.
echo Taken from the installed game: %1>> "%REP%"
xcopy "%FROM%\%1" "%NEW%\MAZINDI\%1\" /e /i /q /h /y >nul 2>> "%REP%"
exit /b
:isnew
set "GOOD="
if exist "%~1" if "%~z1"=="%SX%" set "GOOD=1"
exit /b

:setaside
set /a M=0
:nextname
set /a M+=1
if exist "%WHERE%\MAZINDI_old_%M%" goto :nextname
set "OLD=MAZINDI_old_%M%"
ren "%GAME%" "%OLD%" 2>nul
exit /b

:copies
echo.>> "%REP%"
echo Copies of the game on this PC:>> "%REP%"
for %%E in (MAZINDI INDIAVERSE) do (
  if exist "D:\" for /f "delims=" %%F in ('dir /s /b /a-d "D:\%%E.exe" 2^>nul') do call :copy "%%F"
  for /f "delims=" %%F in ('dir /s /b /a-d "%USERPROFILE%\%%E.exe" 2^>nul') do call :copy "%%F"
)
exit /b
:copy
set "K=OLD version"
if "%~z1"=="%SX%" set "K=NEW %VER%"
echo   %K%:  %~1
echo   %K%:  %~1  %~z1 bytes  %~t1>> "%REP%"
exit /b

:askold
echo.
echo  The game that was there before is now in  %WHERE%\%OLD%
echo  This is what is inside:
dir /b "%WHERE%\%OLD%"
echo.
set "A="
set /p "A=Delete these old files for good? Type Y and press Enter, or just Enter to keep them: "
if /i "%A%"=="Y" rmdir /s /q "%WHERE%\%OLD%"
if /i "%A%"=="Y" echo Old folder %OLD% deleted, as you asked.>> "%REP%"
exit /b

:nozip
set "RESULT=NOT INSTALLED: "
if not defined ZIP1 set "RESULT=%RESULT% part 1 is missing or incomplete."
if not defined ZIP2 if not defined FROM set "RESULT=%RESULT% part 2 is missing or incomplete."
if not defined ZIP3 if not defined FROM set "RESULT=%RESULT% part 3 is missing or incomplete."
if not defined ZIP4 set "RESULT=%RESULT% part 4 is missing or incomplete."
echo.
echo  STOP. %RESULT%
echo  Download MAZINDI-%VER%-part1.zip and part4.zip completely.
echo  Without an older MAZINDI on this PC you also need part2.zip and part3.zip.
echo  Leave them in Downloads, do not unpack them, then start this file again.
echo.
call :copies
call :finish
exit /b 1
:noroom
set "RESULT=NOT INSTALLED: unpacking failed. Disk full, or the virus scanner stopped it."
echo  STOP. %RESULT%
call :copies
call :finish
exit /b 1

:finish
echo.>> "%REP%"
echo RESULT: %RESULT%>> "%REP%"
if exist "%WHERE%\" dir "%WHERE%" >> "%REP%"
echo.
echo  The report opens now. If anything is wrong, send a photo of it to Claude.
start "" notepad.exe "%REP%"
pause
exit /b
