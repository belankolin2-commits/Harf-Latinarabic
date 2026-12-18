@echo off
setlocal
cd /d "%~dp0"

rem Keyman for Windows version to bundle. 17.0.335 keeps the installer under
rem GitHub's 100 MiB file limit (about 88 MB). Pass another version to override:
rem   make-installer.bat 18.0.255
set "VER=17.0.335"
if not "%~1"=="" set "VER=%~1"
set "BASE=https://downloads.keyman.com/windows/stable/%VER%"
set KMC="C:\Program Files (x86)\Keyman\Keyman Developer\kmc.cmd"
set "DL=%~dp0installer-files\%VER%"
rem Keep in step with the version in source\harf.kps
set "KBVER=1.1"
set "OUT=build\harf-arabic-setup-%KBVER%.exe"
set LIMIT=104857600

echo ============================================
echo  Harf Arabic - build installer bundled with Keyman %VER%
echo ============================================
if not exist %KMC% (
  echo kmc not found. Please install Keyman Developer first.
  goto :end
)
if not exist "%DL%" mkdir "%DL%"

echo.
echo [1/5] Downloading Keyman for Windows %VER% files (skipped if present)
if not exist "%DL%\keymandesktop.msi" curl -L --fail -o "%DL%\keymandesktop.msi" "%BASE%/keymandesktop.msi" || goto :fail
if not exist "%DL%\setup-redist.zip" curl -L --fail -o "%DL%\setup-redist.zip" "%BASE%/setup-redist.zip" || goto :fail
if not exist "%DL%\LICENSE.md" curl -L --fail -o "%DL%\LICENSE.md" "https://raw.githubusercontent.com/keymanapp/keyman/master/LICENSE.md" || goto :fail

echo.
echo [2/5] Extracting setup-redist.zip
powershell -NoProfile -Command "Expand-Archive -Force -Path '%DL%\setup-redist.zip' -DestinationPath '%DL%\redist'" || goto :fail
set "SETUPEXE=%DL%\redist\setup-redist.exe"
if not exist "%SETUPEXE%" (
  echo setup-redist.exe not found after extracting
  goto :fail
)

echo.
echo [3/5] Building keyboard and package
call %KMC% build harf.kpj || goto :fail

echo.
echo [4/5] Building installer
if exist "%OUT%" del "%OUT%"
call %KMC% build windows-package-installer source\harf.kps --msi "%DL%\keymandesktop.msi" --exe "%SETUPEXE%" --license "%DL%\LICENSE.md" -o "%OUT%" || goto :fail
if not exist "%OUT%" goto :fail

echo.
echo [5/5] Checking size
for %%A in ("%OUT%") do set SIZE=%%~zA
set /a SIZEMB=SIZE/1048576
echo %OUT% is %SIZEMB% MiB (%SIZE% bytes)
if %SIZE% GTR %LIMIT% (
  echo WARNING: larger than GitHub's 100 MiB file limit.
  echo Upload it to a GitHub Release instead of committing it, or bundle Keyman 17.0.335.
) else (
  echo OK: under GitHub's 100 MiB file limit.
)

echo.
echo Done: %OUT%
start "" "%~dp0build"
goto :end

:fail
echo.
echo FAILED. Copy the text in this window and send it to Claude.
:end
echo.
pause
