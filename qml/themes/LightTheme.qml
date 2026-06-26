pragma Singleton
import QtQuick

// ---------------------------------------------------------------------------
// LightTheme
//
// Centralized color palette for the light theme. Same structure as
// DarkTheme so swapping themes is a one-line change in Main.qml.
// ---------------------------------------------------------------------------
QtObject {
    id: theme

    // Surfaces
    readonly property color background:      "#f6f7fb"
    readonly property color surface:         "#ffffff"
    readonly property color surfaceAlt:      "#eef0f6"
    readonly property color border:          "#dfe2ea"
    readonly property color divider:         "#e6e9f1"

    // Text
    readonly property color textPrimary:     "#1a1d24"
    readonly property color textSecondary:   "#545b6b"
    readonly property color textDisabled:    "#aab1bd"
    readonly property color textOnAccent:    "#ffffff"

    // Accents
    readonly property color accent:          "#3b6ee8"
    readonly property color accentHover:     "#5588f0"
    readonly property color accentPressed:   "#2c57bf"

    readonly property color success:         "#3aa56b"
    readonly property color warning:         "#c98a2d"
    readonly property color danger:          "#d44a64"

    // Stopwatch-specific
    readonly property color clockFace:       "#fbfbfd"
    readonly property color clockFrame:      "#3a4050"
    readonly property color clockHourHand:   "#1a1d24"
    readonly property color clockMinuteHand: "#1a1d24"
    readonly property color clockSecondHand: "#d44a64"
    readonly property color clockMarkers:    "#8d95a4"
}
