import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../themes" as Themes

// ---------------------------------------------------------------------------
// SettingsPage
//
// A small settings screen that lets the user pick the active theme
// and shows the current platform / target detected by the app.
//
// The page emits `themeSelected(themeObject)` and `backRequested()`.
// Note: the property "theme" auto-generates a `themeChanged` signal,
// so we use a different name for our explicit user-selection signal.
// ---------------------------------------------------------------------------
Item {
    id: page

    property var theme: Themes.DarkTheme

    /// Emitted when the user picks a different theme.
    signal themeSelected(var newTheme)
    /// Emitted when the user requests to go back to the stopwatch.
    signal backRequested()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        Label {
            text: qsTr("Settings")
            color: page.theme.textPrimary
            font.pixelSize: 28
            font.bold: true
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: page.theme.divider
        }

        Label {
            text: qsTr("Theme")
            color: page.theme.textSecondary
            font.pixelSize: 14
        }

        // Theme picker implemented as two big toggle buttons.
        RowLayout {
            spacing: 12
            Layout.fillWidth: true

            Button {
                text: qsTr("Dark")
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                onClicked: page.themeSelected(Themes.DarkTheme)

                background: Rectangle {
                    radius: 10
                    color: page.theme.accent
                    border.color: page.theme.border
                    border.width: 1
                }
                contentItem: Text {
                    text: parent.text
                    color: page.theme.textOnAccent
                    font.pixelSize: 18
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment:   Text.AlignVCenter
                }
            }
            Button {
                text: qsTr("Light")
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                onClicked: page.themeSelected(Themes.LightTheme)

                background: Rectangle {
                    radius: 10
                    color: page.theme.surfaceAlt
                    border.color: page.theme.border
                    border.width: 1
                }
                contentItem: Text {
                    text: parent.text
                    color: page.theme.textPrimary
                    font.pixelSize: 18
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment:   Text.AlignVCenter
                }
            }
        }

        Item { Layout.fillHeight: true }

        Button {
            text: qsTr("Back to Stopwatch")
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            onClicked: page.backRequested()

            background: Rectangle {
                radius: 10
                color: page.theme.surface
                border.color: page.theme.border
                border.width: 1
            }
            contentItem: Text {
                text: parent.text
                color: page.theme.textPrimary
                font.pixelSize: 18
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment:   Text.AlignVCenter
            }
        }
    }
}
