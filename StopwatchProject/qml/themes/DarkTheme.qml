pragma Singleton
import QtQuick

// ---------------------------------------------------------------------------
// DarkTheme
//
// Centralized color palette for the dark theme. All UI components should
// reference this singleton — never hardcode colors. This makes it trivial
// to re-skin the app or add new themes later.
// ---------------------------------------------------------------------------
QtObject {
    id: theme

    // Surfaces
    readonly property color background:      "#0f1115"  // App background
    readonly property color surface:         "#1b1f27"  // Panels / cards
    readonly property color surfaceAlt:      "#232833"  // Raised surfaces
    readonly property color border:          "#2c3240"
    readonly property color divider:         "#262b36"

    // Text
    readonly property color textPrimary:     "#f3f4f6"
    readonly property color textSecondary:   "#a1a7b3"
    readonly property color textDisabled:    "#5b626e"
    readonly property color textOnAccent:    "#0b0c10"

    // Accents
    readonly property color accent:          "#7aa2f7"  // Primary
    readonly property color accentHover:     "#9ab8ff"
    readonly property color accentPressed:   "#5d83d8"

    readonly property color success:         "#9ece6a"
    readonly property color warning:         "#e0af68"
    readonly property color danger:          "#f7768e"  // Used for stop / reset

    // Stopwatch-specific
    readonly property color clockFace:       "#11141a"
    readonly property color clockFrame:      "#3a4050"
    readonly property color clockHourHand:   "#e6e9ef"
    readonly property color clockMinuteHand: "#e6e9ef"
    readonly property color clockSecondHand: "#f7768e"
    readonly property color clockMarkers:    "#7f8696"
}
