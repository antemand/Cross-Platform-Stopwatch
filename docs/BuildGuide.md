# Build Guide

This document explains how to configure, build, test, and **package** the
**Cross-Platform Stopwatch** project on each of the supported platforms.

The build system is configured to produce **truly self-contained,
double-click runnable binaries** on Windows 11 and Ubuntu:

- Windows: `build/install/windows/Stopwatch.exe` + Qt runtime
- Ubuntu:   `build/install/linux/Stopwatch.AppImage`

No Qt installation, no terminal, and no PATH manipulation are required
on the **target** machine.

---

## Requirements

- **Qt 6.5 or newer** with the following modules installed:
  - `Qt6Core`
  - `Qt6Gui`
  - `Qt6Widgets`
  - `Qt6Quick`
  - `Qt6QuickControls2`
  - `Qt6Qml`
  - `Qt6Test`
- **CMake 3.21 or newer**
- A C++17-capable compiler:
  - **Windows:** MSVC 2019 (or newer) or MinGW 11+
  - **Linux:** GCC 9+ or Clang 10+
  - **Android:** Android NDK r23+ (matches Qt 6.5)
- **Ninja** (recommended) or any other CMake-compatible generator.
- **For the Linux AppImage target:** `linuxdeployqt` and `appimagetool`
  in `PATH` (developer machine only).

The project **does not hardcode any Qt path**. The active Qt
installation is resolved via the standard `find_package(Qt6 ...)` chain
using whatever `CMAKE_PREFIX_PATH` / `Qt6_DIR` is configured for your
shell / IDE.

---

## Common Build Steps

All platforms use the same CMake invocation. From the project root:

```bash
cmake -S . -B build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_PREFIX_PATH=/path/to/Qt/6.5.x/<host>
cmake --build build --config Release
```

The resulting binaries live in `build/`.

---

## Windows 11

### Using Qt Online Installer

1. Install **Qt 6.5 (or newer) → MSVC 2019 64-bit** (or MinGW).
2. Open the *x64 Native Tools Command Prompt for VS 2019* (or your
   installed VS version).
3. Configure and build:

   ```bat
   cd C:\path\to\StopwatchProject
   cmake -S . -B build -G Ninja ^
         -DCMAKE_PREFIX_PATH=C:\Qt\6.5.x\msvc2019_64
   cmake --build build --config Release
   ```

4. Run:

   ```bat
   build\Stopwatch.exe
   ```

5. Run tests:

   ```bat
   ctest --test-dir build -C Release --output-on-failure
   ```

### Using Qt Creator

1. Open `CMakeLists.txt` in Qt Creator.
2. Pick a *Qt 6.5.x - MSVC2019 64-bit* kit.
3. Build → Run.

### Building the Windows deploy folder (portable)

The deploy target runs `windeployqt` and assembles a self-contained
folder that you can zip and ship to any Windows 11 machine:

```bat
cmake --build build --target deploy_windows
```

Output:

```
build\install\windows\
├── Stopwatch.exe
├── Qt6Core.dll, Qt6Gui.dll, Qt6Qml.dll, Qt6Quick.dll, ...
├── platforms\qwindows.dll
├── qml\QtQuick\...
├── qml\QtQuick\Controls\...
├── qml\QtQuick\Layouts\...
└── (other Qt plugins and QML modules)
```

The folder is fully self-contained: the user just **double-clicks
`Stopwatch.exe`** - no Qt install, no PATH setup, no installer.

The deploy target chains three steps:

1. `cmake --install . --prefix build/install/windows` (uses the modern
   Qt 6 `qt_generate_deploy_app_script` to copy Qt6Core.dll, Qt6Gui.dll,
   QML modules, and plugins).
2. `windeployqt --qmldir <project>/qml` (belt-and-braces top-up that
   also adds translations, image plugins, and any other transitive
   dependencies the Qt 6 deploy script may have missed on older
   toolchains).
3. Verification - the build fails if `platforms\qwindows.dll` or any
   of the critical QML modules are missing.

If you want to run the deploy step by hand (e.g. outside of CMake),
the project ships a wrapper script that produces the exact same folder:

```bat
packaging\windows\deploy_windows.cmd build\Release\Stopwatch.exe .
```

---

## Linux Desktop

1. Install Qt 6 via the official installer, your distro's package
   manager, or `aqt`.

   ```bash
   # Example: Ubuntu 22.04 + aqt
   sudo apt install ninja-build
   pip install aqtinstall
   python -m aqt install-qt linux desktop 6.5.3 gcc_64
   ```

2. Build:

   ```bash
   cmake -S . -B build -G Ninja \
         -DCMAKE_PREFIX_PATH=$HOME/Qt/6.5.3/gcc_64
   cmake --build build
   ```

3. Run:

   ```bash
   ./build/Stopwatch
   ```

4. Run tests:

   ```bash
   ctest --test-dir build --output-on-failure
   ```

### Building the Linux AppImage (portable)

The AppImage target produces a single, fully self-contained
executable file that you can ship to any modern Ubuntu installation.
Double-click in the file manager - no terminal, no Qt install.

```bash
# One-time tool install (developer machine only)
sudo apt install linuxdeployqt appimagetool

# Build the AppImage
cmake --build build --target appimage
```

Output:

```
build/install/linux/Stopwatch.AppImage
```

The `appimage` target chains:

1. `cmake --install . --prefix build/install/linux/AppDir` (uses the
   modern Qt 6 `qt_generate_deploy_app_script` to lay out a runnable
   AppDir).
2. `packaging/linux/make_appimage.sh` which:
   - Stages the AppDir metadata (`AppRun`, `Stopwatch.desktop`,
     `Stopwatch.svg`).
   - Runs `linuxdeployqt -appimage` to copy every `libQt6*.so`, the
     `platforms/libqxcb.so` plugin, the QML import tree
     (`qml/QtQuick`, `qml/QtQuick.Controls`, `qml/QtQuick.Layouts`,
     `qml/QtQml`, ...), and any required XCB / GL helpers.
   - Re-applies `patchelf` RPATHs defensively to make `libQt6*.so`
     resolve via `$ORIGIN`.
   - Calls `appimagetool --no-appstream` to produce the final
     `Stopwatch.AppImage`.

To disable the AppImage build (e.g. on a CI runner without
linuxdeployqt installed), pass `-DBUILD_APPIMAGE=OFF` at configure
time.

---

## Android

### Prerequisites

- **Android NDK r23+**
- **JDK 17+**
- **Qt 6.5 for Android** installed (includes the Android toolchain and
  Qt's prebuilt libraries).
- **Android SDK** (matching the version used by Qt 6.5).
- `ANDROID_NDK_ROOT` and `ANDROID_SDK_ROOT` exported in your shell.

### Configure

```bash
cmake -S . -B build-android \
      -G Ninja \
      -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_ROOT/build/cmake/android.toolchain.cmake \
      -DANDROID_ABI=arm64-v8a \
      -DANDROID_PLATFORM=android-23 \
      -DCMAKE_PREFIX_PATH=$HOME/Qt/6.5.3/android_arm64_v8a
```

### Build the APK

```bash
cmake --build build-android
```

The APK is generated inside `build-android/` and can be installed on a
connected device with:

```bash
adb install -r build-android/Stopwatch.apk
```

### Run Tests on Android

`StopwatchTests` is an x86 / arm host binary. Use CTest on the host
build (Windows / Linux) to validate the model and controller; the
Android target only re-links the GUI.

---

## Embedded Linux / Automotive

This project targets the **Boot to Qt** stack and similar embedded
Yocto / Buildroot setups.

1. Build Qt 6.5 for your device (or use the Boot to Qt image).
2. Configure with the device's toolchain file:

   ```bash
   cmake -S . -B build-embedded \
         -G Ninja \
         -DCMAKE_TOOLCHAIN_FILE=/opt/b2qt/<device>/toolchain.cmake \
         -DSTOPWATCH_PLATFORM_EMBEDDED=ON \
         -DCMAKE_PREFIX_PATH=/opt/b2qt/<device>/sysroot/usr/lib/cmake
   ```

3. Build:

   ```bash
   cmake --build build-embedded
   ```

4. Deploy the resulting binary and the `Stopwatch` QML module to the
   device.

The `STOPWATCH_PLATFORM_EMBEDDED` flag makes `PlatformDetector`
report `Platform::Embedded`, which can be used by the UI to pick a
larger automotive layout.

---

## Running the Tests

```bash
# From the build directory
ctest --output-on-failure

# Or run the test binary directly for verbose output
./build/StopwatchTests
```

Expected output:

```
********* Start testing of StopwatchTests *********
Config: Using QtTest library ...
PASS   : StopwatchTests::testStart_startsRunningAndEmitsSignals()
PASS   : StopwatchTests::testStop_stopsRunningAndPreservesElapsed()
PASS   : StopwatchTests::testReset_zeroesElapsedAndStops()
PASS   : StopwatchTests::testElapsedTime_increasesWhileRunning()
PASS   : StopwatchTests::testRunningState_transitionsCorrectly()
PASS   : StopwatchTests::testController_initialState()
PASS   : StopwatchTests::testController_formatString()
PASS   : StopwatchTests::testController_invokablesForwardToModel()
Totals: 8 passed, 0 failed, 0 skipped
********* Finished testing of StopwatchTests *********
```

---

## Deployment Reference

| Platform | CMake target              | Output location                                  | Ship as                          |
|----------|---------------------------|--------------------------------------------------|----------------------------------|
| Windows  | `deploy_windows`          | `build/install/windows/Stopwatch.exe` (+ DLLs)   | Zip the folder                   |
| Linux    | `appimage`                | `build/install/linux/Stopwatch.AppImage`         | The single `.AppImage` file      |
| Any      | `deploy`                  | Alias for the platform-specific target           | As above                         |

### What ends up in the deploy bundle

**Windows (`build/install/windows/`):**

- `Stopwatch.exe` - the application
- `Qt6Core.dll`, `Qt6Gui.dll`, `Qt6Qml.dll`, `Qt6Quick.dll`,
  `Qt6QuickControls2.dll`, ... (all linked Qt6 modules)
- `platforms/qwindows.dll` - the Windows platform plugin
- `qml/QtQuick/`, `qml/QtQuick/Controls/`, `qml/QtQuick/Layouts/`,
  `qml/QtQml/`, ... (QML modules)
- `imageformats/`, `iconengines/`, `styles/`, ... (other Qt plugins)

**Linux (`Stopwatch.AppImage`):**

- `usr/bin/Stopwatch` - the application
- `usr/lib/libQt6Core.so`, `usr/lib/libQt6Gui.so`, ... (all linked Qt6 libs)
- `usr/plugins/platforms/libqxcb.so` - the X11 platform plugin
- `usr/qml/QtQuick/`, `usr/qml/QtQuick/Controls/`, ... (QML modules)
- `Stopwatch.desktop`, `Stopwatch.svg`, `AppRun` - AppImage metadata

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Could NOT find Qt6 (missing: ...)` | Set `CMAKE_PREFIX_PATH` to the Qt install root containing `lib/cmake/Qt6/...`. |
| `error: 'nullptr' was not declared` | Ensure the project is being built with C++17 enabled (the root `CMakeLists.txt` does this). |
| Android build fails on `find_package(Qt6 ...)` | Install *Qt 6 for Android* and point `CMAKE_PREFIX_PATH` to it. |
| Embedded / Yocto link errors with `Qt6::Widgets` | Widgets may be disabled in your embedded Qt build. Strip the Widgets target and use only the QML UI. |
| `windeployqt` reports missing modules on Windows | The deploy target auto-runs `windeployqt --qmldir <project>/qml` after `cmake --install`. If you see warnings, make sure `qml/` exists in the project root. |
| Linux AppImage fails to launch with "libqxcb.so not found" | The system is missing X11 libs (`libxcb`, `libxkbcommon`, `libfontconfig`, ...). Install them: `sudo apt install libxcb-cursor0 libxkbcommon-x11-0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 libxcb-shape0 libxcb-sync1 libxcb-xfixes0 libxcb-xinerama0 libxcb-xkb1 libfontconfig1`. |
| Linux AppImage fails to launch with "module QtQuick is not installed" | `linuxdeployqt` did not bundle the QML tree. Verify the build machine's Qt 6 install contains `qml/QtQuick/`. Re-run `cmake --build build --target appimage`. |
| `cmake --build . --target deploy_windows` cannot find `windeployqt.exe` | The `windeployqt` path is derived from the active Qt6 toolchain (`Qt6::qmake` location). Re-configure CMake with the correct `-DCMAKE_PREFIX_PATH=<Qt install root>`. |
| `make_appimage.sh` complains about missing `linuxdeployqt` or `appimagetool` | Install them on the developer machine: `sudo apt install linuxdeployqt appimagetool` (or download the AppImages from their GitHub releases and place them on `PATH`). |
