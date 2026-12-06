@echo off
rem Low Res GPU - character switcher (Windows).
rem Keeps a saved Jagex login per character and starts the development client with the one you pick.
rem
rem Saving a character (once per character):
rem   1. In the Jagex Launcher, select the character and click Play with RuneLite. RuneLite (configure) must have
rem      --insecure-write-credentials as a client argument, so RuneLite writes credentials.properties.
rem   2. Close RuneLite, run this file and choose S.
rem Switching: run this file and choose the character's number.
rem
rem The saved logins are keys to your account: never share them. They live in %USERPROFILE%\.runelite\logins
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set "RL=%USERPROFILE%\.runelite"
set "STORE=%RL%\logins"
set "CRED=%RL%\credentials.properties"
if not exist "%STORE%" mkdir "%STORE%"

:menu
cls
echo Low Res GPU - character switcher
echo.
set /a N=0
for %%F in ("%STORE%\*.properties") do (
	set /a N+=1
	set "P!N!=%%~fF"
	echo   !N!. %%~nF
)
if !N!==0 echo   (no saved characters yet - choose S to save one)
echo.
echo   S. Save the current login as a character
echo   D. Delete a saved character
echo   Q. Quit
echo.
set "CHOICE="
set /p "CHOICE=Choose: "
if not defined CHOICE goto menu
if /i "!CHOICE!"=="Q" exit /b 0
if /i "!CHOICE!"=="S" goto save
if /i "!CHOICE!"=="D" goto delete

set "SEL="
for /l %%i in (1,1,!N!) do if "!CHOICE!"=="%%i" set "SEL=!P%%i!"
if not defined SEL goto menu
copy /y "!SEL!" "%CRED%" >nul
for %%F in ("!SEL!") do echo Switched to %%~nF. Starting the game...
echo.
call run.bat
exit /b 0

:save
if not exist "%CRED%" (
	echo.
	echo No login found at %CRED%
	echo In the Jagex Launcher, select the character and click Play with RuneLite first,
	echo then close RuneLite and choose S again.
	echo.
	pause
	goto menu
)
rem Use the character name from the login file if it's there, otherwise ask for one
set "NAME="
for /f "usebackq tokens=1,* delims==" %%a in ("%CRED%") do if /i "%%a"=="JX_DISPLAY_NAME" set "NAME=%%b"
if defined NAME (
	echo.
	echo This login is for: !NAME!
	set "OTHER="
	set /p "OTHER=Press Enter to save it under that name, or type another name: "
	if defined OTHER set "NAME=!OTHER!"
) else (
	echo.
	set /p "NAME=Name for this character: "
)
if not defined NAME goto menu
rem Remove slashes and colons, which aren't allowed in file names (OSRS names never contain them)
set "NAME=!NAME:\=!"
set "NAME=!NAME:/=!"
set "NAME=!NAME::=!"
if not defined NAME goto menu
copy /y "%CRED%" "%STORE%\!NAME!.properties" >nul
echo Saved !NAME!.
echo.
pause
goto menu

:delete
echo.
set "DEL="
set /p "DEL=Number of the character to delete: "
set "SEL="
for /l %%i in (1,1,!N!) do if "!DEL!"=="%%i" set "SEL=!P%%i!"
if not defined SEL goto menu
for %%F in ("!SEL!") do (
	set "YES="
	set /p "YES=Delete %%~nF? (y/n): "
	if /i "!YES!"=="y" del "!SEL!" && echo Deleted %%~nF.
)
echo.
pause
goto menu
