@echo off
REM =============================================================================
REM build_verify_windows.cmd
REM -----------------------------------------------------------------------------
REM End-to-end Windows build + deploy + verify script.
REM Loads MSVC vcvars64.bat, configures, builds, deploys, and smoke-tests.
REM
REM Run with:   scripts\build_verify_windows.cmd
REM =============================================================================
setlocal ENABLEDELAYEDEXPANSION

set "PROJECT_ROOT=%~dp0.."
pushd "%PROJECT_ROOT%"

set "QT_PREFIX=C:\Qt\6.11.1\msvc2022_64"
set "VCVARS=C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars64.bat"
set "CMAKE_EXE=C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
set "NINJA_EXE=C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe"

echo.
echo === Project: %PROJECT_ROOT% ===
echo === Qt     : %QT_PREFIX% ===
echo.

REM ---- 1. Load MSVC env inside this single cmd.exe process ----
echo [1/6] Loading MSVC vcvars64.bat ...
call "%VCVARS%" >NUL
if errorlevel 1 (
    echo   FAILED to load vcvars64.bat
    popd
    exit /b 1
)
where cl >NUL 2>&1 && echo   cl ok || echo   CL NOT FOUND

set "PATH=%QT_PREFIX%\bin;%PATH%"

REM ---- 2. Configure ----
echo.
echo [2/6] Configuring ...
"%CMAKE_EXE%" -S . -B build -G Ninja ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DCMAKE_PREFIX_PATH="%QT_PREFIX%" ^
    -DCMAKE_MAKE_PROGRAM="%NINJA_EXE%" ^
    -DCMAKE_C_COMPILER=cl ^
    -DCMAKE_CXX_COMPILER=cl
if errorlevel 1 (
    echo   CONFIGURE FAILED
    popd
    exit /b 1
)
echo   Configure OK

REM ---- 3. Build ----
echo.
echo [3/6] Building ...
"%CMAKE_EXE%" --build build --config Release
if errorlevel 1 (
    echo   BUILD FAILED
    popd
    exit /b 1
)
echo   Build OK

REM ---- 4. Deploy ----
echo.
echo [4/6] Deploying ...
"%CMAKE_EXE%" --build build --target deploy_windows
if errorlevel 1 (
    echo   DEPLOY FAILED
    popd
    exit /b 1
)
echo   Deploy OK

REM ---- 5. Verify deploy folder ----
REM
REM Qt 6 deploy layout (with qt.conf Prefix=..):
REM   <deploy>/Stopwatch.exe
REM   <deploy>/bin/Qt6*.dll
REM   <deploy>/bin/qt.conf
REM   <deploy>/plugins/platforms/qwindows.dll
REM   <deploy>/qml/QtQuick/...
REM
echo.
echo [5/6] Verifying deploy folder ...
set "DEPLOY=%PROJECT_ROOT%\build\install\windows"

set "MISSING=0"
for %%F in (
    "Stopwatch.exe"
    "Qt6Core.dll"
    "Qt6Gui.dll"
    "Qt6Qml.dll"
    "Qt6Quick.dll"
    "Qt6QuickControls2.dll"
    "platforms\qwindows.dll"
    "qml\QtQuick\qmldir"
    "qml\QtQuick\Controls\qmldir"
    "qml\QtQuick\Layouts\qmldir"
    "qml\QtQml\qmldir"
) do (
    if exist "%DEPLOY%\%%~F" (
        echo   [OK]   %%~F
    ) else (
        echo   [MISS] %%~F
        set /a MISSING+=1
    )
)
if %MISSING% gtr 0 (
    echo   %MISSING% required file^(s^) missing!
    popd
    exit /b 1
)

REM ---- 6. Runtime smoke test ----
echo.
echo [6/6] Runtime smoke test (launch + wait + check) ...
set "EXE=%DEPLOY%\Stopwatch.exe"
set "LOG=%DEPLOY%\_smoke.log"
set "LOGERR=%DEPLOY%\_smoke.err"
del "%LOG%" "%LOGERR%" 2>NUL

REM Launch in background with QT_LOGGING_RULES exposing all warnings
set "QT_LOGGING_RULES=*.debug=false;qt.qml.import.*=false;qt.quick.window*=true"
start "" /B "%EXE%" > "%LOG%" 2> "%LOGERR%"

REM Give the app time to either crash (missing plugin etc) or settle
timeout /t 5 /nobreak >NUL

REM Find the Stopwatch.exe process
set "PID="
for /f "tokens=2" %%P in ('tasklist /FI "IMAGENAME eq Stopwatch.exe" /NH 2^>NUL') do (
    if not defined PID set "PID=%%P"
)

if defined PID (
    echo   [OK]   Process is RUNNING (PID !PID!) - no immediate crash, no missing plugin
    taskkill /PID !PID! /F >NUL 2>&1
    set "RUNTIME=SUCCESS"
) else (
    echo   [FAIL] Process is NOT running - it crashed or exited
    set "RUNTIME=FAIL"
)

if exist "%LOGERR%" (
    for %%L in ("%LOGERR%") do if %%~zL gtr 0 (
        echo   --- stderr ---
        type "%LOGERR%"
    ) else (
        echo   No stderr captured
    )
) else (
    echo   No stderr captured
)

REM Look for any "module ... is not installed" or "failed to load" errors
if exist "%LOG%" (
    findstr /I "module .* is not installed failed to load cannot load could not load" "%LOG%" >NUL 2>&1
    if not errorlevel 1 (
        echo   [FAIL] QML/Plugin loading errors found in stdout:
        findstr /I "module .* is not installed failed to load cannot load could not load" "%LOG%"
        set "RUNTIME=FAIL"
    ) else (
        echo   No QML/Plugin loading errors in stdout
    )
)

del "%LOG%" "%LOGERR%" 2>NUL

echo.
echo ========================================================================
echo  WINDOWS DEPLOY: !RUNTIME!
echo  Deploy folder : %DEPLOY%
echo  Executable    : %DEPLOY%\Stopwatch.exe
echo  Size          : %DEPLOY% total =  +  bytes
echo ========================================================================

if "!RUNTIME!"=="SUCCESS" (
    popd
    exit /b 0
) else (
    popd
    exit /b 1
)
