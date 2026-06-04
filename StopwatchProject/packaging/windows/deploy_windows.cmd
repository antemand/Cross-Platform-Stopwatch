@echo off
REM =============================================================================
REM deploy_windows.cmd
REM -----------------------------------------------------------------------------
REM Manual fallback / convenience wrapper for building the Windows deploy folder
REM on a machine where CMake's `deploy_windows` target is unavailable.
REM
REM It expects:
REM   - %1 = path to Stopwatch.exe (e.g. build\Release\Stopwatch.exe)
REM   - %2 = path to the project root containing qml\ (e.g. StopwatchProject)
REM
REM It will:
REM   1. Locate windeployqt.exe next to the running Stopwatch.exe
REM   2. Wipe and re-create the deploy folder
REM   3. Run windeployqt to copy all required Qt6Core.dll, Qt6Gui.dll,
REM      Qt6Qml.dll, Qt6Quick.dll, Qt6QuickControls2.dll, platforms\qwindows.dll,
REM      qml\QtQuick, qml\QtQuick.Controls, etc. next to Stopwatch.exe
REM   4. Verify that the platform plugin and a few critical QML modules
REM      are present
REM
REM Typical usage (from the project root):
REM   packaging\windows\deploy_windows.cmd build\Release\Stopwatch.exe .
REM =============================================================================

setlocal ENABLEDELAYEDEXPANSION

if "%~1"=="" goto :usage
if "%~2"=="" goto :usage

set "EXE_PATH=%~1"
set "PROJECT_ROOT=%~2"

if not exist "%EXE_PATH%" (
    echo [deploy_windows] ERROR: Executable not found: %EXE_PATH%
    exit /b 1
)

REM Resolve deploy folder = <build dir>\install\windows
for %%I in ("%EXE_PATH%") do set "EXE_DIR=%%~dpI"
for %%I in ("%EXE_DIR%..") do set "BUILD_DIR=%%~fI"
set "DEPLOY_DIR=%BUILD_DIR%\install\windows"

echo [deploy_windows] EXE         : %EXE_PATH%
echo [deploy_windows] PROJECT     : %PROJECT_ROOT%
echo [deploy_windows] DEPLOY DIR  : %DEPLOY_DIR%

REM Locate windeployqt.exe next to the Stopwatch.exe (it's the only
REM thing that knows which Qt installation was used to build the binary).
for %%I in ("%EXE_DIR%") do set "EXE_DIR_NORM=%%~fI"
set "WINDEPLOYQT=%EXE_DIR_NORM%\windeployqt.exe"
if not exist "%WINDEPLOYQT%" (
    REM Fallback: %Qt6_DIR%\..\..\bin\windeployqt.exe
    if defined Qt6_DIR (
        set "WINDEPLOYQT=%Qt6_DIR%\..\..\bin\windeployqt.exe"
    )
)
if not exist "%WINDEPLOYQT%" (
    echo [deploy_windows] ERROR: windeployqt.exe not found.
    echo [deploy_windows] Set Qt6_DIR or put windeployqt.exe next to Stopwatch.exe.
    exit /b 1
)

echo [deploy_windows] windeployqt : %WINDEPLOYQT%

REM Wipe and re-create the deploy folder
if exist "%DEPLOY_DIR%" rmdir /S /Q "%DEPLOY_DIR%"
mkdir "%DEPLOY_DIR%"

REM Stage a fresh copy of the executable
copy /Y "%EXE_PATH%" "%DEPLOY_DIR%\Stopwatch.exe" >NUL

REM Run windeployqt against the staged executable
"%WINDEPLOYQT%" ^
    --qmldir "%PROJECT_ROOT%\qml" ^
    --no-translations ^
    --no-system-d3d-compiler ^
    --no-opengl-sw ^
    "%DEPLOY_DIR%\Stopwatch.exe"
if errorlevel 1 (
    echo [deploy_windows] ERROR: windeployqt failed.
    exit /b 1
)

REM Belt-and-braces verification
set "MISSING=0"
for %%F in (
    "%DEPLOY_DIR%\Qt6Core.dll"
    "%DEPLOY_DIR%\Qt6Gui.dll"
    "%DEPLOY_DIR%\Qt6Qml.dll"
    "%DEPLOY_DIR%\Qt6Quick.dll"
    "%DEPLOY_DIR%\Qt6QuickControls2.dll"
    "%DEPLOY_DIR%\platforms\qwindows.dll"
    "%DEPLOY_DIR%\qml\QtQuick\qmldir"
) do (
    if not exist "%%~F" (
        echo [deploy_windows] MISSING: %%~F
        set /a MISSING+=1
    )
)

if %MISSING% gtr 0 (
    echo [deploy_windows] WARNING: %MISSING% critical file^(s^) missing. Deployment may not run.
)

echo.
echo ========================================================================
echo  Windows deploy folder ready: %DEPLOY_DIR%
echo  Double-click Stopwatch.exe to launch.
echo ========================================================================
exit /b 0

:usage
echo Usage: deploy_windows.cmd ^<Stopwatch.exe^> ^<project_root^>
exit /b 1
