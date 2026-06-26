# Cross-Platform Stopwatch

[![C++17](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=c%2B%2B)](https://en.cppreference.com/w/cpp/17)
[![Qt 6.5+](https://img.shields.io/badge/Qt-6.5%2B-41CD52?logo=qt)](https://doc.qt.io/qt-6/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows & Linux](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux-0078D4)]()

A modern, production-quality stopwatch application built with **C++17**, **Qt 6**, and **QML**. Features a clean Model-View-Controller architecture, runtime theme switching, and self-contained deployment — no Qt installation required on the target machine.

---

## Features

- **Precision timing** — millisecond accuracy via `QElapsedTimer` (monotonic clock)
- **Analog clock face** — smoothly rotating hands rendered with `QQuickPaintedItem`
- **Digital display** — large `HH:MM:SS.mmm` readout with auto-scaling font
- **Runtime theming** — switch between Dark and Light themes at runtime
- **Cross-platform** — runs on Windows 11 and Linux (Ubuntu 22.04+)
- **Fully self-contained** — portable folder on Windows, AppImage on Linux
- **No runtime dependencies** — Qt libraries, QML modules, and platform plugins bundled


---

## Architecture

The project follows a strict layered architecture that separates business logic from presentation:

```
┌─────────────────────────────────────────────────────┐
│                    QML Frontend                      │
│  Main.qml → StopwatchPage / SettingsPage            │
│  Components: DigitalDisplay, ControlPanel,           │
│              StartButton, StopButton, ResetButton    │
│  Themes: DarkTheme, LightTheme (pragma Singleton)    │
└──────────────────────┬──────────────────────────────┘
                       │ context property "stopwatch"
                       │ (StopwatchController instance)
┌──────────────────────▼──────────────────────────────┐
│              C++ Controller Layer                    │
│  StopwatchController                                 │
│  - QML-friendly façade around the model             │
│  - Q_PROPERTY: timeString, running, elapsedMs        │
│  - Q_INVOKABLE: start(), stop(), reset(), toggle() │
└──────────────────────┬──────────────────────────────┘
                       │ delegates to
┌──────────────────────▼──────────────────────────────┐
│               C++ Model Layer                        │
│  StopwatchModel                                      │
│  - Pure timing logic (no UI awareness)              │
│  - QElapsedTimer + QTimer (33 ms = ~30 Hz tick)     │
│  - Signals: elapsedTimeChanged, runningStateChanged │
└─────────────────────────────────────────────────────┘
```

### Key Design Decisions

| Principle | Implementation |
|-----------|---------------|
| **Model knows nothing about UI** | `StopwatchModel` has zero QML or widget dependencies — pure `QObject` with signals/slots |
| **Controller bridges the gap** | `StopwatchController` exposes QML-friendly properties and wraps model calls |
| **QML is the primary UI** | `AnalogClockQml` renders the clock face; `AnalogClockWidget` (`QWidget`) is optional |
| **Theme as singleton** | Dark/Light themes are QML singletons providing a centralized color palette |
| **Context property** | The controller is injected as a QML context property, avoiding global state |

---

## Project Structure

```
Stopwatch/
├── CMakeLists.txt                 # Root build (Qt 6.5+, C++17)
├── LICENSE                        # MIT License
├── README.md                      # This file
├── .gitignore
├── src/
│   ├── main.cpp                   # Entry point
│   ├── controllers/               # StopwatchController
│   ├── models/                    # StopwatchModel
│   ├── platform/                  # PlatformDetector
│   ├── qmlitems/                  # AnalogClockQml (QQuickPaintedItem)
│   └── widgets/                   # AnalogClockWidget (optional)
├── qml/
│   ├── Main.qml                   # ApplicationWindow + StackView
│   ├── pages/                     # StopwatchPage, SettingsPage
│   ├── components/                # DigitalDisplay, ControlPanel, buttons
│   └── themes/                    # DarkTheme, LightTheme singletons
├── resources/
│   ├── stopwatch.qrc              # Qt resource collection
│   └── icons/                     # SVG icons (play, stop, reset, clock)
├── tests/
│   ├── CMakeLists.txt
│   └── StopwatchTests.cpp         # 8 unit tests
├── packaging/
│   ├── linux/                     # make_appimage.sh, Stopwatch.desktop
│   └── windows/                   # deploy_windows.cmd
├── scripts/
│   ├── build_verify_windows.ps1   # End-to-end CI script
│   └── build_verify_windows.cmd   # CMD equivalent
└── docs/
    ├── Architecture.md
    ├── BuildGuide.md
    └── UserGuide.md
```

---

## Quick Start

### Prerequisites

| Dependency | Version |
|------------|---------|
| [Qt](https://www.qt.io/download) | 6.5 or newer (tested with 6.11.1) |
| [CMake](https://cmake.org/download/) | 3.21 or newer |
| C++ compiler | MSVC 2022+ (Windows) / GCC 9+ or Clang 10+ (Linux) |
| Ninja | Recommended (or any CMake generator) |

### Build & Run

```bash
# 1. Configure
cmake -S . -B build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x.x/gcc_64

# 2. Build
cmake --build build

# 3. Run
./build/Stopwatch                 # Linux
./build/Release/Stopwatch.exe     # Windows (MSVC)
```

> **Windows:** Open a "Developer Command Prompt for VS 2022" first, or run `vcvars64.bat` to set up the MSVC environment.

### Run Tests

```bash
cmake --build build --target StopwatchTests
ctest --test-dir build
```

---

## Deployment

### Windows — Portable Folder

```bash
cmake --build build --target deploy_windows
```

Produces `build/install/windows/` with `Stopwatch.exe`, Qt DLLs, platform plugin, and QML modules.

**Double-click `Stopwatch.exe`** to run. Zip the folder and ship to any Windows machine.

### Linux — AppImage

```bash
# Install tools (one-time)
sudo apt install linuxdeployqt appimagetool

# Build the AppImage
cmake --build build --target appimage
```

Produces `build/install/linux/Stopwatch.AppImage` — a single portable executable.

### Unified Deploy Target

```bash
cmake --build build --target deploy
```

Automatically runs the platform-appropriate target (`deploy_windows` or `appimage`).

---

## CMake Options

| Option | Default | Description |
|--------|---------|-------------|
| `BUILD_WIDGET_CLOCK` | `ON` | Include the QWidget-based analog clock |
| `BUILD_APPIMAGE` | `ON` | Build AppImage target on Linux |

---

## How It Works

1. **Startup** — `main.cpp` creates a `QApplication`, sets the Fusion style, instantiates `StopwatchModel` and `StopwatchController`, exposes the controller as the `stopwatch` context property, and loads `Main.qml` via `QQmlApplicationEngine::loadFromModule()`.

2. **Timing** — `StopwatchModel` uses `QElapsedTimer` (monotonic, high-resolution) for drift-free measurement. A `QTimer` fires every 33 ms (~30 Hz) to emit `elapsedTimeChanged()`, driving smooth animation of both analog clock hands and digital display.

3. **QML Binding** — `StopwatchPage.qml` binds `AnalogClockQml.elapsedMs` and `DigitalDisplay.timeString` to the controller's properties. Buttons call `stopwatch.start()`, `stopwatch.stop()`, `stopwatch.reset()`, and `stopwatch.toggle()`.

4. **Theming** — `DarkTheme` and `LightTheme` are QML singletons providing a centralized color palette. The active theme is stored in `Main.qml` and passed down to all components via properties.

5. **Deployment** — `cmake --install` uses Qt's deployment support to copy runtime libraries, QML modules, and platform plugins next to the executable.

---

## Contributing

Contributions are welcome! Please follow these guidelines:

- **Preserve the architecture** — Model stays UI-free, Controller bridges, QML owns presentation
- **Keep it cross-platform** — Avoid platform-specific APIs without a `#ifdef` fallback
- **Add tests** — New model or controller logic must have corresponding `QSignalSpy` test cases
- **Follow the style** — 4-space indentation, Qt naming conventions, `QStringLiteral` for string constants

---

## License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for more information.

