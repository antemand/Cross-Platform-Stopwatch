# User Guide

Welcome to the **Cross-Platform Stopwatch**! This guide explains how to
use the application and describes each user-facing feature.

## Quick Start

1. Launch the application (`Stopwatch` on desktop, `Stopwatch.apk` on
   Android, the deployed binary on Embedded Linux).
2. The main screen shows an **analog clock face** with smoothly
   rotating hands, a **digital display** of the elapsed time, and
   three control buttons.
3. Press **START** to begin measuring time.
4. Press **STOP** to pause; the elapsed time is preserved.
5. Press **RESET** to return to `00:00:00.000`.

The app remembers the elapsed time across stop/reset actions, so you
can pause, note the time, and then resume.

## The Display

### Digital Display

The digital display shows the elapsed time in the format:

```
HH:MM:SS.mmm
```

Examples:

- `00:00:00.000` — fresh reset
- `00:01:23.456` — 1 minute, 23 seconds, 456 milliseconds
- `01:23:45.678` — 1 hour, 23 minutes, 45 seconds, 678 ms

The display is rendered with a monospaced font so the digits do not
jump around while counting up.

### Analog Display

The analog display renders the elapsed time as three rotating hands:

| Hand | Color (dark theme) | One revolution per |
|------|--------------------|--------------------|
| Hour  | Light grey      | 12 hours |
| Minute| Light grey      | 60 minutes |
| Second| Red             | 60 seconds (with smooth, millisecond-accurate motion) |

The face also shows 60 tick marks around the edge, with thicker marks
every 5 units.

## Controls

| Button | Action |
|--------|--------|
| **START** (green) | Begin / resume timing |
| **STOP** (red)    | Pause timing |
| **RESET** (grey)  | Zero out the elapsed time |

The button labels are reused as accessibility names, so screen
readers will announce them correctly.

### Layouts per Platform

The button layout adapts to the platform automatically:

- **Desktop** — three buttons in a horizontal row.
- **Mobile (Android)** — three buttons stacked vertically with large
  touch targets.
- **Embedded / Automotive** — large, high-contrast buttons with
  generous spacing.

## Themes

Open the **Settings** page from the top-right toolbar button.

The Settings page lets you choose between:

- **Dark theme** — comfortable for low-light conditions and for
  automotive night driving.
- **Light theme** — high contrast in daylight.

The choice is purely runtime — no restart required.

## Tips & Tricks

- **Precise time capture** — use **STOP** to freeze the exact moment.
- **Multiple laps** — open the app, run a long task, hit **STOP** at
  each milestone, jot down the digital reading, and **RESET** only at
  the very end.
- **Smooth second hand** — the second hand updates 30 times a second
  for fluid motion. Look closely: it is not the typical ticking hand.

## Future Features

The architecture is designed to make these features trivial to add:

- **Lap times** — see the architecture document for where to plug them
  in.
- **Result history** — store previous runs with timestamps.
- **Export** — save recorded times to TXT or CSV.
- **Persistent settings** — QSettings-based theme + window size
  memory.

## Support

If something does not work as expected, please open an issue in the
project's issue tracker. Include:

- Platform (Windows 11 / Ubuntu 22.04 / Android 13 / Yocto 3.1 ...)
- Qt version (`qmake --version` or `qmake -query QT_VERSION`)
- Steps to reproduce.

Enjoy your new stopwatch!
