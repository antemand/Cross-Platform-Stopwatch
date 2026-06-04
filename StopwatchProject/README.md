# Cross-Platform Stopwatch

A modern stopwatch application built with **C++17**, **Qt 6**, and **QML**, featuring a clean Model-Controller-UI architecture. Produces self-contained, double-click runnable binaries for **Windows** and **Linux** — no Qt installation required on the target machine.

<!-- Screenshot placeholder: replace with an actual image when available -->
<!-- ![Stopwatch Screenshot](docs/screenshot.png) -->

---

## Features

- **Start / Stop / Reset** stopwatch with millisecond precision
- **Analog clock display** with smoothly rotating hands (QQuickPaintedItem)
- **Digital time display** in `HH:MM:SS.mmm` format
- **Dark and Light themes** with runtime switching
- **Cross-platform** — Windows 11 and Linux (Ubuntu 22.04+)
- **Self-contained deployment** — portable folder (Windows) or AppImage (Linux)
- **No external dependencies** at runtime — Qt, QML modules, and plugins are bundled

---

## Architecture

The project follows a layered architecture separating business logic from UI:

```
┌─────────────────────────────────────────────────┐
│                  QML Frontend                    │
│  Main.qml → StopwatchPage / SettingsPage        │
│  Components: DigitalDisplay, ControlPanel,       │
│              StartButton, StopButton, ResetButton│
│  Themes: DarkTheme, LightTheme                  │
└──────────────────────┬──────────────────────────┘
                       │ context property "stopwatch"
┌──────────────────────▼──────────────────────────┐
│              C++ Controller Layer                │
│  StopwatchController — QML façade around model  │
│  Exposes: timeString, running, start/stop/reset  │
└──────────────────────┬──────────────────────────┘
                       │ delegates to
┌──────────────────────▼──────────────────────────┐
│               C++ Model Layer                    │
│  StopwatchModel — pure timing logic              │
│  Uses QElapsedTimer + QTimer (33ms tick)         │
└─────────────────────────────────────────────────┘
```

### Key C++ Components

| Module | File | Role |
|--------|------|------|
| Model | `src/models/stopwatchmodel.h/.cpp` | Monotonic timing via `QElapsedTimer`, state management |
| Controller | `src/controllers/stopwatchcontroller.h/.cpp` | QML-friendly façade, `HH:MM:SS.mmm` formatting |
| Platform | `src/platform/platformdetector.h/.cpp` | Runtime OS detection (Windows/Linux/Android/Embedded) |
| Analog Clock (QML) | `src/qmlitems/analogclockqml.h/.cpp` | `QQuickPaintedItem` — analog stopwatch face for QML |
| Analog Clock (Widget) | `src/widgets/analogclockwidget.h/.cpp` | `QWidget` — analog stopwatch face for desktop |

### QML Structure

```
qml/
├── Main.qml                    # Application root (ApplicationWindow + StackView)
├── pages/
│   ├── StopwatchPage.qml       # Main stopwatch screen
│   └── SettingsPage.qml        # Theme picker
├── components/
│   ├── DigitalDisplay.qml      # HH:MM:SS.mmm readout
│   ├── ControlPanel.qml        # Start/Stop/Reset row
│   ├── StartButton.qml
│   ├── StopButton.qml
│   └── ResetButton.qml
└── themes/
    ├── DarkTheme.qml           # Singleton — dark color palette
    └── LightTheme.qml          # Singleton — light color palette
```

---

## Requirements

| Dependency | Version |
|------------|---------|
| Qt | 6.5 or newer (tested with 6.11.1) |
| CMake | 3.21 or newer |
| C++ compiler | MSVC 2019+ (Windows) or GCC 9+ / Clang 10+ (Linux) |
| Ninja | recommended (or any CMake generator) |
| linuxdeployqt + appimagetool | only for Linux AppImage builds |

**Qt modules required:** Core, Gui, Widgets, Quick, QuickControls2, Qml, Test

---

## Build Instructions

### Configure

```bash
cmake -S . -B build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x.x/<host>
```

### Build

```bash
cmake --build build --config Release
```

### Run (developer machine)

```bash
./build/Stopwatch          # Linux
build\Stopwatch.exe        # Windows
```

### Run Tests

```bash
ctest --test-dir build --output-on-failure
```

---

## Deployment

End users do **not** need Qt, a terminal, or environment variable changes. The deploy targets produce fully self-contained bundles.

### Windows — Portable Folder

```bash
cmake --build build --target deploy_windows
```

Produces `build/install/windows/` containing:

```
build/install/windows/
├── Stopwatch.exe              # Application
├── Qt6Core.dll                # Qt runtime DLLs
├── Qt6Gui.dll
├── Qt6Qml.dll
├── Qt6Quick.dll
├── Qt6QuickControls2.dll
├── Qt6Widgets.dll
├── platforms/qwindows.dll     # Windows platform plugin
├── qml/QtQuick/               # QML modules
├── qml/QtQuick/Controls/
├── qml/QtQuick/Layouts/
├── imageformats/              # Image format plugins
└── styles/                    # Widget style plugins
```

Zip the folder and ship it. Double-click `Stopwatch.exe` to run.

The deploy target chains:

1. `cmake --install` with the Qt 6 deploy script (copies DLLs, QML modules, plugins)
2. `windeployqt --qmldir qml` (ensures all transitive dependencies are bundled)

### Linux — AppImage

```bash
# Install tools (developer machine only, one-time)
sudo apt install linuxdeployqt appimagetool

# Build the AppImage
cmake --build build --target appimage
```

Produces `build/install/linux/Stopwatch.AppImage` — a single file that bundles:

- All Qt shared libraries (`libQt6Core.so`, `libQt6Gui.so`, ...)
- Platform plugin (`libqxcb.so`)
- QML modules (`QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts`, ...)
- ELF RPATHs patched for `$ORIGIN` resolution

Double-click in the file manager to run.

### Convenience Target

```bash
cmake --build build --target deploy
```

Runs the platform-appropriate target (`deploy_windows` on Windows, `appimage` on Linux).

---

## Project Structure

```
StopwatchProject/
├── CMakeLists.txt                 # Root build configuration
├── README.md
├── .gitignore
├── src/
│   ├── main.cpp                   # Entry point (QApplication + QQmlApplicationEngine)
│   ├── controllers/               # StopwatchController
│   ├── models/                    # StopwatchModel
│   ├── platform/                  # PlatformDetector
│   ├── widgets/                   # AnalogClockWidget (QWidget)
│   └── qmlitems/                  # AnalogClockQml (QQuickPaintedItem)
├── qml/
│   ├── Main.qml                   # QML application root
│   ├── pages/                     # StopwatchPage, SettingsPage
│   ├── components/                # DigitalDisplay, ControlPanel, buttons
│   └── themes/                    # DarkTheme, LightTheme singletons
├── resources/
│   ├── stopwatch.qrc              # Qt resource file
│   └── icons/                     # SVG icons (play, stop, reset, clock)
├── tests/
│   ├── CMakeLists.txt
│   └── StopwatchTests.cpp         # Qt Test unit tests (8 test cases)
├── packaging/
│   ├── linux/
│   │   ├── make_appimage.sh       # AppImage build script
│   │   └── Stopwatch.desktop      # Desktop entry file
│   └── windows/
│       └── deploy_windows.cmd     # Manual windeployqt wrapper
├── scripts/
│   ├── build_verify_windows.ps1   # End-to-end Windows build + deploy + verify
│   └── build_verify_windows.cmd   # CMD equivalent
└── docs/
    ├── Architecture.md
    ├── BuildGuide.md
    └── UserGuide.md
```

---

## How It Works

1. **Startup** — `main.cpp` creates a `QApplication`, sets the QML style to Fusion, instantiates `StopwatchModel` and `StopwatchController`, exposes the controller as a QML context property, and loads `Main.qml` via `QQmlApplicationEngine::loadFromModule`.

2. **Timing** — `StopwatchModel` uses `QElapsedTimer` (monotonic, high-resolution) for precise measurement and a `QTimer` (33ms interval) to emit `elapsedTimeChanged` signals for smooth UI updates.

3. **QML Binding** — `StopwatchPage.qml` binds `AnalogClockQml.elapsedMs` and `DigitalDisplay.timeString` to the controller's properties. Start/Stop/Reset buttons call `stopwatch.start()`, `stopwatch.stop()`, `stopwatch.reset()`.

4. **Theming** — `DarkTheme.qml` and `LightTheme.qml` are QML singletons providing a centralized color palette. The active theme is stored in `Main.qml` and passed down to all components.

---

## License

MIT