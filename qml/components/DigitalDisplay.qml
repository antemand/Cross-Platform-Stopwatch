import QtQuick
import QtQuick.Controls
import "../themes" as Themes

// ---------------------------------------------------------------------------
// DigitalDisplay
//
// Purely presentational component that renders the formatted stopwatch
// time as a large, monospaced string (HH:MM:SS.mmm).
// It does not own timing — it just reads `timeString` from the bound
// controller (or any string property the parent passes in).
// ---------------------------------------------------------------------------
Item {
    id: root

    /// The text to render. Defaults to "00:00:00.000".
    property string timeString: "00:00:00.000"

    /// Optional theme override; falls back to DarkTheme when not set.
    property var theme: Themes.DarkTheme

    /// Pixel size of the digits. Auto-scales with the available width.
    property real   maxFontPixelSize: 96
    property real   minFontPixelSize: 24

    implicitHeight: label.implicitHeight + 12
    implicitWidth:  label.implicitWidth  + 24

    Rectangle {
        id: card
        anchors.fill: parent
        color: root.theme.surface
        radius: 12
        border.color: root.theme.border
        border.width: 1

        Label {
            id: label
            anchors.fill: parent
            anchors.margins: 12

            text: root.timeString
            color: root.theme.textPrimary
            font.family: "Consolas, Menlo, 'DejaVu Sans Mono', monospace"
            font.pixelSize: Math.max(root.minFontPixelSize,
                                     Math.min(root.maxFontPixelSize,
                                              width / 7.5))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment:   Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
}
