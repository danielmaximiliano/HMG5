@echo off
setlocal EnableExtensions
title HMG5 IDE and HMGEdit build

echo.
echo ============================================================
echo HMG5 IDE and HMGEdit build
echo ============================================================
echo Started: %date% %time%

set "IDE_SOURCE=%~dp0"
if "%IDE_SOURCE:~-1%"=="\" set "IDE_SOURCE=%IDE_SOURCE:~0,-1%"
for %%I in ("%IDE_SOURCE%\..\..") do set "HMG_ROOT=%%~fI"
echo HMG5 root: %HMG_ROOT%
echo IDE source: %IDE_SOURCE%
set "PATH=%HMG_ROOT%\harbour64\bin;%HMG_ROOT%\mingw64\bin;%PATH%"
set "ICON_DIR=%IDE_SOURCE%\Resource"
set "ICON_MIRROR=%ICON_DIR%\HMG-ANSI_icon.ico"
set "ICON_SOURCE=%ICON_DIR%\HMG-UNICODE_icon.ico"
set "ICON_BACKUP=%ICON_DIR%\HMG-ANSI_icon.ico.buildbackup"
if /I "%HMG_BUILD_VARIANT%"=="ANSI" (
  set "ICON_MIRROR=%ICON_DIR%\HMG-UNICODE_icon.ico"
  set "ICON_SOURCE=%ICON_DIR%\HMG-ANSI_icon.ico"
  set "ICON_BACKUP=%ICON_DIR%\HMG-UNICODE_icon.ico.buildbackup"
)

if not exist "%HMG_ROOT%\build64.bat" (
  echo ERROR: HMG5 build64.bat was not found under "%HMG_ROOT%".
  goto :failed
)
if not exist "%HMG_ROOT%\harbour64\bin\hbmk2.exe" (
  echo ERROR: Harbour64 toolchain was not found.
  goto :failed
)
if not exist "%HMG_ROOT%\mingw64\bin\gcc.exe" (
  echo ERROR: MinGW64 toolchain was not found.
  goto :failed
)

pushd "%IDE_SOURCE%"
if not exist "%HMG_ROOT%\IDE" md "%HMG_ROOT%\IDE"
copy /y "%ICON_MIRROR%" "%ICON_BACKUP%" >nul || goto :failed
copy /y "%ICON_SOURCE%" "%ICON_MIRROR%" >nul || goto :failed

if exist error.log del /q error.log
if exist IDE.exe del /q IDE.exe
echo.
echo [1/6] Compiling IDE.exe...
call "%HMG_ROOT%\build64.bat" /n IDE.hbp
set "RC=%ERRORLEVEL%"
echo [2/6] IDE build returned code %RC%.
if exist build.log type build.log
if not "%RC%"=="0" goto :failed_ide
if exist error.log goto :failed_ide
if not exist IDE.exe goto :failed_ide
echo [3/6] Installing IDE.exe...
copy /y IDE.exe "%HMG_ROOT%\IDE\IDE.exe" >nul || goto :failed_ide
copy /y Lang\*.UNI "%HMG_ROOT%\IDE\" >nul
rem ANSI builds select *.ANS language files.  Keep the same language catalog
rem available under that extension; users can replace individual files with
rem a native code-page translation when required.
for %%F in (Lang\*.UNI) do copy /y "%%F" "%HMG_ROOT%\IDE\%%~nF.ANS" >nul
echo OK: "%HMG_ROOT%\IDE\IDE.exe"

if exist error.log del /q error.log
if exist HMGEdit.exe del /q HMGEdit.exe
echo.
echo [4/6] Compiling HMGEdit.exe...
call "%HMG_ROOT%\build64.bat" /n HMGEdit.hbp
set "RC=%ERRORLEVEL%"
echo [5/6] HMGEdit build returned code %RC%.
if exist build.log type build.log
if not "%RC%"=="0" goto :failed_edit
if exist error.log goto :failed_edit
if not exist HMGEdit.exe goto :failed_edit
echo [6/6] Installing HMGEdit.exe...
copy /y HMGEdit.exe "%HMG_ROOT%\IDE\HMGEdit.exe" >nul || goto :failed_edit
copy /y "%ICON_BACKUP%" "%ICON_MIRROR%" >nul
del /q "%ICON_BACKUP%" >nul 2>&1
echo OK: "%HMG_ROOT%\IDE\HMGEdit.exe"
echo.
echo HMG5 IDE and HMGEdit build completed successfully.
echo Finished: %date% %time%
popd
pause
exit /b 0

:failed_ide
copy /y "%ICON_BACKUP%" "%ICON_MIRROR%" >nul 2>&1
del /q "%ICON_BACKUP%" >nul 2>&1
echo FAILED: IDE.exe build. See "%IDE_SOURCE%\error.log" or build.log.
popd
pause
exit /b 1

:failed_edit
copy /y "%ICON_BACKUP%" "%ICON_MIRROR%" >nul 2>&1
del /q "%ICON_BACKUP%" >nul 2>&1
echo FAILED: HMGEdit.exe build. See "%IDE_SOURCE%\error.log" or build.log.
popd
pause
exit /b 1

:failed
echo FAILED: HMG5 toolchain or build64.bat not found.
pause
exit /b 1
