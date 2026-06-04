# scripts/build_verify_windows.ps1
# End-to-end Windows build + deploy + verify script.
# Run with: powershell -ExecutionPolicy Bypass -File scripts\build_verify_windows.ps1

$ErrorActionPreference = 'Continue'
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Set-Location $ProjectRoot

$QtPrefix     = 'C:\Qt\6.11.1\msvc2022_64'
$Vcvars       = 'C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars64.bat'
$CmakeExe     = 'C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
$NinjaExe     = 'C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe'

Write-Host "=== Project: $ProjectRoot ===" -ForegroundColor Cyan
Write-Host "=== Qt    : $QtPrefix ===" -ForegroundColor Cyan

# ---------- 0. Clean deployment artifacts ----------
Write-Host "`n[0/7] Cleaning deployment artifacts..." -ForegroundColor Yellow
$BuildDir = Join-Path $ProjectRoot 'build'
$InstallDir = Join-Path $BuildDir 'install'

# Remove partial/corrupted deployment folders
if (Test-Path $InstallDir) {
    $winDeploy = Join-Path $InstallDir 'windows'
    $linDeploy = Join-Path $InstallDir 'linux'
    
    if (Test-Path $winDeploy) {
        Write-Host "  Removing stale Windows deploy folder: $winDeploy" -ForegroundColor DarkGray
        Remove-Item -Recurse -Force $winDeploy -ErrorAction SilentlyContinue
    }
    if (Test-Path $linDeploy) {
        Write-Host "  Removing stale Linux deploy folder: $linDeploy" -ForegroundColor DarkGray
        Remove-Item -Recurse -Force $linDeploy -ErrorAction SilentlyContinue
    }
    
    # Remove any .part or .tmp files in build directory
    Get-ChildItem -Path $BuildDir -Recurse -Include '*.part','*.tmp' -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "  Removing stale file: $($_.FullName)" -ForegroundColor DarkGray
        Remove-Item -Force $_.FullName -ErrorAction SilentlyContinue
    }
    
    Write-Host "  Cleanup complete" -ForegroundColor Green
} else {
    Write-Host "  No install directory found, skipping cleanup" -ForegroundColor DarkGray
}

# ---------- 1. Set up MSVC env via vcvars64.bat ----------
Write-Host "`n[1/7] Loading MSVC environment..." -ForegroundColor Yellow
$envSetup = cmd.exe /c "call `"$Vcvars`" >NUL && set" 2>$null
foreach ($line in $envSetup) {
    if ($line -match '^(PATH|INCLUDE|LIB|LIBPATH|VCINSTALLDIR|VCToolsInstallDir|WindowsSdkDir|UCRTVersion|VSCMD_ARG_TGT_ARCH|VSCMD_ARG_HOST_ARCH)=(.*)$') {
        Set-Item -Path "Env:$($Matches[1])" -Value $Matches[2]
    }
}

# Add Qt + cmake + ninja to PATH for this session
$env:PATH = "$QtPrefix\bin;$($NinjaExe | Split-Path -Parent);$($CmakeExe | Split-Path -Parent);" + $env:PATH
Write-Host "  PATH ok (cl: $(Get-Command cl.exe -ErrorAction SilentlyContinue).Source)" -ForegroundColor DarkGray

# ---------- 2. Configure ----------
Write-Host "`n[2/7] Configuring with cmake..." -ForegroundColor Yellow
& $CmakeExe -S . -B build -G Ninja `
    -DCMAKE_BUILD_TYPE=Release `
    -DCMAKE_PREFIX_PATH="$QtPrefix" `
    -DCMAKE_MAKE_PROGRAM="$NinjaExe" `
    -DCMAKE_C_COMPILER=cl `
    -DCMAKE_CXX_COMPILER=cl
if ($LASTEXITCODE -ne 0) {
    Write-Host "  CONFIGURE FAILED (exit $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
Write-Host "  Configure OK" -ForegroundColor Green

# ---------- 3. Build ----------
Write-Host "`n[3/7] Building..." -ForegroundColor Yellow
& $CmakeExe --build build --config Release
if ($LASTEXITCODE -ne 0) {
    Write-Host "  BUILD FAILED (exit $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
Write-Host "  Build OK" -ForegroundColor Green

# ---------- 4. Deploy ----------
Write-Host "`n[4/7] Running deploy_windows target..." -ForegroundColor Yellow
& $CmakeExe --build build --target deploy_windows
if ($LASTEXITCODE -ne 0) {
    Write-Host "  DEPLOY FAILED (exit $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
Write-Host "  Deploy OK" -ForegroundColor Green

# ---------- 5. Inspect the deploy folder ----------
Write-Host "`n[5/7] Verifying deploy folder contents..." -ForegroundColor Yellow
$Deploy = Join-Path $ProjectRoot 'build\install\windows'
if (-not (Test-Path $Deploy)) {
    Write-Host "  DEPLOY FOLDER MISSING: $Deploy" -ForegroundColor Red
    exit 1
}

$Exe = Join-Path $Deploy 'Stopwatch.exe'
if (-not (Test-Path $Exe)) { Write-Host "  MISSING: Stopwatch.exe" -ForegroundColor Red; exit 1 }

$Required = @(
    'Stopwatch.exe',
    'Qt6Core.dll','Qt6Gui.dll','Qt6Qml.dll','Qt6Quick.dll','Qt6QuickControls2.dll',
    'platforms\qwindows.dll',
    'qml\QtQuick\qmldir',
    'qml\QtQuick\Controls\qmldir',
    'qml\QtQuick\Layouts\qmldir'
)
$Missing = 0
foreach ($rel in $Required) {
    $p = Join-Path $Deploy $rel
    if (Test-Path $p) {
        Write-Host "  [OK]   $rel" -ForegroundColor Green
    } else {
        Write-Host "  [MISS] $rel" -ForegroundColor Red
        $Missing++
    }
}
if ($Missing -gt 0) {
    Write-Host "  $Missing required file(s) missing!" -ForegroundColor Red
    exit 1
}
$size = (Get-Item $Exe).Length
Write-Host "  Deploy folder size: $((Get-ChildItem $Deploy -Recurse -File | Measure-Object Length -Sum).Sum / 1MB.ToString('F2')) MB" -ForegroundColor DarkGray
Write-Host "  Stopwatch.exe size: $size bytes" -ForegroundColor DarkGray

# ---------- 6. Runtime smoke test (start, capture, kill) ----------
Write-Host "`n[6/7] Runtime smoke test (launch Stopwatch.exe, capture stderr, kill)..." -ForegroundColor Yellow
$LogPath = Join-Path $Deploy '_smoke.log'
$p = Start-Process -FilePath $Exe -WorkingDirectory $Deploy `
                   -RedirectStandardOutput $LogPath -RedirectStandardError "$LogPath.err" `
                   -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 4
$alive = -not $p.HasExited
if ($alive) {
    Write-Host "  Process is RUNNING (PID $($p.Id)) - no immediate crash" -ForegroundColor Green
    Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "  Process EXITED early with code $($p.ExitCode) - this is a problem" -ForegroundColor Red
}

# Show any captured stderr
if ((Test-Path "$LogPath.err") -and (Get-Item "$LogPath.err").Length -gt 0) {
    Write-Host "  --- stderr ---" -ForegroundColor DarkYellow
    Get-Content "$LogPath.err" | ForEach-Object { Write-Host "  $_" -ForegroundColor DarkYellow }
} else {
    Write-Host "  No stderr captured" -ForegroundColor Green
}
if ((Test-Path $LogPath) -and (Get-Item $LogPath).Length -gt 0) {
    Write-Host "  --- stdout ---" -ForegroundColor DarkYellow
    Get-Content $LogPath | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" -ForegroundColor DarkYellow }
}
Remove-Item $LogPath,"$LogPath.err" -ErrorAction SilentlyContinue

Write-Host "`n=== DONE ===" -ForegroundColor Cyan
Write-Host "Deploy folder: $Deploy" -ForegroundColor Cyan
