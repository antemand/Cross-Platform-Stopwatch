import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Stopwatch 1.0
import "pages"       as Pages
import "components"  as Components
import "themes"      as Themes

// ---------------------------------------------------------------------------
// Main.qml
//
// Application root. It picks an active theme, switches between the
// stopwatch page and the settings page, and chooses a layout strategy
// based on the detected platform.
//
// Platform enum (mirrors PlatformDetector::Platform):
//   0 = Unknown, 1 = Windows, 2 = Linux, 3 = Android, 4 = Embedded
// ---------------------------------------------------------------------------
ApplicationWindow {
    id: window
    visible: true
    width: 480
    height: 760
    minimumWidth: 320
    minimumHeight: 480
    title: qsTr("Stopwatch")

    // The currently active theme. Defaults to Dark; can be switched at
    // runtime from the SettingsPage.
    property var activeTheme: Themes.DarkTheme

    // Layout direction picked from the platform. Mobile (Android) and
    // embedded targets get vertical controls for better touch ergonomics;
    // desktop targets get a horizontal row.
    readonly property bool isMobile: platformInfo === 3     // Android
    readonly property bool isEmbedded: platformInfo === 4  // Embedded / Automotive
    readonly property string controlLayoutDirection:
        (isMobile || isEmbedded) ? "vertical" : "horizontal"

    background: Rectangle { color: window.activeTheme.background }

    header: ToolBar {
        background: Rectangle { color: window.activeTheme.surface }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12

            Label {
                text: qsTr("Stopwatch")
                color: window.activeTheme.textPrimary
                font.pixelSize: 18
                font.bold: true
                Layout.fillWidth: true
            }
            ToolButton {
                text: stack.depth > 1 ? qsTr("Back") : qsTr("Settings")
                onClicked: {
                    if (stack.depth > 1) {
                        stack.pop()
                    } else {
                        stack.push(settingsPageComponent)
                    }
                }
                contentItem: Text {
                    text: parent.text
                    color: window.activeTheme.accent
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment:   Text.AlignVCenter
                }
            }
        }
    }

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: stopwatchPageComponent
    }

    Component {
        id: stopwatchPageComponent
        Pages.StopwatchPage {
            theme: window.activeTheme
            layoutDirection: window.controlLayoutDirection
        }
    }

    Component {
        id: settingsPageComponent
        Pages.SettingsPage {
            theme: window.activeTheme
            onThemeSelected: function(newTheme) { window.activeTheme = newTheme }
            onBackRequested: stack.pop()
        }
    }
}
