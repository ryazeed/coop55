@echo off
rem =====================================================================
rem  E-COOP - start with one double-click (Windows + XAMPP)
rem  1. starts MySQL from XAMPP if it is not running
rem  2. creates the "ecoop" database with the demo data the first time
rem  3. starts the site and opens http://localhost:8000 in the browser
rem  The coop55 folder can be anywhere (Desktop, Downloads...): no need to copy it into htdocs.
rem  Close this window to stop the site.
rem =====================================================================
title E-COOP
cd /d "%~dp0"

set "XAMPP=C:\xampp"
if exist "%XAMPP%\php\php.exe" goto found
if exist "D:\xampp\php\php.exe" set "XAMPP=D:\xampp" & goto found
echo XAMPP was not found in C:\xampp.
set /p "XAMPP=Type the XAMPP folder (for example D:\xampp) and press Enter: "
if not exist "%XAMPP%\php\php.exe" (
  echo php.exe was not found in "%XAMPP%\php". Install XAMPP from https://www.apachefriends.org and try again.
  pause
  exit /b 1
)
:found

rem ---- 1. MySQL
tasklist /FI "IMAGENAME eq mysqld.exe" 2>nul | find /I "mysqld.exe" >nul
if errorlevel 1 (
  echo Starting MySQL from XAMPP...
  start "E-COOP MySQL" /min "%XAMPP%\mysql\bin\mysqld.exe" --defaults-file="%XAMPP%\mysql\bin\my.ini" --standalone
) else (
  echo MySQL is already running.
)

rem ---- 2. database (created only the first time; waits for MySQL to be ready)
"%XAMPP%\php\php.exe" install.php --if-missing
if errorlevel 1 (
  echo.
  echo The database could not be prepared. Open the XAMPP Control Panel, press Start next to MySQL, then run this file again.
  pause
  exit /b 1
)

rem ---- 3. the site
echo.
echo E-COOP is running at http://localhost:8000
echo Demo password for every account: Coop@2026  (student: ahmed.almousa@jic.edu.sa)
echo Keep this window open while you use the site. Close it to stop.
echo.
start "" "http://localhost:8000/"
"%XAMPP%\php\php.exe" -S localhost:8000 router.php
