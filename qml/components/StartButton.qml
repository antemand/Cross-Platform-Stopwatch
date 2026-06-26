import QtQuick
import QtQuick.Controls
import "../themes" as Themes

// ---------------------------------------------------------------------------
// StartButton
//
// Reusable styled button used to start the stopwatch. All styling
// (colors, radii, padding) is driven by the active theme singleton.
// ---------------------------------------------------------------------------
Button {
    id: control

    property var theme: Themes.DarkTheme
    text: qsTr("START")
    font.pixelSize: 18
    font.bold: true
    padding: 16
    leftPadding: 28
    rightPadding: 28

    background: Rectangle {
        radius: 10
        color: control.pressed
               ? control.theme.success
               : (control.hovered
                  ? Qt.lighter(control.theme.success, 1.15)
                  : control.theme.success)
        border.color: Qt.darker(control.theme.success, 1.2)
        border.width: 1
        opacity: control.enabled ? 1.0 : 0.45
    }

    contentItem: Row {
        spacing: 8
        anchors.centerIn: parent

        IconImage {
            id: icon
            source: "qrc:///icons/play.svg"
            color: control.theme.textOnAccent
            sourceSize.width: 22
            sourceSize.height: 22
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: control.text
            color: control.theme.textOnAccent
            font: control.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment:   Text.AlignVCenter
        }
    }
}
