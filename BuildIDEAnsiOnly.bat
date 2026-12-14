@echo off
setlocal EnableExtensions

set "HMG_ROOT=%~dp0"
if "%HMG_ROOT:~-1%"=="\" set "HMG_ROOT=%HMG_ROOT:~0,-1%"
set "BACKUP=%HMG_ROOT%\.ansi_build_backup"
set "SET_HEADER=%HMG_ROOT%\INCLUDE\SET_COMPILE_HMG_UNICODE.ch"
set "ACTIVE_LIB=%HMG_ROOT%\LIB-64\libhmg-64.a"
set "ANSI_LIB=%HMG_ROOT%\LIB-64\libhmg-64_ansi.a"
set "HMGEDIT_RC=%HMG_ROOT%\SOURCE\IDE_SourceCode\HMGEdit.rc"
set "IDE_DEFAULT=%HMG_ROOT%\IDE\IDE.exe"
set "HMGEDIT_DEFAULT=%HMG_ROOT%\IDE\HMGEdit.exe"
set "BUILD_RC=0"

if not exist "%ANSI_LIB%" (
  echo ERROR: ANSI library not found. Run BuildLib64Variants.bat first.
  exit /b 1
)
if not exist "%BACKUP%" md "%BACKUP%"
copy /y "%SET_HEADER%" "%BACKUP%\SET_COMPILE_HMG_UNICODE.ch" >nul || exit /b 1
copy /y "%ACTIVE_LIB%" "%BACKUP%\libhmg-64.a" >nul || exit /b 1
copy /y "%HMGEDIT_RC%" "%BACKUP%\HMGEdit.rc" >nul || exit /b 1
copy /y "%IDE_DEFAULT%" "%BACKUP%\IDE.exe" >nul || exit /b 1
copy /y "%HMGEDIT_DEFAULT%" "%BACKUP%\HMGEdit.exe" >nul || exit /b 1

copy /y "%HMG_ROOT%\INCLUDE\_ANSI.ch" "%SET_HEADER%" >nul || (set "BUILD_RC=1" & goto :restore)
copy /y "%ANSI_LIB%" "%ACTIVE_LIB%" >nul || (set "BUILD_RC=1" & goto :restore)
copy /y "%HMG_ROOT%\SOURCE\IDE_SourceCode\HMGEdit_ANSI.rc" "%HMGEDIT_RC%" >nul || (set "BUILD_RC=1" & goto :restore)
set "HMG_BUILD_VARIANT=ANSI"
call "%HMG_ROOT%\SOURCE\IDE_SourceCode\BuildIDE.bat"
set "BUILD_RC=%ERRORLEVEL%"
if not "%BUILD_RC%"=="0" goto :restore
copy /y "%HMG_ROOT%\SOURCE\IDE_SourceCode\IDE.exe" "%HMG_ROOT%\IDE\IDE_ANSI.exe" >nul || (set "BUILD_RC=1" & goto :restore)
copy /y "%HMG_ROOT%\SOURCE\IDE_SourceCode\HMGEdit.exe" "%HMG_ROOT%\IDE\HMGEdit_ANSI.exe" >nul || (set "BUILD_RC=1" & goto :restore)

:restore
copy /y "%BACKUP%\SET_COMPILE_HMG_UNICODE.ch" "%SET_HEADER%" >nul
copy /y "%BACKUP%\libhmg-64.a" "%ACTIVE_LIB%" >nul
copy /y "%BACKUP%\HMGEdit.rc" "%HMGEDIT_RC%" >nul
copy /y "%BACKUP%\IDE.exe" "%IDE_DEFAULT%" >nul
copy /y "%BACKUP%\HMGEdit.exe" "%HMGEDIT_DEFAULT%" >nul
if errorlevel 1 exit /b 1
if not "%BUILD_RC%"=="0" exit /b %BUILD_RC%
if exist "%HMG_ROOT%\IDE\IDE_ANSI.exe" echo OK: IDE_ANSI.exe rebuilt
if exist "%HMG_ROOT%\IDE\HMGEdit_ANSI.exe" echo OK: HMGEdit_ANSI.exe rebuilt
exit /b 0
