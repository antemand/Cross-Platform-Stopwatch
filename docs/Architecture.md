# Architecture

This document describes the layered architecture of the **Cross-Platform
Stopwatch** project and the rationale for the design choices.

## Goals

1. **Strict separation of concerns** — UI layers must never own timing
   state and the model must never know about QML, Widgets or rendering.
2. **Single source of truth** — the StopwatchModel owns all timing
   state; every other layer observes it.
3. **Cross-platform reach** — one codebase running on Windows, Linux
   desktop, Android and Embedded / Automotive Linux.
4. **Testability** — the entire timing logic is testable from Qt Test
   without touching any UI.

## Layers

```
+---------------------------------------------------------+
|                       QML UI                            |
|   StopwatchPage · SettingsPage · ControlPanel · ...     |
+-------------------+-------------------------------------+
                    |  (bindings / context property)
                    v
+---------------------------------------------------------+
|                   StopwatchController                   |
|   Q_INVOKABLE start/stop/reset · timeString · ...       |
+-------------------+-------------------------------------+
                    |  (forwards calls + re-emits signals)
                    v
+---------------------------------------------------------+
|                    StopwatchModel                       |
|   QElapsedTimer · QTimer · elapsedMs · isRunning        |
+---------------------------------------------------------+
                    |
                    v
+---------------------------------------------------------+
|                    PlatformDetector                     |
|   Windows / Linux / Android / Embedded                  |
+---------------------------------------------------------+
```

### Model — `src/models/StopwatchModel`

- **Responsibility:** Maintain elapsed time, drive the periodic UI
  tick, expose start/stop/reset.
- **Dependencies:** QtCore only.
- **Why QElapsedTimer:** monotonic, high-resolution, immune to
  wall-clock changes.
- **Why QTimer:** drives a smooth UI update rate (≈ 30 Hz) so QML and
  Widgets can re-render without busy-waiting.

### Controller — `src/controllers/StopwatchController`

- **Responsibility:** Adapt the model for the UI. Re-emit model
  signals, format the elapsed time as `HH:MM:SS.mmm`, expose
  `Q_INVOKABLE` methods for QML.
- **Key concept:** The controller never modifies time itself; it is a
  *facade* only. This makes both layers independently testable.

### UI — `qml/` and `src/widgets/`

- **QML (`qml/`)** is the primary UI for mobile, embedded, and modern
  desktop targets. Built on Qt Quick Controls 2 with `Layouts` for
  responsive design.
- **Widgets (`src/widgets/AnalogClockWidget`)** are a *parallel*
  rendering of the same analog face using `QWidget` + `QPainter`, used
  when embedding the stopwatch in a QWidget host.
- **QML analog clock (`src/qmlitems/AnalogClockQml`)** is the
  QQuickPaintedItem equivalent. It re-implements the same look in
  QML's rendering pipeline so the application has a single QML scene
  for mobile / embedded.

### Platform — `src/platform/PlatformDetector`

- **Responsibility:** Wrap `Q_OS_WIN`, `Q_OS_LINUX`, `Q_OS_ANDROID`
  into a small typed enum and helpers, so callers do not have to deal
  with preprocessor macros at runtime.
- **Embedded target:** the `Embedded` enum value is selected by
  defining `STOPWATCH_PLATFORM_EMBEDDED` at build time.

## QML Architecture

The QML module is registered under the URI **`Stopwatch`** via
`qt_add_qml_module(URI Stopwatch)`. The directory layout is:

```
qml/
├── Main.qml                 # ApplicationWindow + StackView
├── pages/
│   ├── StopwatchPage.qml    # Main stopwatch screen
│   └── SettingsPage.qml     # Theme switcher
├── components/
│   ├── DigitalDisplay.qml
│   ├── ControlPanel.qml
│   ├── StartButton.qml
│   ├── StopButton.qml
│   └── ResetButton.qml
└── themes/
    ├── DarkTheme.qml        # `pragma Singleton`
    └── LightTheme.qml       # `pragma Singleton`
```

### Themes

`DarkTheme.qml` and `LightTheme.qml` are `pragma Singleton` objects
that expose every color used by the app as a `readonly property`. UI
components always reference `theme.accent`, `theme.surface`, etc. — no
hardcoded colors.

To add a new theme, copy one of the existing files, change the
values, and let `Main.qml`'s `activeTheme` property reference it.

## Signals & Slots Wiring

| Producer | Signal | Consumer |
|----------|--------|----------|
| `StopwatchModel::elapsedTimeChanged` | elapsed time ticked | `StopwatchController::timeChanged` → QML bindings |
| `StopwatchModel::runningStateChanged` | running state changed | `StopwatchController::runningChanged` → QML bindings |
| QML button `clicked()` | user input | `StopwatchController::start/stop/reset` (Q_INVOKABLE) |

## Build Targets

| Target | Output |
|--------|--------|
| `Stopwatch` | The application executable |
| `StopwatchTests` | The Qt Test binary, registered with CTest |

## Extending the Project

- **Lap times** — add `lap()` to the model, expose it through the
  controller, render the list in QML.
- **Settings persistence** — wrap a `QSettings` in a controller-side
  helper; UI changes call a single `save()`.
- **Automotive UI** — adjust `Main.qml`'s `controlLayoutDirection` and
  increase font sizes.
- **Additional platforms** — add an `else` branch in
  `PlatformDetector::currentPlatform()`.
