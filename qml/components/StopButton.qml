import QtQuick
import QtQuick.Controls
import "../themes" as Themes

// ---------------------------------------------------------------------------
// StopButton
//
// Reusable styled button used to stop the stopwatch. Mirrors the
// structure of StartButton but uses the theme's `danger` accent so
// users get a strong visual cue that the action halts timing.
// ---------------------------------------------------------------------------
Button {
    id: control

    property var theme: Themes.DarkTheme
    text: qsTr("STOP")
    font.pixelSize: 18
    font.bold: true
    padding: 16
    leftPadding: 28
    rightPadding: 28

    background: Rectangle {
        radius: 10
        color: control.pressed
               ? control.theme.danger
               : (control.hovered
                  ? Qt.lighter(control.theme.danger, 1.15)
                  : control.theme.danger)
        border.color: Qt.darker(control.theme.danger, 1.2)
        border.width: 1
        opacity: control.enabled ? 1.0 : 0.45
    }

    contentItem: Row {
        spacing: 8
        anchors.centerIn: parent

        IconImage {
            source: "qrc:///icons/stop.svg"
            color: "#ffffff"
            sourceSize.width: 22
            sourceSize.height: 22
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: control.text
            color: "#ffffff"
            font: control.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment:   Text.AlignVCenter
        }
    }
}
