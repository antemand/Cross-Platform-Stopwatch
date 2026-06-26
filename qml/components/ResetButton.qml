import QtQuick
import QtQuick.Controls
import "../themes" as Themes

// ---------------------------------------------------------------------------
// ResetButton
//
// Reusable styled button used to reset the stopwatch. Uses the theme's
// `surfaceAlt` color so it reads as a neutral / secondary action.
// ---------------------------------------------------------------------------
Button {
    id: control

    property var theme: Themes.DarkTheme
    text: qsTr("RESET")
    font.pixelSize: 18
    font.bold: true
    padding: 16
    leftPadding: 28
    rightPadding: 28

    background: Rectangle {
        radius: 10
        color: control.pressed
               ? Qt.darker(control.theme.surfaceAlt, 1.15)
               : (control.hovered
                  ? Qt.lighter(control.theme.surfaceAlt, 1.10)
                  : control.theme.surfaceAlt)
        border.color: control.theme.border
        border.width: 1
        opacity: control.enabled ? 1.0 : 0.45
    }

    contentItem: Row {
        spacing: 8
        anchors.centerIn: parent

        IconImage {
            source: "qrc:///icons/reset.svg"
            color: control.theme.textPrimary
            sourceSize.width: 22
            sourceSize.height: 22
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: control.text
            color: control.theme.textPrimary
            font: control.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment:   Text.AlignVCenter
        }
    }
}
